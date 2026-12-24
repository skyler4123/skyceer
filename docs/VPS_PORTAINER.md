# VPS Swarm + Portainer bootstrap (`bin/setup_portainer`)

One command from your machine provisions a **fresh Ubuntu VPS**: installs
Docker, initialises Docker Swarm (autolocked), and deploys Portainer from
[`docker-compose.portainer.yml`](../docker-compose.portainer.yml).

> This feature assumes the VPS is running Ubuntu — only Ubuntu is supported.
> The script logs that at startup, then verifies `/etc/os-release` on the box
> (`ID=ubuntu`) over SSH and exits **before** installing anything on a
> non-Ubuntu system. Ubuntu 22.04 / 24.04 are the tested targets.

Non-goals: deploying the Skyceer app stack, joining worker nodes, opening
firewall rules for you, or putting a real TLS certificate/domain in front of
Portainer (self-signed on `:9443` for now).

## Prerequisites

### On your machine

- `bash`, `ssh`, `scp` (script checks for `ssh`/`scp` in preflight).
- An SSH **private** key. The private key stays only on your machine; the VPS
  only ever receives the matching public key. Generate a dedicated pair:

  ```bash
  ssh-keygen -t ed25519 -f ~/.ssh/skyceer_vps -C skyceer-vps
  chmod 600 ~/.ssh/skyceer_vps
  ```

  Register the **public** key (`~/.ssh/skyceer_vps.pub`) when creating the
  server — DigitalOcean: droplet SSH-keys / cloud-init; AWS: EC2 key pair
  injected into `authorized_keys` for the `ubuntu` user — or copy it over an
  existing login with `ssh-copy-id -i ~/.ssh/skyceer_vps.pub <user>@<ip>`.

### On the VPS

- Ubuntu 22.04 or 24.04, reachable over SSH with the key above.
- For a non-root SSH user (`ubuntu` on AWS), passwordless `sudo`
  (`sudo -n` is used; without it the script stops at Step 4).

### Find the two IPs

| Value | Where to get it |
|---|---|
| Public IP | Provider console (droplet/EC2 public IPv4) — SSH target and Portainer URL |
| Private IP | VPS private/VPC IPv4, e.g. on the box: `ip -4 addr show scope global` — used as `docker swarm init --advertise-addr` |

## Configuration (`.env`)

Secrets live in the repo-root `.env` (git-ignored — never commit it, never
paste real values into issues, PRs, or screenshots). The script parses
`.env` key-by-key like `bin/docker_push`: it never sources/executes the
file, and never prints secret values (the SSH user, IPs, and key *path* are
safe to log; key *contents* are never read).

| Key | Required | Meaning |
|---|---|---|
| `VPS_PUBLIC_IP` | yes | SSH target + final Portainer URL |
| `VPS_PRIVATE_IP` | yes | Swarm `--advertise-addr` (must be an IPv4 address of the box) |
| `VPS_SSH_PRIVATE_KEY_PATH` | yes | Path to the **private** key on your machine, e.g. `VPS_SSH_PRIVATE_KEY_PATH=~/.ssh/skyceer_vps` |
| `VPS_SSH_USER` | no (default `root`) | `ubuntu` on AWS images |

**Required-key check:** before any SSH/SCP, the script verifies every
required key is present and non-empty. If any are missing it lists each one
by name (`Missing required ENV in .env: <NAME>`), exits `1`, and makes no
connection. Shell-exported values win over `.env`, so CI or a one-off run can
override without editing the file.

Example `.env` additions (placeholder values — do not commit the real file):

```bash
VPS_PUBLIC_IP=203.0.113.10
VPS_PRIVATE_IP=10.108.0.2
VPS_SSH_USER=root
VPS_SSH_PRIVATE_KEY_PATH=~/.ssh/skyceer_vps
```

## Production stack secrets: stack env must match Rails credentials

When deploying the application stack (`docker-compose.production.yml`)
through Portainer or another third-party orchestrator, there is no local
`.env` file on the server: set every `${...}` variable the compose file
interpolates as **stack environment variables** instead (`WEB_JOB_IMAGE_NAME`,
`RAILS_MASTER_KEY`, `POSTGRES_USER`, `POSTGRES_PASSWORD`,
`POSTGRES_QUEUE_USER`, `POSTGRES_QUEUE_PASSWORD`,
`CENTRIFUGO_API_KEY`, `CENTRIFUGO_TOKEN_HMAC_SECRET_KEY`,
`CENTRIFUGO_ADMIN_PASSWORD`, `CENTRIFUGO_ADMIN_SECRET`,
`MEILISEARCH_API_KEY`). Locally, the equivalent single source
is the repo-root `.env` read by `bin/docker_production` (local dev only).

