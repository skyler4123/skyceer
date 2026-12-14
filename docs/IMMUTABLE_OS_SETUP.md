# Skyceer on Immutable OS (Distrobox + Docker + VS Code)

> **Scope**: generic Immutable OS (Bazzite, Silverblue, Bluefin, Aurora) with Bazzite callouts.
> Distrobox container: Ubuntu 22.04. Ruby 4.0.10 via **rbenv**. Follows `COMMANDS.md` + `docker-compose.yml`.

## 0. Why Distrobox

Immutable OS keeps `/usr` read-only — you cannot `dnf install ruby postgres` on the host.
All Skyceer development happens **inside a Distrobox container**:

- Host stays clean (only Distrobox + exported VS Code launcher).
- Container holds Ruby, Docker, system libs, gems.
- `$HOME` is shared — the repo cloned on the host is visible in-box at the same path.
- Docker runs nested (container-in-container), so the `vfs` storage-driver fix in §2.5 is mandatory.
- The box **shares the host network** (no `--unshare-all`), so `localhost` means the
  same host on the host, in the box, and in the browser. See §2.2.

### 0.1 Golden rule: install every tool inside the box

The box is only a perfect stand-in for a normal dev machine when it owns the whole
toolchain. Install **everything** the project needs inside it — git, build tools,
libpq, ImageMagick, the Postgres client, Chromium, Docker, Ruby, bundler, foreman,
VS Code. Do not keep a host copy "just for one command".

A tool that exists only on the host splits the environment: two Rubies, two database
clients, two sets of credentials. That split is what pushes a setup onto a container
IP instead of a service name, and the compose `web` container is the only development
environment this repo documents (`docs/ENVIRONMENT.md` §1.1). With every tool in the box,
`bin/dev`, `docker compose exec web bin/rails`,
`docker compose exec web bundle exec parallel_rspec`, `psql`, `docker compose`, and the
browser all agree on the same host.

| Layer | What must be installed **in the box** | Where |
|---|---|---|
| Container runtime | `docker.io`, systemd, `vfs` storage driver | §2.4–§2.5 |
| Editor | VS Code (`code` on PATH) | §2.7 |
| Build/runtime deps | build-essential, openssl/libpq/sqlite/xml/ffi headers, ImageMagick, `postgresql-client` | §3.2 |
| Browser tests | `chromium` + `chromium-driver` | §3.2 |
| Ruby | rbenv 4.0.10, bundler, foreman | §3.3 |
| Repo | shared `$HOME`, no second clone | §3.1 |

## 1. Prerequisites (host)

| Host | What to check |
|------|---------------|
| Bazzite | Distrobox is preinstalled. Verify with `distrobox --version`. |
| Silverblue / Bluefin / Aurora | Install Distrobox first (`rpm-ostree install distrobox` + reboot, or `brew install distrobox`). |
| All | Hardware virtualization enabled; ~20 GB free disk (images + gems + postgres data). |

No host Ruby, Postgres, or Redis needed — everything lives in the box + `docker compose`.
The same applies to every other app tool: no Ruby, database client, browser driver, or
Docker command in this guide is a host install (§0.1).

## 2. Part A — Container + Docker + VS Code

Run these on the **host**. This is the provided Bazzite guide, preserved verbatim with notes.

### 2.1 Remove existing Distrobox (if any)

```bash
distrobox stop dev
distrobox rm -f dev
```

### 2.2 Create new Distrobox with Ubuntu 22.04

```bash
distrobox create \
  --root \
  --image ubuntu:22.04 \
  --name dev \
  --init \
  --additional-packages "systemd libpam-systemd" \
  --yes
```

Notes:

- `--init` + `systemd` is what lets `systemctl enable docker` work inside the box.
- **Do not add `--unshare-all` or `--unshare-netns`.** Either one gives the box its own
  network namespace, so the host browser can only reach Rails at the container IP
  (`10.88.0.2`) and every dev credential has to carry that IP. Without them the box
  shares the host network: `localhost` is identical on the host, in the box, and in the
  browser, which is how the published compose ports (`:3000`, `:7700`, `:8000`, `:4000`)
  reach you. Distrobox's own nested-Docker example uses `--unshare-all`; this guide
  deliberately trades that isolation for `localhost` parity (`docs/ENVIRONMENT.md` §1.1).
  `--init` already unshares the process namespace systemd needs, so systemd keeps working.
- `--root` matches the rest of this guide (`distrobox enter --root dev`). Rootless also works but then drop `sudo` and fix socket paths — not covered here.

> **Already created the box with `--unshare-all`?** Recreate it with the command above.
> `$HOME` (repo, `config/credentials`, shell rc changes, a host-side `~/.rbenv`) is shared
> and survives. Everything else is inside the container: apt packages, Docker, VS Code,
> `/root/.rbenv`, images, and compose volumes. Redo §2.4–§3.7 after recreating.

### 2.3 Enter the container

```bash
distrobox enter --root dev
```

All steps from here (§2.4–§4) run **inside the box**.

### 2.4 Install Docker

```bash
sudo apt update
sudo apt install -y docker.io
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
```

Exit and re-enter for the group change to take effect:

```bash
exit
distrobox enter --root dev
```

### 2.5 Fix Docker storage driver (required for nested containers)

Overlayfs does not nest reliably, so force `vfs`:

```bash
sudo systemctl stop docker
sudo mkdir -p /etc/docker
echo '{
  "storage-driver": "vfs"
}' | sudo tee /etc/docker/daemon.json
sudo rm -rf /var/lib/docker/*
sudo systemctl start docker
```

> Warning: `rm -rf /var/lib/docker/*` wipes images in the box. Only run it right after creating the box.

### 2.6 Verify Docker

```bash
systemctl status docker
docker run hello-world
```

### 2.7 Install VS Code

```bash
sudo apt update
sudo apt install -y wget gpg
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
sudo install -D -o root -g root -m 644 packages.microsoft.gpg /etc/apt/keyrings/packages.microsoft.gpg
echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/keyrings/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null
sudo apt update
sudo apt install -y code
```

### 2.8 Export VS Code to host

```bash
distrobox-export --app code
```

- Always enter the container with: `distrobox enter --root dev`
- Docker starts automatically when the container starts (`systemctl enable docker` + `--init`).
- VS Code appears in the host application menu shortly after export.

## 3. Part B — Skyceer inside the box

All commands below run **inside** `distrobox enter --root dev`. Every tool below is a
box install, never a host install — that is what keeps `localhost` identical everywhere (§0.1).

### 3.1 Locate the repo (do not double-clone)

Distrobox shares `$HOME`, so a host clone is already visible in-box at the same path:

```bash
ls ~/Documents/skyceer/docker-compose.yml
cd ~/Documents/skyceer
```

If the repo is not there yet, clone it once (host or box — same filesystem):

```bash
git clone <skyceer-remote-url> ~/Documents/skyceer
cd ~/Documents/skyceer
```

### 3.2 System dependencies

Runtime + build deps from `Dockerfile` (plus headers needed to compile Ruby 4.0.10):

```bash
sudo apt update
sudo apt install -y git curl build-essential pkg-config \
  libssl-dev zlib1g-dev libreadline-dev libyaml-dev \
  libsqlite3-dev libxml2-dev libxslt1-dev libcurl4-openssl-dev libffi-dev \
  libpq-dev libjemalloc2 imagemagick postgresql-client \
  chromium chromium-driver
```

`chromium` covers `selenium-webdriver` system tests (`Gemfile` `:test` group).

### 3.3 Ruby 4.0.10 via rbenv

`.ruby-version` and `Dockerfile` both pin `4.0.10` — Ubuntu 22.04's apt ruby is too old for Rails 8, so use rbenv:

