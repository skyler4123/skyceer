// Browser reminders: long-period client-side reminders. They borrow the idea
// of a recurring job (a method that runs every so often, or at a time of day)
// but are an independent system — not a frontend copy of the backend scheduler.
// Mount: <body> of application.html.erb (web) and mobile.html.erb (mobile).
// Add a reminder: one entry in `static triggers` + one method in the methods area.
// Clock: `local` means the company clock (docs/TIME_DISPLAY.md) — never the browser timezone.
// Repeat: localStorage["reminder:<key>"] holds the last fired slot; older slots are not replayed.
// Test hook: runDue(now, key) -> number of reminders fired.

import { Controller } from "@hotwired/stimulus"
import dayjs from "dayjs"
import utc from "dayjs/plugin/utc"
import { companyOffsetHours } from "controllers/helpers/time_helpers"
import { fetchJson, toast, translate } from "controllers/helpers/ui_helpers"

dayjs.extend(utc)

const STORAGE_PREFIX = "reminder:"
const TICK_MS = 60_000
const CACHE_RETRY_MS = 3_000
const DAY_MS = 86_400_000
const UNIT_MS = { minutes: 60_000, hours: 3_600_000, days: DAY_MS }

export default class ReminderController extends Controller {
  static values = {
    surface: { type: String, default: "web" },
    demo: { type: Boolean, default: false }
  }

  // ---------------------------------------------------------------------------
  // TRIGGERS — register reminders here.
  // `every` runs on a period (minutes, hours, days).
  // `at` runs once a day at "HH:MM".
  // Surface: web | mobile | both. Clock: local (company clock) | utc.
  // ---------------------------------------------------------------------------
  static triggers = [
    { key: "workday_greeting", at: "09:00", method: "workdayGreeting", surface: "both", clock: "local" },
    // System referral nudge: every 6 company-clock hours = max 4/day across
    // the full day. The method itself gates on owner + no granted referral.
    { key: "system_referral_invite", every: { hours: 6 }, method: "systemReferralInvite", surface: "web", clock: "local" },
    // { key: "access_reminder", every: { hours: 4 }, method: "accessReminder", surface: "both", clock: "local" },
    // { key: "morning_reminder", at: "09:00", method: "morningReminder", surface: "web", clock: "utc" },
  ]

  // Development/test demos. Never registered in production (layout gate).
  static demoTriggers = [
    { key: "demo_daily", at: "00:00", method: "demoNotify", surface: "both", clock: "local" },
    { key: "demo_nine_am", at: "09:00", method: "demoNineNotify", surface: "both", clock: "local" },
    { key: "demo_interval", every: { hours: 4 }, method: "demoNotify", surface: "web", clock: "utc" }
  ]

  connect() {
    this.parsed = new Map()
    this.check()

    // The client cache may land after this controller connects on a first visit.
    this.retryTimer = setTimeout(() => this.check(), CACHE_RETRY_MS)
    this.tickTimer = setInterval(() => this.check(), TICK_MS)

    this.onVisibilityChange = () => {
      if (!document.hidden) this.check()
    }
    document.addEventListener("visibilitychange", this.onVisibilityChange)
  }

  disconnect() {
    clearTimeout(this.retryTimer)
    clearInterval(this.tickTimer)
    document.removeEventListener("visibilitychange", this.onVisibilityChange)
  }

  check() {
    this.runDue(Date.now())
  }

  allTriggers() {
    const reminders = this.constructor.triggers
    return this.demoValue ? [ ...reminders, ...this.constructor.demoTriggers ] : reminders
  }

  /**
   * Fires every due reminder for this surface and returns how many fired.
   * `now` and `onlyKey` exist so a spec can evaluate the registry at an
   * arbitrary timestamp without waiting.
   * @param {number} [now] epoch milliseconds
   * @param {string|null} [onlyKey] evaluate a single reminder key
   * @returns {number}
   */
  runDue(now = Date.now(), onlyKey = null) {
    let fired = 0

    for (const trigger of this.allTriggers()) {
      if (!trigger || typeof trigger !== "object") continue
      if (onlyKey && trigger.key !== onlyKey) continue
      if (trigger.surface !== "both" && trigger.surface !== this.surfaceValue) continue

      try {
        const slot = this.dueSlot(trigger, now)
        if (!slot) continue
        if (localStorage.getItem(STORAGE_PREFIX + trigger.key) === slot) continue

        const method = this[trigger.method]
        if (typeof method !== "function") {
          console.warn(`Reminder: "${trigger.key}" points to missing method "${trigger.method}"`)
          continue
        }

        localStorage.setItem(STORAGE_PREFIX + trigger.key, slot)
        method.call(this)
        fired += 1
      } catch (error) {
        console.error(`Reminder: "${trigger.key}" failed`, error)
      }
    }

    return fired
  }

