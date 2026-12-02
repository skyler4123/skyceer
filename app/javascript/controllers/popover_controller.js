import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    html: String,
    position: { type: String, default: "bottom" },
    classes: String,
    offset: { type: Number, default: 15 }
  }

  connect() {
    this.popover = null
    this.boundToggle = this.toggle.bind(this)
    this.element.addEventListener("click", this.boundToggle)

    this.clickOutsideHandler = (e) => {
      if (!this.popover) return
      if (!this.element.contains(e.target) && !this.popover.contains(e.target)) {
        this.hide()
      }
    }

    this.escapeHandler = (e) => {
      if (e.key === "Escape") this.hide()
    }

    this.resizeHandler = () => this.updatePosition()
  }

  // Optional inner element that receives aria-expanded and focus return.
  // Falls back to the controller element (language menu, avatar menu).
  get triggerElement() {
    return this.element.querySelector("[data-popover-trigger]") || this.element
  }

  // Content comes from a <template data-popover-target="content"> sibling when
  // present (page help panels, long markup), else from data-popover-html-value.
  contentHTML() {
    const template = this.element.querySelector("template[data-popover-target='content']")
    return template ? template.innerHTML : this.htmlValue
  }

  toggle(e) {
    e.preventDefault()
    this.popover ? this.hide() : this.show()
  }

  show() {
    if (this.popover) return

    this.popover = document.createElement("div")
    const defaultClasses = "fixed z-[9999] rounded-xl transition-all duration-200 opacity-0 translate-y-1 pointer-events-auto"

    this.popover.className = `${defaultClasses} ${this.classesValue || 'bg-card border shadow-lg'}`
    this.popover.setAttribute("data-popover-panel", "")
    this.popover.innerHTML = this.contentHTML()
    this.popover.tabIndex = -1
    this.popover.style.maxWidth = `calc(100vw - 32px)`
    this.popover.style.outline = "none"

    document.body.appendChild(this.popover)

    // Give nested controllers (like avatar-popover) 1 tick to render their HTML
    setTimeout(() => {
      this.updatePosition()

      requestAnimationFrame(() => {
        this.popover?.classList.remove("opacity-0", "translate-y-1")
        this.popover?.classList.add("opacity-100", "translate-y-0")
      })

      // Move focus into the panel so Tab reaches its links/buttons.
      this.popover?.focus({ preventScroll: true })
    }, 0)

    this.setExpanded(true)
    document.addEventListener("click", this.clickOutsideHandler)
    document.addEventListener("keydown", this.escapeHandler)
    window.addEventListener("resize", this.resizeHandler)
  }

  hide() {
    if (!this.popover) return

    const panel = this.popover
    const shouldRestoreFocus = panel.contains(document.activeElement)

    document.removeEventListener("click", this.clickOutsideHandler)
    document.removeEventListener("keydown", this.escapeHandler)
    window.removeEventListener("resize", this.resizeHandler)

    panel.classList.add("opacity-0")

    setTimeout(() => {
      panel.remove()
      if (this.popover === panel) this.popover = null
    }, 200)

    this.setExpanded(false)
    if (shouldRestoreFocus) this.triggerElement.focus({ preventScroll: true })
  }

  setExpanded(value) {
    const trigger = this.triggerElement
    if (trigger.hasAttribute("aria-expanded")) {
      trigger.setAttribute("aria-expanded", String(value))
    }
  }

  updatePosition() {
    if (!this.popover) return

    const target = this.element.getBoundingClientRect()
    // By using offsetWidth here, we get the width AFTER the child controller has injected HTML
    const popWidth = this.popover.offsetWidth
    const popHeight = this.popover.offsetHeight
    const offset = this.offsetValue
    const screenPadding = 16

    const top = target.bottom + offset
    // Attempt to center relative to the trigger
    const left = target.left + (target.width / 2) - (popWidth / 2)

    // Keep the panel inside the viewport on both axes.
    const maxLeft = window.innerWidth - popWidth - screenPadding
    const maxTop = window.innerHeight - popHeight - screenPadding

    const finalLeft = Math.max(screenPadding, Math.min(left, maxLeft))
    const finalTop = Math.max(screenPadding, Math.min(top, maxTop))

    this.popover.style.left = `${finalLeft}px`
    this.popover.style.top = `${finalTop}px`
  }

  disconnect() {
    this.hide()
    this.element.removeEventListener("click", this.boundToggle)
    document.removeEventListener("click", this.clickOutsideHandler)
    document.removeEventListener("keydown", this.escapeHandler)
    window.removeEventListener("resize", this.resizeHandler)
  }
}