```bash
curl -fsSL https://github.com/rbenv/rbenv-installer/raw/HEAD/bin/rbenv-installer | bash
echo 'export PATH="$HOME/.rbenv/bin:$HOME/.rbenv/shims:$PATH"' >> ~/.bashrc
echo 'eval "$(rbenv init - bash)"' >> ~/.bashrc
exec $SHELL
rbenv install 4.0.10
rbenv global 4.0.10
ruby -v   # => ruby 4.0.10
gem install bundler foreman
```

`foreman` is required by `bin/dev` (`Procfile.dev`: web + css + job).

### 3.3b Box-native Ruby for non-root shells

`distrobox enter --root dev` runs as root, so §3.3 installs rbenv into container-local `/root/.rbenv` — compiled against the box's glibc 2.35 / OpenSSL 3.0, and working. But Distrobox shares `$HOME`, so any **non-root** shell in the same box (a second terminal, an agent session) resolves the **host-compiled** `~/.rbenv/versions/4.0.10` instead. That binary's `openssl.so` requires `GLIBC_2.38` + `OPENSSL_3.4.0`, which Ubuntu 22.04 does not have.

Symptom: `ruby -v` prints fine, but any `bundle exec` that loads openssl (e.g. `parallel_rspec`, via `parallel/serializer`) dies with:

```
.../openssl.so: /lib/x86_64-linux-gnu/libc.so.6: version `GLIBC_2.38' not found
```

Same box, same repo — different user, different Ruby. Diagnose with:

```bash
rbenv root   # shared ~/.rbenv (host build) vs container-local /root/.rbenv (box build)
ruby -ropenssl -e 'puts OpenSSL::VERSION'   # fails on the host-compiled build
```

Fix — install a box-native Ruby under a **separate** `RBENV_ROOT` (never reinstall over the shared `~/.rbenv`; that would break host-side runs):

```bash
export BOX_RBENV="$HOME/<separate-rbenv-root>"   # any path outside ~/.rbenv
mkdir -p "$BOX_RBENV/versions"
"$HOME/.rbenv/plugins/ruby-build/bin/ruby-build" 4.0.10 "$BOX_RBENV/versions/4.0.10"
export PATH="$BOX_RBENV/versions/4.0.10/bin:$PATH"
gem install bundler --no-document
cd ~/Documents/skyceer && bundle install
```

Notes:

- Call the `ruby-build` binary directly — a fresh `RBENV_ROOT` carries no plugins, so plain `rbenv install` fails with `rbenv: no such command 'install'`.
- Keep the `PATH` export per-command (or in a box-only snippet) — never append it to the shared `~/.bashrc`, or host shells will pick up the box build and break the other way around.

Verify:

```bash
ruby -ropenssl -e 'puts OpenSSL::VERSION'   # loads, no missing libs
bundle check                                # Gemfile resolves with the box Ruby
```

### 3.4 Bundle install

```bash
cd ~/Documents/skyceer
bundle install
```

### 3.5 Credentials keys

The dev `web` container decrypts with the bind-mounted key for the environment the
command runs in: `config/credentials/development.key` for the server,
`config/credentials/test.key` for `docker compose exec web bundle exec rspec`.
No `RAILS_MASTER_KEY` export is needed — and must not be set, because Rails reads
`ENV["RAILS_MASTER_KEY"]` **before** the key file and would decrypt the wrong
environment's credentials.

```bash
ls config/credentials/development.key config/credentials/test.key   # must exist; never commit them
```

Only the test compose variants (`docker-compose.rspec-test.yml`,
`docker-compose.seed-test.yml`) and production still take `RAILS_MASTER_KEY`,
because their images carry no key file (`.dockerignore` excludes it):

```bash
RAILS_MASTER_KEY=$(cat config/credentials/test.key) docker compose -f docker-compose.rspec-test.yml up -d
```

### 3.6 Start infrastructure

```bash
docker compose up -d
docker compose ps
```

What comes up (`docker-compose.yml`):

| Service | Image | Port | Purpose |
|---------|-------|------|---------|
| postgres | `postgres:18.3` | 5432 | primary + queue DB (`config/database.yml`) |
| redis (valkey) | `valkey/valkey:9.1-alpine` | 6379 | Kredis counters, cache pub/sub (`config/redis/shared.yml`) |
| meilisearch | `getmeili/meilisearch:v1.53.1` | 7700 | dynamic search (`docs/MEILISEARCH.md`) |
| websocket | `centrifugo/centrifugo:v6` | 8000 | realtime (`docs/WEBSOCKET.md`) |
| minio | `minio/minio:latest` | 9000/9001 | S3-compatible storage + console |
| mock-api | `golang:1.22-alpine` | 4000 | mock bank gateway (`docs/MOCK_API.md`) |

The compose file already carries `:z` volume flags — keep them (SELinux on Atomic hosts).

### 3.7 Start the stack

```bash
bin/dev                   # docker compose up -d + follow the web log
```

The `web` container runs `db:prepare` and `assets:precompile` on boot and serves Puma on
`:3000`. `bin/setup` is the same entry point (`bin/setup --skip-server` starts detached).
Asset, CSS, or JS changes need `docker compose restart web`; there is no watcher process.

Seed with sample data when needed:

```bash
docker compose exec web bin/rails db:seed   # Seed::DemoService, development/test only (see docs/INIT_AND_ENRICH.md)
```

### 3.8 Verify

```bash
curl -f http://localhost:3000/up            # Rails health (or open http://localhost:3000)
curl -f http://localhost:7700/health        # Meilisearch
curl -f http://localhost:8000/health        # Centrifugo
curl -f http://localhost:4000/api/v1/ping   # Mock API
```

Browser checks: Rails `http://localhost:3000`, MinIO console `http://localhost:9001` (minioadmin/minioadmin).

