# Skyceer Android

Hybrid Android app for Skyceer, built with [Hotwire Native Android](https://native.hotwired.dev/android/getting-started).

## What it is

This is a **Hotwire Native shell**, not a native rewrite. It opens the existing
Rails mobile pages in a WebView and adds the native bottom tabs, per-tab back
stacks, pull-to-refresh, and an error/retry screen.

There is **one app with two personas**, chosen at sign-in:

- **Employee (client)** — tenant pages scoped to `/mobile/companies/:company_id/*`
  with five tabs (Home, Notifications, Profile, Attendance, Operations).
- **Staff (system admin)** — pages at `/mobile/admin/*` with three tabs (Home,
  Profile, Tickets). Staff may have no employee record; the sign-in form is
  reached from the employee sign-in page.

The app has two activities:

- `SignInActivity` — launcher, no tabs; loads `/mobile/sign_in`, stores the
  persona (`MobileSessionStore`) from the post-login redirect, then starts
  `MainActivity`.
- `MainActivity` — authenticated shell; builds the persona's tabs from the
  stored mode/company id.

- **Deep architecture and onboarding doc:** [`docs/HOW_IT_WORKS.md`](docs/HOW_IT_WORKS.md)
- Native entry point: `app/src/main/java/com/example/skyceerandroid/SignInActivity.kt`
- Authenticated shell: `app/src/main/java/com/example/skyceerandroid/MainActivity.kt`
- Startup and path configuration: `app/src/main/java/com/example/skyceerandroid/SkyceerApplication.kt`
- Tabs: `HotwireBottomTab`s in `MainActivity.buildTabs()`

## Requirements

- Android Studio (bundled JBR works) or JDK 17+
- Android SDK platform 35
- Rails dev server running from the repository root (`bin/dev`)

## Configuration

| Setting | Default | Override |
|---|---|---|
| Base URL | `http://10.0.2.2:3000` | `-PskyceerBaseUrl=http://192.168.1.50:3000` |
| Sign-in location | `${BASE_URL}/mobile/sign_in` | `SignInActivity.navigatorConfigurations()` |
| Stored session | `SharedPreferences` keys `mode` (`client`/`admin`) + `company_id` | cleared on sign-out / auth loss |
| Path configuration | bundled `assets/json/path-configuration.json` + `${BASE_URL}/configurations/android_v1.json` | see `SkyceerApplication.kt` |

Plain HTTP is allowed in **debug builds only** (`app/src/debug/AndroidManifest.xml`). Release builds require HTTPS.

## Run

From Android Studio, open the `android/` directory and run the `app` configuration.

> **Build ≠ install.** `assembleDebug` only compiles the APK; it does not install
> or launch it. Use Android Studio's **Run** button (or `adb install`) to put it
> on a device. After installing, find **Skyceer** in the app drawer (new apps are
> not automatically added to the home screen).

Or from the command line:

```bash
# Build
JAVA_HOME=/path/to/android-studio/jbr ./gradlew :app:assembleDebug

# Install (emulator/device must be running)
adb install -r app/build/outputs/apk/debug/app-debug.apk
adb shell am start -n com.example.skyceerandroid/.SignInActivity
```

To point the app at a different host without editing Kotlin (LAN IP for a physical
device, or loopback after `adb reverse`):

```bash
./gradlew :app:assembleDebug -PskyceerBaseUrl=http://192.168.1.50:3000
```

## Emulator networking

The default host is `10.0.2.2:3000`, the standard emulator alias for the host
loopback, so `bin/dev` on the dev machine is enough. The dev machine itself uses
`localhost:3000`: the Distrobox box shares the host network
(`docs/IMMUTABLE_OS_SETUP.md`).

A physical device on the same network needs the machine's LAN IP, or a reverse
port forward:

```bash
adb reverse tcp:3000 tcp:3000
./gradlew :app:assembleDebug -PskyceerBaseUrl=http://127.0.0.1:3000
```

## Location permission (GPS check-in)

The check-in form uses the WebView Geolocation API. The main manifest declares
`ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`; Hotwire Native's
`GeolocationPermissionDelegate` handles the runtime permission dialog and
prefers precise location.

Browser geolocation requires a secure origin:

- **Production:** HTTPS (release builds do not allow cleartext).
- **Development:** `adb reverse tcp:3000 tcp:3000` with
  `-PskyceerBaseUrl=http://127.0.0.1:3000`, or an HTTPS dev host.
- The defaults (`http://10.0.2.2:3000`, LAN IPs) are **not** secure origins, so
  Chrome refuses geolocation there and the check-in shows the "location
  unavailable" message instead of submitting.

The first check-in asks for precise location. Choosing only approximate location
is treated as denied by the WebView, so the employee must allow precise location
to check in against a branch geofence. See `docs/MOBILE.md` §4 for the full flow.

## Tabs

The bottom navigation mirrors the mobile web surface. Roots are built from the
stored persona; the tab bar is hidden on both sign-in pages.

### Employee

| Tab | Web path |
|---|---|
| Home | `/mobile/companies/<company_id>/home` |
| Notifications | `/mobile/companies/<company_id>/notifications` |
| Profile | `/mobile/companies/<company_id>/employee` |
| Attendance | `/mobile/companies/<company_id>/attendance_month` |
| Operations | `/mobile/companies/<company_id>/operations` |

### Staff

| Tab | Web path |
|---|---|
| Home | `/mobile/admin/home` |
| Profile | `/mobile/admin/profile` |
| Tickets | `/mobile/admin/tickets` |

Each tab owns a `NavigatorHost` and keeps its own back stack. Tabs are loaded lazily on first selection.

The hosts are not shared between personas: `MainActivity` inflates
`res/layout/activity_main.xml` (employee, five hosts) or
`res/layout/activity_main_admin.xml` (staff, three hosts). Hotwire Native needs a
tab configuration for **every** inflated `NavigatorHost`, so a host without a
tab crashes the shell with `IllegalStateException: No configuration found for
NavigatorHost`. `MobileTabs` owns the tab list; `MobileTabsLayoutTest` fails if a
layout drifts from it. A persona change restarts the activity with a cleared
task so the other layout is inflated.

Payroll is deliberately **not** a tab. It opens from the employee Profile through
`/mobile/companies/<company_id>/payroll/unlock`, which verifies the signed-in
user's password and grants a five-minute unlock. The Profile back stack is
cleared when leaving the tab or backgrounding the app so payroll cannot reappear
without a fresh password confirmation. The staff Profile has no gated stack.

## Troubleshooting

See [`docs/HOW_IT_WORKS.md` §12](docs/HOW_IT_WORKS.md#12-troubleshooting) for the
issues hit during development: emulator offline/unauthorized, the hidden emulator
window (`-qt-hide-window`), 406 on an old WebView, blank page/server unreachable,
stale path configuration, the OkHttp OSGI manifest, Kotlin metadata, and
cleartext HTTP.

Quick checks:

```bash
# A device must be authorized and online
adb devices

# Signed-out mobile home must redirect to mobile sign-in
curl -I http://localhost:3000/mobile/home

# Signed-out tenant page requires a real company uuid; expect 302 to sign-in when signed out
curl -I http://localhost:3000/mobile/companies/00000000-0000-0000-0000-000000000000/home

# Staff sign-in shell (signed out)
curl -I http://localhost:3000/mobile/admin/sign_in

# Path configuration must be reachable
curl http://localhost:3000/configurations/android_v1.json
```
