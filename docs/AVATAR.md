# Avatar System

## 1. Overview

The app implements an avatar system using Folder + StoredFile for backend storage and a Stimulus controller for frontend handling. The photo is an Employee-owned StoredFile (`system/employees/avatar`); User delegates to the first kept Employee. Users can view and update their avatar through a consistent interface.

---

## 2. Architecture

The avatar system consists of three main components:

| Component | File | Responsibility |
|-----------|------|---------------|
| **Helper** | `ui_helpers.js` (`avatar()`) | Generates avatar HTML markup |
| **Controller** | `avatar_controller.js` | Handles file selection and upload |
| **Backend** | `Employee` (`AvatarConcern` + `StoredFile` slot `avatar`) + `User#avatar` / `#avatar_url` delegation | User stores no photo (PDP, 2026-12-17) and `User` has no StoredFile slot: the methods delegate to `avatar_employee`; `PATCH /users/update_avatar` writes the Employee's StoredFile through `Storage::AttachService` |

---

## 3. Frontend Helper (`avatar()`)

**File**: `app/javascript/controllers/helpers/ui_helpers.js`

The `avatar()` helper generates HTML for displaying and optionally updating avatars. An avatar is editable only when **both** `updateUrl` and `paramName` are present; otherwise it renders read-only and emits no file input.

### Parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `url` | string | No | Current image URL; blank renders the fallback |
| `updateUrl` | string | No | Upload endpoint; omit to make the avatar read-only |
| `paramName` | string | No | Multipart key (e.g., `user[avatar]`) |
| `method` | string | No | HTTP method for upload (default: `PATCH`) |
| `className` | string | No | Sizing classes for the root element (default: `size-10`) |
| `shape` | string | No | Corner classes (default: `rounded-full`) |
| `fallback` | string | No | HTML for the empty state (e.g., mobile initials) |
| `badge` | boolean | No | Persistent camera badge for touch devices (default: `false`) |
| `reloadOnSuccess` | boolean | No | Reload after upload so client cache and header refresh (default: `false`) |
| `attributes` | string | No | Attributes for the root element (tooltip, id, …) |
| `innerAttributes` | string | No | Attributes for the inner circle (popover, …) |

### Usage Examples

**Read-only avatar:**
```javascript
${avatar({
  url: currentUser().avatar,
  attributes: `id="user_avatar" title="${currentUser().email}"`
})}
```

**Editable avatar (with upload):**
```javascript
${avatar({
  url: currentUser().avatar,
  updateUrl: Helpers.users_update_avatar_path(),
  paramName: "user[avatar]",
  reloadOnSuccess: true,
  attributes: `id="user_avatar_${currentUser().id}"`
})}
```

---

## 4. Frontend Controller (`AvatarController`)

**File**: `app/javascript/controllers/avatar_controller.js`

### Static Targets

| Target | Description |
|--------|-------------|
| `input` | Hidden file input element |
| `image` | The avatar image element |

### Static Values

| Value | Type | Description |
|-------|------|-------------|
| `uploadUrl` | String | Endpoint for uploading avatar |
| `paramName` | String | Form parameter name (e.g., "user[avatar]") |
| `method` | String | HTTP method (default: "PATCH") |
| `reloadOnSuccess` | Boolean | Clear the client cache and reload after upload (default: false) |

### Methods

#### `browse()`
Opens the hidden file input when user clicks on the avatar.

```javascript
browse() {
  this.inputTarget.click()
}
```

#### `upload(event)`
Handles file selection and upload:

1. **Instant Preview**: Reads selected file as DataURL and shows in `imageTarget`
2. **Upload**: Sends FormData to server via `fetchJson`
3. **Update**: Replaces the preview with the real URL from the server response.
   If the empty state was a fallback `<div>`, it is swapped for an `<img>`.
4. **Failure**: Restores the previous markup and toasts the server `errors`
5. **Reload**: With `reloadOnSuccess`, calls `clearClientCacheAndReload` so the
   header avatar and cached `currentUser().avatar` refresh together