Then run the same health check **from a host terminal**, outside the box:

```bash
curl -f http://localhost:3000/up
```

It must answer. If only `http://10.88.0.2:3000/up` answers, the box was created with an
isolated network namespace — recreate it per §2.2.

## 4. VS Code workflow

- Launch the exported **VS Code** from the host app menu, then File → Open Folder → `/var/home/<you>/Documents/skyceer` (same path as `~/Documents/skyceer` in-box).
- Recommended extensions (install inside VS Code): Ruby LSP, Tailwind CSS IntelliSense, EditorConfig.
- Editing credentials from the box (per `COMMANDS.md`). This is the one Rails command
  that stays on the host/in-box beside your editor: it only reads the key file and never
  connects to Postgres, Redis, or Meilisearch.

```bash
EDITOR="code --wait" bin/rails credentials:edit
```

If `code` is not on PATH in-box, run `distrobox-export --app code` again or use `EDITOR=nano`.

## 5. Daily workflow

```bash
distrobox enter --root dev
cd ~/Documents/skyceer
docker compose up -d
bin/dev
```

- Run git inside the box so SSH/GPG and line endings stay consistent.
- The box shares the host network — `http://localhost:3000` works from the host browser and from inside the box.
- Stop infra when done: `docker compose stop` (keeps data volumes).

## 6. Troubleshooting

