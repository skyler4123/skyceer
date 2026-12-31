# Dev email preview — Mailpit inbox + Rails mail previews

> **Scope**: local development only. Nothing here runs in production or test:
> production delivers through Resend SMTP (`config/initializers/mailer.rb`),
> test uses `:test` capture, and the `mailpit` service exists only in
> `docker-compose.yml` (never `docker-compose.production.yml`). Every
> environment renders the same system from-address (`MAIL_FROM_ADDRESS`,
> `no-reply@skyceer.com`); only production leaves the machine.

Two complementary ways to see the email the app sends, without a real mailbox:

| Tool | URL | Shows |
|---|---|---|
| **Mailpit inbox** | http://localhost:8025 | The actual email your local flows just sent (real tokens, links work against your local account) |
| **Rails mail previews** | http://localhost:3000/rails/mailers/user_mailer | All 6 templates rendered on demand with fake data — no flow needed |

## Start it

```bash
docker compose up -d mailpit   # fake SMTP on 127.0.0.1:1025, UI on 127.0.0.1:8025
bin/dev                        # development mail goes to the mailpit service (smtp_address credential)
```

Mailpit holds mail **in memory only** — restarting the container (or the UI's
delete button) clears the inbox. It binds loopback only, so the token-bearing
mail never leaves your machine.

## Which flow produces which email

| Email (`UserMailer`) | Trigger it locally | Preview |
|---|---|---|
| `email_verification` | Sign up at `/sign_up`, or resend from the verification prompt | `/rails/mailers/user_mailer/email_verification` |
| `password_reset` | "Forgot password" on the sign-in page | `/rails/mailers/user_mailer/password_reset` |
| `passwordless` | Passwordless sign-in link request | `/rails/mailers/user_mailer/passwordless` |
| `invitation_instructions` | Create/provision an employee login, or resend invitation | `/rails/mailers/user_mailer/invitation_instructions` |
| `account_deletion_scheduled` | Schedule account deletion in the Privacy Center | `/rails/mailers/user_mailer/account_deletion_scheduled` |
| `account_deletion_reminder` | Sent by the purge sweeper 7 days before a scheduled purge (hard to trigger by hand) | `/rails/mailers/user_mailer/account_deletion_reminder` |

Mail is sent with `deliver_later`, so after triggering a flow give the
Solid Queue supervisor inside the web container (`bin/dev`) a second, then
refresh Mailpit.

## Previews use fake data only

`test/mailers/previews/user_mailer_preview.rb` renders every template with
`preview@example.com` / "Example Co" — rendering a preview never delivers
mail. One exception: the passwordless preview's mailer creates a
`SignInToken`, which needs a persisted user, so that preview lazily creates
a disposable `preview@example.com` account **in your local development
database only**. Delete that row to reset it. Never point previews at real
addresses, and never copy production data into the dev database to preview it.

## Troubleshooting

- **No mail in Mailpit?** Confirm the container is up (`docker compose ps`)
  and the job ran — mail is async. With delivery errors raised in
  development, a missing Mailpit fails the `ActionMailer::MailDeliveryJob`
  once and shows it in Mission Control at `/jobs`; start Mailpit and
  re-trigger the flow (e.g. resend the invitation/verification email).
- **Sign-up still works without Mailpit** — the mail job is after-commit and
  async, so only the email is lost, never the account. That's also why the
  failure is easy to miss without checking `/jobs`.
- **Preview page 404 in production/test** — expected. Action Mailer previews
  are enabled in development only.
- **Port already in use** — 1025/8025 must be free on the host; stop whatever
  holds them or adjust the `mailpit` ports in `docker-compose.yml`.

## Not covered here

Production delivery is Resend SMTP, configured in
`config/initializers/mailer.rb` from the production `resend_api_key`
credential (development/test credentials carry it empty, so no real mail
can be sent from those environments). This doc only makes *development*
mail visible; never point a preview or a dev flow at the production key.
