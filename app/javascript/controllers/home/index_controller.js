import { Controller } from "@hotwired/stimulus"

const TICK_MS = 2000

export default class Home_IndexController extends Controller {
  /** @type {number | null} */ tickerId = null
  /** @type {number} */ sales = 14820

  connect() {
    this.locale = document.documentElement.lang || "en"
    this.demo = this.element.querySelector("[data-home-demo]")
    this.moneyFormatter = new Intl.NumberFormat(this.locale, {
      style: "currency",
      currency: "USD",
      currencyDisplay: "narrowSymbol",
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    })

    this.renderSignedInHeader()
    this.paintSales()
    this.startTicker()
  }

  disconnect() {
    this.stopTicker()
  }

  // Static HTML ships the signed-out header for SEO/cacheability. When the
  // browser holds a session (is_signed_in cookie), swap to the signed-in
  // header without a server round-trip. Cookie-only and synchronous, so the
  // swap is deterministic; the avatar paints a placeholder until the client
  // cache arrives, matching every other page.
  renderSignedInHeader() {
    if (!Helpers.isSignedIn()) return
    const guest = this.element.querySelector("#header-guest")
    const signedin = this.element.querySelector("#header-signedin")
    if (guest) guest.classList.add("hidden")
    if (signedin) {
      signedin.classList.remove("hidden")
      signedin.classList.add("flex")
    }
    this.syncRoleLinks()
  }

  // Role needs the client cache, which arrives after connect — poll for it.
  // Admins see only Admin Dashboard. New Company is a master-account (owner)
  // flow (User#can_create_company?): revealed for company owners and accounts
  // that belong to no company yet (fresh signups creating their first
  // business); members of existing companies only ever see Go to Dashboard.
  // It stays visible while MAX_COMPANY_OWNERS closes first-company creation,
  // and for owners at the MAX_COMPANIES_PER_OWNER cap — the click lands on
  // the homepage with an explanatory flash either way.
  // The link ships hidden in the ERB, like the admin link.
  syncRoleLinks() {
    poll(() => {
      const user = currentUser()
      if (!user) return false
      const role = user.system_role
      if (role === "super_admin" || role === "admin") {
        const adminLink = this.element.querySelector("#header-admin-link")
        if (adminLink) {
          adminLink.classList.remove("hidden")
          adminLink.classList.add("inline-flex")
        }
        for (const id of ["#header-dashboard-link", "#header-new-company-link", "#header-referral-link"]) {
          const el = this.element.querySelector(id)
          if (el) {
            el.classList.add("hidden")
            el.classList.remove("inline-flex")
          }
        }
      } else if (role === "company_owner" || currentCompanies().length === 0) {
        const newCompanyLink = this.element.querySelector("#header-new-company-link")
        if (newCompanyLink) {
          newCompanyLink.classList.remove("hidden")
          newCompanyLink.classList.add("inline-flex")
        }
        // System referral is an owner-only program: reveal only for actual
        // company owners, never for fresh no-company accounts.
        if (role === "company_owner") {
          const referralLink = this.element.querySelector("#header-referral-link")
          if (referralLink) {
            referralLink.classList.remove("hidden")
            referralLink.classList.add("inline-flex")
          }
        }
      }
      return true
    })
  }

  // The demo deck server-renders one panel per business; switching only
  // toggles visibility and reseeds the shared sales figure. No copy lives in
  // JS, so both locales and the no-JS fallback stay correct.
  switchTenant(event) {
    event.preventDefault()
    const button = event.currentTarget
    const key = event.params.panel

    this.element.querySelectorAll('[data-tenant-tab="true"]').forEach((tab) => {
      tab.setAttribute("aria-pressed", tab === button ? "true" : "false")
    })

    this.demo?.querySelectorAll("[data-tenant-panel]").forEach((panel) => {
      panel.hidden = panel.dataset.tenantPanel !== key
    })

    const base = Number(event.params.baseSales)
    if (Number.isFinite(base)) this.sales = base
    this.paintSales()
  }

  startTicker() {
    this.stopTicker()
    if (window.matchMedia?.("(prefers-reduced-motion: reduce)").matches) return
    this.tickerId = window.setInterval(() => this.tick(), TICK_MS)
  }

  stopTicker() {
    if (this.tickerId !== null) {
      window.clearInterval(this.tickerId)
      this.tickerId = null
    }
  }

  tick() {
    if (document.hidden) return
    this.sales = Math.round((this.sales + 45 + Math.random() * 120) * 100) / 100
    this.paintSales()
  }

  paintSales() {
    if (!this.demo) return
    this.demo.querySelectorAll('[data-live="sales"]').forEach((el) => {
      el.textContent = this.moneyFormatter.format(this.sales)
    })
  }
}