| Symptom | Cause / Fix |
|---------|-------------|
| `docker: permission denied` | Group change not applied → `exit`, then `distrobox enter --root dev` again (§2.4). |
| Docker fails to start / overlay errors | `vfs` fix missing → redo §2.5, check `/etc/docker/daemon.json`. |
| `connection refused` on `:4000` | Mock API container down → `docker compose restart mock-api` (`docs/MOCK_API.md` §8). |
| `localhost:3000` refused from the host browser, but `10.88.0.2:3000` answers | Box was created with `--unshare-all`/`--unshare-netns` (own network namespace) → recreate per §2.2. |
| Mock payment webhook never arrives | `MOCK_*_WEBHOOK_URL` points at `localhost` — inside the mock container that is the container itself → use `http://host.docker.internal:3000/...` (`docs/MOCK_API.md` §8). |
| Docker images / in-box Ruby gone after recreating the box | Expected: apt packages, Docker, VS Code, `/root/.rbenv`, images, and volumes live inside the container. `$HOME` (repo, credentials) survives → redo §2.4–§3.7. |
| `connection refused` on `:7700` | Meilisearch down → `docker compose up -d meilisearch` (`docs/MEILISEARCH.md` §10). |
| `AEAD authentication tag verification failed` (credentials) | A `RAILS_MASTER_KEY` in the container env is winning over `config/credentials/<env>.key` — Rails reads ENV first, so a development key breaks test boot → drop the var and let the bind-mounted key decrypt (§3.5). |
| Port conflict (`:5432`, `:6379`) | A host-level postgres/redis is running → stop the host service or remap ports. |
| `tmp/pids/server.pid` stale | Normally auto-removed by the compose `web` command; else `rm -f tmp/pids/server.pid`. |
| SELinux denials on volumes | Ensure `:z` flags intact in `docker-compose.yml`; never remove them on Atomic hosts. |
| RSpec suite DB | `docker compose exec web bundle exec parallel_rspec -n 12` runs against `skyceer_test*`; the container sets `TEST_RUN_INSIDE_DOCKER` and reads the bind-mounted `test.key`. For a clean single-process run use `docker compose exec web bundle exec rspec`, or `docker-compose.rspec-test.yml` (`COMMANDS.md:10`). |
| `openssl.so: ... version 'GLIBC_2.38' not found` (or `OPENSSL_3.4.0 not found`) on any `bundle exec` | Host-compiled `~/.rbenv` Ruby leaking into a non-root box shell via shared `$HOME` → install a box-native Ruby under a separate `RBENV_ROOT` (§3.3b). |
| `rbenv: no such command 'install'` | Fresh `RBENV_ROOT` carries no plugins → call the `ruby-build` binary directly (§3.3b). |
| Seed run | Use `docker-compose.seed-test.yml` per `COMMANDS.md:8`. |

## 7. File Reference

| File | Why it matters here |
|------|---------------------|
| `docker-compose.yml` | All infra services, ports; dev `web` decrypts with the bind-mounted credentials key |
| `docker-compose.rspec-test.yml` / `docker-compose.seed-test.yml` | Test + seed compose variants (`COMMANDS.md:8-10`) |
| `Dockerfile` | `RUBY_VERSION=4.0.10`, apt deps mirrored in §3.2 |
| `.ruby-version` | Ruby pin consumed by rbenv |
| `Gemfile` | Rails 8.0.4, pg/sqlite, selenium (needs chromium) |
| `config/database.yml` | pg primary/queue (needs postgres :5432), sqlite cache/cable |
| `config/redis/shared.yml` | Redis URL from the `REDIS_URL_*` constants (default `redis://127.0.0.1:6379/0`) |
| `config/initializers/meilisearch.rb` | Consumes `MEILISEARCH_HOST` / `MEILISEARCH_API_KEY` (default `http://localhost:7700`); see `docs/ENVIRONMENT.md` |
| `Procfile.dev` / `bin/dev` | foreman web + css + job |
| `bin/setup` | bundle + `db:prepare` entry point |
| `mock_api/main.go` | Mock bank API; `MOCK_PUBLIC_BASE_URL` / `MOCK_RAILS_BASE_URL` defaults (`docs/MOCK_API.md`) |
| `COMMANDS.md` | canonical compose + credentials commands |
| `docs/MOCK_API.md` §8 | mock-api troubleshooting |
| `docs/MEILISEARCH.md` §10 | meilisearch pitfalls |
| `docs/INIT_AND_ENRICH.md` | what `db:seed` creates |

---

*End of document*