```javascript
async upload(event) {
  const file = event.target.files[0]
  if (!file) return

  // 1. Instant Local Preview
  const reader = new FileReader()
  reader.onload = (e) => { this.imageTarget.src = e.target.result }
  reader.readAsDataURL(file)

  // 2. Prepare Generic FormData
  const formData = new FormData()
  formData.append(this.paramNameValue, file)

  try {
    const response = await fetchJson(this.uploadUrlValue, {
      method: this.methodValue,
      body: formData
    })

    // 3. Update with the real processed URL from the server
    if (response.url) {
      this.imageTarget.src = response.url
    }
    
    toast({ type: "success", message: response.message || "Updated successfully" })
  } catch (error) {
    toast({ type: "error", message: error.errors?.join(", ") || "Upload failed" })
  }
}
```

---

## 5. Backend Model (Employee StoredFile + User delegation)

The User has **no avatar attachment, no StoredFile slot, and no `avatar`
column** (removed 2026-12-17, PDP — see `docs/PERSONAL_DATA_PROTECTION.md`).
The photo is an **Employee-owned** `StoredFile` through the shared
`AvatarConcern` (`app/models/concerns/avatar_concern.rb`): `has_stored_file
:avatar`, stored in the hidden folder `system/employees/avatar` of that
employee's company (see `docs/STORAGE.md`). `AvatarConcern` was migrated from
Active Storage to StoredFile, not removed.

`Employee` owns the slot; `User` only delegates:

| Method | Owner | Returns | Description |
|--------|-------|---------|-------------|
| `avatar` | Employee | `StoredFile` \| `nil` | The current avatar record (`has_one :avatar`, scoped to `attachment_name: "avatar"`). |
| `avatar_url(variant = :profile)` | Employee | String | Mapped variant URL (`avatar.variant_url(mapped)`), falling back to `avatar.download_url`, then `/placeholders/default.png` when there is no avatar. |
| `avatar_employee` | User | `Employee` \| `nil` | First kept Employee (`order(:created_at, :id).first`); `nil` when the user has no employee record. Discarded employees never count. |
| `avatar_url(variant = :profile)` | User | String | `avatar_employee`'s `avatar_url(variant)`, or `""` when there is no employee or no avatar. |
| `avatar` | User | String \| `nil` | `avatar_url(:profile).presence` — payloads/layouts read this; `nil` renders the FE initials fallback. |

### Variants

`AvatarConcern::AVATAR_VARIANT_MAP` maps UI names to StoredFile variants:
`thumb` → `:mini` (50×50), `medium` → `:medium` (150×150), `profile` →
`:profile` (300×300), `card` → `:card` (400×250 fill), `full` → `:full`
(1200×1200), `display` → `:display` (800×800). `StoredFile` declares the
variants; `StoredFile#variant_url` intentionally does not call `.processed`, so processing stays lazy.

### Validation

Owner-level avatar validation lives in `AvatarConcern#acceptable_avatar`
(`validate :acceptable_avatar`): JPEG or PNG only, max 500KB
(`AVATAR_ACCEPTABLE_TYPES` / `AVATAR_MAX_FILE_SIZE` in
`config/initializers/constants.rb`), checked against the StoredFile's
`effective_content_type` / `effective_byte_size` (the blob's real values before
metadata sync). `StoredFile` also enforces its global MIME allowlist/size
limits. `Storage::AttachService` runs both layers before saving anything, so an
invalid upload creates no StoredFile and leaves any previous avatar intact.

---

## 6. Backend Controller (`Users::AvatarConcern`)

**File**: `app/controllers/users/avatar_concern.rb`

### Route

```
PATCH /users/update_avatar
```

### Action

```ruby
def update_avatar
  employee = current_user.avatar_employee
  unless employee
    render json: { errors: [ "You need an employee profile to set an avatar." ] },
           status: :unprocessable_content
    return
  end

  uploaded = begin
    params.require(:user).permit(:avatar)[:avatar]
  rescue ActionController::ParameterMissing
    nil
  end
  if uploaded.blank?
    render json: { errors: [ "Avatar is required" ] }, status: :unprocessable_content
    return
  end

  begin
    Storage::AttachService.call(
      owner: employee,
      attachment_name: "avatar",
      files: [ uploaded ],
      replace: true
    )
  rescue ActiveRecord::RecordInvalid => e
    errors = e.record.errors.full_messages
    errors = [ e.message ] if errors.empty?
    render json: { errors: errors }, status: :unprocessable_content
    return
  end

  render json: {
    url: current_user.avatar_url(:profile),
    message: "Avatar updated!"
  }
end
```

