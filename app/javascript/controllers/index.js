// Import and register controllers lazily from the importmap via controllers/**/*_controller.
// Only controllers present in the DOM (data-controller) are downloaded and
// registered; the MutationObserver inside lazyLoadControllersFrom catches
// controllers added later (Turbo visits, JS-rendered modals/tables).
import { application } from "controllers/application"
import { lazyLoadControllersFrom } from "@hotwired/stimulus-loading"
lazyLoadControllersFrom("controllers", application)