**The same secret lives in two places, and the two copies must match.**
The infra containers receive their values from the stack env / `.env`,
while the Rails app reads its counterparts from production credentials
(`bin/rails credentials:edit -e production`; keys are the lowercased env
names), falling back to the defaults in `config/initializers/constants.rb`
and `config/database.yml`. The `web` service deliberately receives only
`RAILS_MASTER_KEY` from the stack env — it does **not**
receive the `POSTGRES_*`, `MEILISEARCH_API_KEY`, or `CENTRIFUGO_*` values,
so for those, the credentials side is what Rails actually uses:

| Stack env key (`.env` locally) | Infra container receives | Rails counterpart | If the two differ |
|---|---|---|---|
| `POSTGRES_USER` | postgres: `POSTGRES_USER` | credentials `postgres_user` (`config/database.yml`) | Database authentication fails at boot |
| `POSTGRES_PASSWORD` | postgres: `POSTGRES_PASSWORD` | credentials `postgres_password` | Database authentication fails at boot |
| `POSTGRES_QUEUE_USER` | postgres-queue: `POSTGRES_USER` | credentials `postgres_queue_user` (`config/database.yml`) | Queue database authentication fails at boot |
| `POSTGRES_QUEUE_PASSWORD` | postgres-queue: `POSTGRES_PASSWORD` | credentials `postgres_queue_password` | Queue database authentication fails at boot |
| `MEILISEARCH_API_KEY` | meilisearch: `MEILI_MASTER_KEY` | credentials `meilisearch_api_key` / constants default | Rails search calls are rejected (401) |
| `CENTRIFUGO_API_KEY` | websocket: `CENTRIFUGO_HTTP_API_KEY` | credentials `centrifugo_api_key` / constants default | Centrifugo admin API authentication fails |
| `CENTRIFUGO_TOKEN_HMAC_SECRET_KEY` | websocket: `CENTRIFUGO_CLIENT_TOKEN_HMAC_SECRET_KEY` | credentials `centrifugo_token_hmac_secret_key` / constants default | Realtime token verification fails |
| `RAILS_MASTER_KEY` | web: `RAILS_MASTER_KEY` | Decrypts `config/credentials/production.yml.enc` baked into the image | Credentials are undecryptable; boot fails |

Also note: in the production credentials, `postgres_host` must be
`postgres` (the compose service name) for the stack network. Exceptions
that live in only one place: `CENTRIFUGO_ADMIN_PASSWORD` /
`CENTRIFUGO_ADMIN_SECRET` are Centrifugo-dashboard-only (Rails never reads
them), while `WEB_JOB_IMAGE_NAME` is a deployment setting, not a paired
secret, and `ASSUME_SSL` is not an env var at all (hardcoded `true` in
`config/initializers/constants.rb`). It is the developer's responsibility to keep both
copies of every paired secret identical — matching the committed
dev-default values is what makes a fresh local stack boot, and a real
server must set strong values in *both* places.

**Rotating a paired secret:**

1. Update the production credentials — the source Rails reads:
   `bin/rails credentials:edit -e production` (never write real values
   into docs, issues, PRs, or screenshots).
2. Run `bin/docker_push` so the re-encrypted credentials are baked into a
   new image.
3. Update `WEB_JOB_IMAGE_NAME` to the tag it prints, and set the *same*
   new values in the stack env / local `.env` for the infra keys above.
4. Redeploy the stack (Portainer redeploy, or locally
   `bin/docker_production`).

Postgres caveat: changing `POSTGRES_PASSWORD` (or `POSTGRES_USER`) in
the env alone does not rotate the credentials of an already-initialized
`postgres_data` volume — run `ALTER USER … PASSWORD …` inside the database
(or reset the volume, losing its data) as part of the rotation, in step
with the env and credentials change. The same applies to the
`POSTGRES_QUEUE_*` pair and the `postgres_queue_data` volume.

## Firewall / security group

Open these at the provider (the script does not — and must not guess at —
your cloud firewall):

| Port | Purpose |
|---|---|
| `22/tcp` | SSH |
| `2377/tcp` | Swarm management |
| `7946/tcp+udp` | Swarm node gossip |
| `4789/udp` | Swarm overlay traffic |
| `9000/tcp` | Portainer HTTP |
| `9443/tcp` | Portainer HTTPS (use this one) |