  /**
   * Normalized schedule for a trigger, cached. Invalid entries warn once and
   * are skipped, so one bad registration cannot break the page.
   * @param {object} trigger
   * @returns {{kind: "interval", ms: number}|{kind: "daily", minuteOfDay: number}|null}
   */
  scheduleFor(trigger) {
    if (!this.parsed.has(trigger.key)) {
      const schedule = this.normalizeTrigger(trigger)
      if (!schedule) {
        console.warn(`Reminder: invalid registration "${trigger.key}"`)
      }
      this.parsed.set(trigger.key, schedule)
    }
    return this.parsed.get(trigger.key)
  }

  /**
   * Trigger object -> normalized schedule, or null when it is malformed.
   * Exactly one of `every` / `at` is required.
   * @param {object} trigger
   * @returns {{kind: "interval", ms: number}|{kind: "daily", minuteOfDay: number}|null}
   */
  normalizeTrigger(trigger) {
    if (!trigger || typeof trigger.key !== "string" || trigger.key === "") return null
    if (trigger.surface !== "web" && trigger.surface !== "mobile" && trigger.surface !== "both") return null
    if (trigger.clock !== "utc" && trigger.clock !== "local") return null

    const hasEvery = trigger.every !== undefined
    const hasAt = trigger.at !== undefined
    if (hasEvery === hasAt) return null

    if (hasEvery) {
      if (typeof trigger.every !== "object" || trigger.every === null) return null

      const units = Object.keys(trigger.every)
      if (units.length !== 1) return null

      const unit = units[0]
      if (!UNIT_MS[unit]) return null

      const count = Number(trigger.every[unit])
      if (!Number.isFinite(count) || count <= 0) return null

      return { kind: "interval", ms: count * UNIT_MS[unit] }
    }

    const match = String(trigger.at).trim().match(/^([01]?\d|2[0-3]):([0-5]\d)$/)
    if (!match) return null

    return { kind: "daily", minuteOfDay: Number(match[1]) * 60 + Number(match[2]) }
  }

  /**
   * The current slot for a trigger, or null when it is not due yet.
   * Slot ids: day:<date>, interval:<date>:<index>.
   * @param {object} trigger
   * @param {number} now epoch milliseconds
   * @returns {string|null}
   */
  dueSlot(trigger, now) {
    const schedule = this.scheduleFor(trigger)
    if (!schedule) return null

    const offsetHours = trigger.clock === "utc" ? 0 : companyOffsetHours()
    if (offsetHours === null) return null

    // utcOffset() reads |value| <= 16 as hours, so always pass minutes.
    const offsetMinutes = Math.round(offsetHours * 60)
    const offsetMs = offsetMinutes * 60_000
    const local = dayjs(now).utc().utcOffset(offsetMinutes)

    if (schedule.kind === "daily") {
      const minutes = local.hour() * 60 + local.minute()
      if (minutes < schedule.minuteOfDay) return null
      return `day:${local.format("YYYY-MM-DD")}`
    }

    const midnight = Math.floor((now + offsetMs) / DAY_MS) * DAY_MS - offsetMs
    if (now < midnight) return null
    return `interval:${local.format("YYYY-MM-DD")}:${Math.floor((now - midnight) / schedule.ms)}`
  }

  // ---------------------------------------------------------------------------
  // METHODS — the functions triggers run. Add one method per reminder.
  // ---------------------------------------------------------------------------
  async systemReferralInvite() {
    // Already on the referral page: the link would only reload it.
    if (window.location.pathname === Helpers.system_referral_path()) return

    try {
      const state = await fetchJson(`${Helpers.system_referral_path()}.json`)
      if ((state?.stats?.granted_count || 0) > 0) return
      toast({
        type: "info",
        // Longer than the 3s default so there is time to click the link;
        // stopOnFocus pauses the timer while hovered.
        duration: 10000,
        message: translate("Share your referral code today — you both earn promo credits when a friend starts their company."),
        linkHref: Helpers.system_referral_path(),
        linkLabel: translate("Open Referral page")
      })
    } catch (error) {
      // Non-owners get a 403 from the referral endpoint; stay silent.
    }
  }

  workdayGreeting() {
    toast({
      type: "info",
      message: translate("Good morning. Welcome to a new workday. Have a nice day.")
    })
  }

  demoNotify() {
    toast({
      type: "info",
      message: translate("Demo reminder: this message appears on the browser schedule.")
    })
  }

  demoNineNotify() {
    toast({
      type: "info",
      message: translate("Demo reminder: the 9am company-clock reminder fired.")
    })
  }
}