The upload writes to the **first** kept employee record (`avatar_employee`), in
that employee's company, even when started from another company's employee
profile — the header/User avatar always reads that same record, so the result is
consistent. A user with no employee record (fresh sign-up, customer,
unprovisioned staff) gets a 422. `replace: true` attaches the new StoredFile in
`system/employees/avatar` and destroys the previous avatar only after the new
one saves; a failed validation or upload keeps the old avatar and returns 422
`errors`.

### Response

**Success**:
```json
{
  "url": "/rails/active_storage/disk/...",
  "message": "Avatar updated!"
}
```

**Error**:
```json
{
  "errors": ["Avatar is too big (500KB)"]
}
```

Other error messages: `"Avatar is required"` (missing/blank param) and
`"Avatar must be a JPEG or PNG"` (type rejected).

---

## 7. Frontend Helper Function

**File**: `app/javascript/controllers/helpers/url_helpers.js`

```javascript
export const users_update_avatar_path = () => `/users/update_avatar`
```

---

## 8. Usage in Header

**File**: `app/javascript/controllers/home/header/authentication_controller.js`

```javascript
${avatar({
  url: currentUser().avatar,
  attributes: `id="user_avatar_${currentUser().id}" title="${currentUser().email}"`,
  ...
})}
```

---

## 9. Avatar Dropdown Menu

**File**: `app/javascript/controllers/users/avatar_popover_controller.js`

The popover menu holds two items: **Profile** and **Sign Out**. Shared by the
company header (`companies/layout_controller.js`) and the homepage header
(`home/header/authentication_controller.js`), so both behave the same.

**Profile** is a real link (`Helpers.myProfilePath()` from
`controllers/helpers/auth_helpers.js`), never a modal:

| Viewer | Target |
|---|---|
| `admin` / `super_admin` | `/admin/companies` |
| Owner/employee with an employee record | `/companies/:company_id/employees/:employee_id` for the current company, or the first cached employee record on pages without a company (homepage) |
| Any other signed-in user (no employee record) | `/redirect/profile` → homepage with a flash: "You need an employee account of a company to see your profile." |

The sidebar's "My Profile → Employee" item uses the same helper, so the two
links can never disagree.

```javascript
${avatar({
  url: currentUser()?.avatar,
  innerAttributes: popover({
    position: "bottom",
    html: `<div data-controller="users--avatar-popover"></div>`
  })
})}
```

The header avatar is read-only; editing lives on the Profile page.

---

## 10. Profile Pages (web + mobile)

| Page | Controller | Behaviour |
|---|---|---|
| Web employee profile (`/companies/:company_id/employees/:id`) | `app/javascript/controllers/companies/employees/show_controller.js` | Renders `user.avatar` in the identity block. Editable **only** when the employee's linked user is the signed-in user; everyone else sees it read-only. Tooltip: "Change avatar · JPG or PNG, up to 500KB". `reloadOnSuccess: true` clears the client cache and reloads so the header avatar refreshes too. |
| Mobile profile (`/mobile/companies/:company_id/employee`) | `app/javascript/controllers/mobile/companies/employees/show_controller.js` | Self-only page. Shows `user.avatar` with the employee's initials as fallback, a persistent camera badge, and the hint "Tap the photo to change it · JPG or PNG, up to 500KB". Upload updates the image in place and toasts — no reload. |

The mobile top bar reads the signed-in avatar from the layout's
`<body data-user-avatar="…">` (via `mobileHeader()`), with initials as fallback.
After an in-place upload the avatar controller updates every
`[data-current-user-avatar]` image and the body dataset, so the top-right
Profile circle updates without a reload.

Payloads:

- Web: `Companies::EmployeesController#format_employee` includes `user.avatar`.
- Mobile: `Mobile::Companies::EmployeesController#profile_payload` includes `user.avatar`.

Both pages post to the same `PATCH /users/update_avatar`; no new endpoint or
migration. Only the signed-in user's own avatar can be changed.

---

## 11. Best Practices

1. **Always use `avatar()` helper** - Never manually write `<img>` tags for avatars
2. **Provide fallback URL** - Handle cases where avatar is not yet set
3. **Use appropriate variant** - `profile` (300x300) for most displays
4. **Handle errors gracefully** - Show toast notifications on failure
5. **Give touch users an affordance** - `badge: true` renders a camera badge; hover overlays are desktop-only
6. **Only own avatar is editable** - The endpoint updates `current_user`, so gate the editor on `user.id === currentUser().id`

---

*End of file*