Prefer `9443` for browsing; treat `9000` as convenience/debug only.

## Run it

```bash
bin/setup_portainer --dry-run   # print every local + remote command, change nothing
bin/setup_portainer             # provision, init swarm, deploy Portainer
bin/setup_portainer --help
```

Every step is logged with a timestamp (`Step N/9: …`) and each command is
echoed before it runs; remote output streams live. Any failure stops the
script at that step with exit `1`. Re-running is safe: Docker installation
and `docker swarm init` are skipped when already done, and
`docker stack deploy` updates the existing stack.

What the steps do:

1. **Local preflight** — `ssh`/`scp` present, stack file present, key file
   exists (permissions looser than `600` warn).
2. **SSH probe** — batch-mode connection test to `<user>@<VPS_PUBLIC_IP>`.
3. **Ubuntu gate** — remote `/etc/os-release` must report `ID=ubuntu`.
4. **Docker** — `apt-get update` + install `docker.io curl git` (skipped if
   Docker already runs), then `systemctl enable --now docker`. This
   deliberately skips `apt upgrade -y` to keep provisioning fast and
   predictable on a fresh box.
5. **Swarm** — `docker swarm init --autolock --cert-expiry 8760h0m0s
   --advertise-addr <VPS_PRIVATE_IP>` (skipped if already active).
6. **Copy** `docker-compose.portainer.yml` to the box (`scp`).
7. **Deploy** — `docker stack deploy -c ~/docker-compose.portainer.yml portainer`.
8. **Verify** — poll `curl -k https://localhost:9443` on the box for ~60s.
9. **Summary** — Portainer URLs, firewall reminder, unlock reminder.

## First login

Open `https://<VPS_PUBLIC_IP>:9443` (the browser will warn about the
self-signed certificate — expected) and create the Portainer admin user on
first visit. The script never sets or knows this password. Do not reuse a
Portainer password from another project.

## Swarm autolock — save the unlock key

`--autolock` means Swarm locks on reboot. `docker swarm init` prints a
one-time unlock key during Step 5: **copy it into your password manager
immediately.** It is shown on your terminal only — the script does not write
it to any file. After a reboot, unlock with:

```bash
ssh -i ~/.ssh/skyceer_vps <user>@<VPS_PUBLIC_IP>   # your normal SSH invocation
sudo docker swarm unlock   # then paste the saved unlock key
```

Certificates expire after the `--cert-expiry 8760h0m0s` window (1 year);
rotate with `docker swarm ca rotate` before then if you keep the node.

## Re-run / update

Running `bin/setup_portainer` again is the update path: it re-checks the
Ubuntu gate, skips anything already installed, re-copies
`docker-compose.portainer.yml`, and re-deploys the `portainer` stack.

## Teardown (manual, on the VPS)

```bash
docker stack rm portainer
docker swarm leave --force   # destroys this node's swarm membership/state — be sure
```

Optionally delete `~/docker-compose.portainer.yml` on the box afterwards.

## Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| `Missing required ENV in .env: …` | Add the named key(s) to repo-root `.env` (see table above); script exits before connecting. |
| `ERROR: This feature assumes the VPS is running Ubuntu. Detected ID=…` | Non-Ubuntu image. Rebuild the droplet/instance from an Ubuntu 22.04/24.04 image; no changes were made. |
| SSH probe fails | Wrong `VPS_SSH_USER`, public key not installed on the box, wrong `VPS_SSH_PRIVATE_KEY_PATH`, or key permissions stricter/looser than expected (`chmod 600`). |
| `swarm init` advertise error | `VPS_PRIVATE_IP` is not an address owned by the box. Re-check with `ip -4 addr` on the box. |
| Verify step times out | Stack may still be pulling images, or the firewall is blocking `9443`. Check on the box: `docker stack services portainer`, `docker service logs portainer_portainer`. |
| Swarm locked after reboot | Expected with `--autolock`; run `docker swarm unlock` with the saved key (see above). |

## Related

- `bin/docker_push` — the established pattern this script mirrors (`.env`
  parsing, hidden secrets, `--dry-run`, step logging), for pushing the
  Skyceer production image.
- `docker-compose.production.yml` — the application stack; note it already
  uses host port `8000`, which is why the Portainer stack does not publish
  `8000`.
