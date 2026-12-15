// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// -----------------------------------------------------------------------------------------------------
// Core helpers only: modules whose exports are read synchronously via the
// window globals below or the window.Helpers namespace on every page.
// Domain helpers (property_mapping, table_config, import, company_ticket)
// are NOT imported here; controllers import them directly so pages that
// don't need them don't download them.
import * as AuthHelpers from "controllers/helpers/auth_helpers"
import * as ControllerHelpers from "controllers/helpers/controller_helpers"
import * as DataHelpers from "controllers/helpers/data_helpers"
import * as DictionaryHelpers from "controllers/helpers/dictionary"
import * as EnumsHelpers from "controllers/helpers/enums"
import * as LanguageHelpers from "controllers/helpers/language_helpers"
import * as MoneyHelpers from "controllers/helpers/money_helpers"
import * as PageHelpHelpers from "controllers/helpers/page_help_helpers"
import * as SystemHelpers from "controllers/helpers/system_helpers"
import * as TimeHelpers from "controllers/helpers/time_helpers"
import * as UiHelpers from "controllers/helpers/ui_helpers"
import * as UrlHelpers from "controllers/helpers/url_helpers"
import * as WorkflowColorHelpers from "controllers/helpers/workflow_colors"

const Helpers = {
  ...AuthHelpers,
  ...ControllerHelpers,
  ...DataHelpers,
  ...DictionaryHelpers,
  ...EnumsHelpers,
  ...LanguageHelpers,
  ...MoneyHelpers,
  ...PageHelpHelpers,
  ...SystemHelpers,
  ...TimeHelpers,
  ...UiHelpers,
  ...UrlHelpers,
  ...WorkflowColorHelpers
}

// 1. The Namespace
window.Helpers = Helpers;

// 2. Core Utilities
window.Cookie = Helpers.Cookie
window.setCookie = Helpers.setCookie
window.removeCookie = Helpers.removeCookie
window.removeLocalStorage = Helpers.removeLocalStorage
window.fetchJson = Helpers.fetchJson
window.pathname = Helpers.pathname
window.addAttribute = Helpers.addAttribute
window.addAction = Helpers.addAction
window.translate = Helpers.translate
window.poll = Helpers.poll
window.openByPathname = Helpers.openByPathname
window.identifier = Helpers.identifier
window.avatar = Helpers.avatar
window.SYSTEM_NAME = Helpers.SYSTEM_NAME
window.SYSTEM_NAME_UPCASE = Helpers.SYSTEM_NAME_UPCASE
// 3. Rails-style Collection Helpers
window.keys = Helpers.keys
window.values = Helpers.values
window.entries = Helpers.entries
window.each = Helpers.each
window.eachWithIndex = Helpers.eachWithIndex
window.map = Helpers.map
window.slice = Helpers.slice
window.transformValues = Helpers.transformValues
window.isPresent = Helpers.isPresent
window.isEmpty = Helpers.isEmpty
window.sort = Helpers.sort
window.getQueryParam = Helpers.getQueryParam
window.pagination = Helpers.pagination
window.randomId = Helpers.randomId
window.cloneNewKey = Helpers.cloneNewKey
window.openModal = Helpers.openModal
window.closeModal = Helpers.closeModal
window.openPopover = Helpers.openPopover
window.form = Helpers.form
window.toast = Helpers.toast
window.selectOptionsHTML = Helpers.selectOptionsHTML
window.newCategoryLink = Helpers.newCategoryLink
window.newRecordLink = Helpers.newRecordLink
window.table = Helpers.table
window.dynamicSearchHTML = Helpers.dynamicSearchHTML
window.dynamicFiltersHTML = Helpers.dynamicFiltersHTML
window.findById = Helpers.findById
window.ENUMS = Helpers.ENUMS
window.tooltip = Helpers.tooltip
window.popover = Helpers.popover
window.pageHelp = Helpers.pageHelp
window.picture = Helpers.picture
window.dictionary = Helpers.dictionary
window.translate = Helpers.translate
window.escapeHtml = Helpers.escapeHtml
window.addOpenTrigger = Helpers.addOpenTrigger
window.addOpenListener = Helpers.addOpenListener
window.reloadThenToast = Helpers.reloadThenToast
window.reloadThenToasts = Helpers.reloadThenToasts
window.navigateThenToast = Helpers.navigateThenToast
window.renderQrCode = Helpers.renderQrCode
window.clearClientCache = Helpers.clearClientCache
window.clearClientCacheAndReload = Helpers.clearClientCacheAndReload
window.getImportMapPath = Helpers.getImportMapPath

// 4. Data Getters (Safe from Race Conditions)
// This allows you to use 'currentCompany()' as a variable that always fetches fresh data
window.currentCompanies = Helpers.currentCompanies
window.currentCompany = Helpers.currentCompany
window.currentBranches = Helpers.currentBranches
window.currentUser = Helpers.currentUser
window.currentEmployee = Helpers.currentEmployee
window.currentEmployeeId = Helpers.currentEmployeeId
window.currentEmployees = Helpers.currentEmployees
window.isSignedIn = Helpers.isSignedIn
window.currentDepartments = Helpers.currentDepartments
window.currentRoles = Helpers.currentRoles
window.currentCategories = Helpers.currentCategories
window.currentWorkflows = Helpers.currentWorkflows
window.WORKFLOW_STEP_COLOR_OPTIONS = Helpers.WORKFLOW_STEP_COLOR_OPTIONS
window.findWorkflowColorOption = Helpers.findWorkflowColorOption
window.currentPropertyMappings = Helpers.currentPropertyMappings
window.currentTableConfigs = Helpers.currentTableConfigs
window.currentSettings = Helpers.currentSettings
window.exportPages = Helpers.exportPages
window.exportEnabled = Helpers.exportEnabled
window.downloadCSV = Helpers.downloadCSV
window.csvEscape = Helpers.csvEscape
