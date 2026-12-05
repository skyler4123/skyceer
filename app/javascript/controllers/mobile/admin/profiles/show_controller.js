import { Controller } from "@hotwired/stimulus"
import { avatar, escapeHtml, translate, form } from "controllers/helpers/ui_helpers"
import { mobileInitials, mobileMain, mobileHeader, renderMobileError } from "controllers/helpers/mobile_helpers"
import { mobileAdminRoleLabel } from "controllers/helpers/mobile_admin_helpers"

// Staff profile — signed-in account card, avatar upload and sign out.
// Fields are read-only on mobile; avatar upload is the only writer.
// Depends on BE: Mobile::Admin::ProfilesController#show
// Endpoints: GET /mobile/admin/profile(.json); PATCH /users/update_avatar; DELETE /mobile/sign_out
// Docs: docs/MOBILE.md §3-§4
export default class Mobile_Admin_Profiles_ShowController extends Controller {
  async connect() {
    try {
      /** @type {{ admin: { name: string, email: string, phone_number: string|null,
       *           username: string|null, system_role: string, avatar: string|null } }} */
      const data = await fetchJson(this.element.dataset.jsonUrl)
      this.element.innerHTML = this.contentHTML(data)
    } catch (error) {
      renderMobileError(this.element, error, () => this.connect())
    }
  }

  contentHTML({ admin }) {
    return `
      ${mobileHeader({ title: "Profile", avatarName: admin.name })}
      ${mobileMain(`
        <div class="flex flex-col gap-4">
          <section class="flex flex-col items-center rounded-xl border border-line bg-card p-6 text-center shadow-sm">
            ${avatar({
              url: admin.avatar,
              updateUrl: Helpers.users_update_avatar_path(),
              paramName: "user[avatar_attachment]",
              className: "h-20 w-20",
              shape: "rounded-full",
              fallback: `<span class="flex h-full w-full items-center justify-center bg-primary/10 text-2xl font-bold text-primary">${escapeHtml(mobileInitials(admin.name))}</span>`,
              badge: true
            })}
            <p class="mt-2 text-xs text-muted-foreground">${translate("Tap the photo to change it")} · ${translate("JPG or PNG, up to 500KB")}</p>
            <h2 class="mt-3 text-xl font-bold text-foreground">${escapeHtml(admin.name || "—")}</h2>
            <span class="mt-2 inline-flex items-center gap-1 rounded-full bg-primary/10 px-3 py-1 text-xs font-semibold text-primary">
              <span class="material-symbols-outlined text-base">verified_user</span>
              ${escapeHtml(mobileAdminRoleLabel(admin.system_role))}
            </span>
          </section>

          <section class="rounded-xl border border-line bg-card p-4 shadow-sm">
            <div class="flex items-center gap-2">
              <span class="material-symbols-outlined text-xl text-primary">badge</span>
              <h3 class="text-base font-semibold text-foreground">${translate("Staff account")}</h3>
            </div>

            <div class="mt-3 flex flex-col gap-2">
              ${this.fieldHTML({ icon: "mail", label: "Email", value: admin.email })}
              ${this.fieldHTML({ icon: "call", label: "Phone Number", value: admin.phone_number })}
              ${this.fieldHTML({ icon: "alternate_email", label: "Username", value: admin.username })}
            </div>
          </section>

          <div class="flex flex-col gap-2">
            <button type="button" disabled
              class="flex h-11 w-full cursor-not-allowed items-center justify-center gap-2 rounded-lg bg-muted text-sm font-semibold text-muted-foreground">
              ${translate("Profile editing is available on desktop.")}
            </button>

            ${form({
              action: Helpers.mobile_sign_out_path(),
              method: "DELETE",
              attributes: `data-turbo="false"`,
              html: `<button type="submit" class="flex h-11 w-full cursor-pointer items-center justify-center gap-2 rounded-lg bg-danger/10 text-sm font-semibold text-danger transition-colors hover:bg-danger/10">
                ${translate("Sign Out")}
              </button>`
            })}
          </div>
        </div>
      `)}
    `
  }

  fieldHTML({ icon, label, value }) {
    return `
      <div class="flex items-center gap-2 rounded-lg border border-line bg-background p-3">
        <span class="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-card text-muted-foreground">
          <span class="material-symbols-outlined text-lg">${icon}</span>
        </span>
        <div class="min-w-0">
          <p class="text-xs text-muted-foreground">${translate(label)}</p>
          <p class="truncate text-sm font-medium text-foreground">${escapeHtml(value || "—")}</p>
        </div>
      </div>
    `
  }
}
