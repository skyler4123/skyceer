# Model Callback Reference

> **⚠️ MANDATORY**: This document must be updated whenever a model or concern callback is added, removed, or modified. Keeping this in sync ensures the entire team (and AI agents) understand the system's behavior.

---

## Table of Contents

1. [Direct Model Callbacks](#1-direct-model-callbacks)
2. [Concern Callbacks (inherited by inclusion)](#2-concern-callbacks)
3. [Summary Table](#3-summary-table)

---

## 1. Direct Model Callbacks

Callbacks defined directly in the model file (not inherited from a concern).

---

### Address (`app/models/address.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :generate_fingerprint` | 24 | `generate_fingerprint` | Generates SHA256 hexdigest from normalized (downcased, stripped) address fields (`line_1`, `line_2`, `city`, `state_or_province`, `postal_code`, `country_code`). Used for deduplication via unique fingerprint index. |

---

### AiChatMessage (`app/models/ai_chat_message.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :trim_content` | 52 | `trim_content` | Strips leading/trailing whitespace from `content`; blank content then fails the presence validation. |
| `before_validation :snapshot_names` | 53 | `snapshot_names` | Fills `company_name` / `employee_name` once when blank, so the internal question log keeps readable attribution after staff/company deletion. Never overwrites an existing snapshot. |
| `before_validation :normalize_labels` | 54 | `normalize_labels` | Trims, downcases, drops blanks, dedupes, caps each label at 40 characters, and keeps at most 12 labels. |
| `before_validation :compute_content_fingerprint` | 55 | `compute_content_fingerprint` | Writes the SHA256 of the normalized (case/punctuation-insensitive) question so duplicate analysis can group the same question later. |

---

### Branch (`app/models/branch.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_initialize :set_defaults_from_company, if: :new_record?` | 97 | `set_defaults_from_company` | Copies `timezone` and `currency_code` from parent `Company` to new Branch records (only on new record creation, not on find). |
| `after_create :initialize_payment_methods` | 107 | `initialize_payment_methods` | Auto-creates a `BranchPaymentMethodAppointment` for each **active** `company.company_payment_method_appointments` row (`lifecycle_status: :active`). Copies the company appointment's name (suffixed `" for #{branch.name}"`), code (suffixed `-BR-<hex>`), `business_type`, `workflow_status`, and merchant fields; sets `lifecycle_status: :active`. Ensures every new branch inherits the company's payment methods. |

> Operation appointments are created by `OperationAppointmentConcern`; operations-page cache invalidation is handled by `OperationPageCacheConcern` (both below).

---

### Category (`app/models/category.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_create :create_default_property_mapping` | 9 | `create_default_property_mapping` | Auto-creates a `PropertyMapping` record named `"#{name} mappings"` linked to the category. Guarantees every category has a dedicated PropertyMapping. |

---

### Company (`app/models/company.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :assign_currency_from_country` | — | `assign_currency_from_country` | Maps `country` to `currency` via `COUNTRY_CURRENCY_MAP` (`us → usd`, `vn → vnd`) whenever the country has a mapping. Keeps currency in step with the user-chosen country on the New Company page (`company[country]`); `currency` is never permittable. |
| `after_create :initialize_company` | — | `initialize_company` | Creates the owner infrastructure (owner `Role` with `business_type: :owner`, "Owner All Access" `Policy` with `resource: "all"` / `action: "all"`, owner `Employee` linked to the creating user, `PolicyAppointment` + `RoleAppointment` with `business_type: :owner`, and sets `user.system_role` to `company_owner`). Runs `Seed::InitService.call` (business-type init through `RetailInitService`/`HospitalInitService`/`HotelInitService`/`GenericInitService` (restaurant/education/fitness roles-only fallback), `Seed::TaxService.ensure_neutral_code!`, `Seed::OperationService.seed_defaults!`, payment-method appointments), creates one default `Dashboard` with every block active (`Dashboard::BLOCKS`), one default `Analytic` with every block active (`Analytic::BLOCKS`), creates the company's `CompanyWallet` with `main_credit_balance: 0`, `promo_credit_balance: SIGNUP_PROMO_CREDITS` (1,000,000 for every company, including `system_owned`), and `subscription_credit_balance: 0`, then calls `sync_credit_status!` so a positive signup promo starts `active` and a zero balance starts `suspend`. The wallet is the chain's bottom node: `CompanyTransaction → CompanyInvoice → CompanyOrder → CompanySubscription → CompanyWallet`. (Sidebar config seeding was removed 2026-09-22 — sidebar control is FE-only, see `docs/SIDEBAR.md`.) Finally enqueues `Companies::WelcomeNotificationJob` with `WELCOME_NOTIFICATION_DELAY` (1 min, ID only — no-ops if the company/owner is gone; throttled idempotent). When the company is marked `system_owned` (created by `System#ensure_company!`), business-type seeding/operation seeding/payment-method setup/default dashboard creation/default analytics creation and the owner user's `system_role` demotion are skipped, while the wallet still receives the signup promo; `sync_credit_status!` keeps system companies exempt from suspension. The tax code, operation catalog, and payment-method appointments live in `Seed::InitService`; the neutral `NO_TAX` code is created for every new non-system company and is not set as the default. |
| `before_destroy :destroy_storage_cascade` | — | `destroy_storage_cascade` | Runs after all earlier `dependent: :destroy` associations (they are registered as before_destroy callbacks at declaration time). Destroys the company's `StoredFile` rows individually (each purges its blob through `dependent: :purge_later`), then destroys `folders` deepest-first so every parent is empty before `Folder#prevent_destroy_if_not_empty`. `Company#destroy` wraps teardown in `Company.with_destroy_cascade(id)` (thread-local via `Company.destroying_cascade?`) so owner `Employee` and owner role/policy appointment immutability guards permit deletion only inside their own company's destroy; `property_mappings` is declared last among dependent associations so resource rows are gone before `restrict_with_error` checks. |
| `after_commit :refresh_cache, on: [:create, :update]` | — | `refresh_cache` | Writes the company attributes hash to `Rails.sync_cache` under `CacheKeyService.company(id)` (TTL `CACHE_DEFAULT_EXPIRY` = 1 hour) and deletes `CacheKeyService.user_companies_max_updated_at(user_id)`. |
| `after_commit :remove_cache, on: :destroy` | — | `remove_cache` | Deletes `CacheKeyService.company(id)`, `CacheKeyService.user_companies_max_updated_at(user_id)`, and `CacheKeyService.company_suspended(id)` from `Rails.sync_cache` (pub/sub evicts other instances). |
| `after_update :write_suspended_cache, if: :saved_change_to_workflow_status?` | — | `write_suspended_cache` | Writes the `Company#suspended?` boolean to `Rails.ram_cache` immediately so the same process (and transactional tests) sees the new gate. |
| `after_commit :broadcast_suspended_cache, on: :update, if: :saved_change_to_workflow_status?` | — | `broadcast_suspended_cache` | Deletes `CacheKeyService.company_suspended(id)` through `Rails.sync_cache`; the pub/sub listener evicts the ram_cache key on every web instance. |
| `after_rollback :delete_suspended_cache` | — | `delete_suspended_cache` | Removes the locally written suspension boolean when the status update rolls back. |

---

### Warehouse (`app/models/warehouse.rb`)

_No direct callbacks._ Operation appointments are created by `OperationAppointmentConcern`; operations-page cache invalidation is handled by `OperationPageCacheConcern` (both below).

---

### Operation (`app/models/operation.rb`)

| Callback | Method | Description |
|----------|--------|-------------|
| `after_update :copy_metadata_to_appointments, if: :saved_change_to_metadata?` | `copy_metadata_to_appointments` | Copies the Operation's `metadata` onto every `BranchOperationAppointment` and `OperationWarehouseAppointment` with `update_all` (including `updated_at`). This is the company-level reset: local appointment-only keys are discarded. |
| `after_save :clear_operation_page_caches` + `after_destroy :clear_operation_page_caches` | `clear_operation_page_caches` | Inherited from `OperationPageCacheConcern`; deletes the company's Operations and Operation Configs index cache keys. |

---

### BranchOperationAppointment / OperationWarehouseAppointment

`company_id` derives from `branch`/`operation` via `SetDefaultCompanyConcern`. Status and metadata changes are plain updates with one roles validation (`roles` must be company roles and, when the Operation has roles, a subset of them).

| Callback | Method | Description |
|----------|--------|-------------|
| `after_save :clear_operation_page_caches` + `after_destroy :clear_operation_page_caches` | `clear_operation_page_caches` | Inherited from `OperationPageCacheConcern`; deletes the company's Operations and Operation Configs index cache keys. |

---

### CompanyInvoice (`app/models/company_invoice.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :generate_invoice_number, on: :create` | — | `generate_invoice_number` | Auto-generates `INV-YYYYMM-HEX` when `invoice_number` is blank. |
| `after_update :complete_order_if_paid!, if: :saved_change_to_payment_status? && paid?` | — | `complete_order_if_paid!` | When the invoice's `payment_status` transitions to `paid`, completes the linked `CompanyOrder` (idempotent — `complete!` no-ops when already completed). Part of the credit chain. |

---

### CompanyTransaction (`app/models/company_transaction.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_create :sync_invoice_payment_status, if: :completed?` | — | `sync_invoice_payment_status` | Derives the invoice's `payment_status` from `SUM(money_amount_cents)` of its `completed` `payment` transactions: `>= invoice.money_amount_cents → paid`, else `unpaid`. Never set directly — this is the credit chain's entry point. |
| `after_update :sync_invoice_payment_status, if: :completed?` | — | `sync_invoice_payment_status` | Same derivation when a pending transaction is completed by a gateway webhook (top-up flow). |
| `after_destroy :sync_invoice_payment_status` | — | `sync_invoice_payment_status` | Re-derives (reverts to `unpaid`) when a payment is destroyed. |

---

### Order (`app/models/order.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :assign_code, on: :create` | 96 | `assign_code` | Assigns `ORD-XXXXXXXX` when the order has no code. The unique order code is what the Store Manager queue renders and searches; a UUIDv7 prefix is not used because UUIDv7 ids created together share their first characters. |

---

### Transaction (`app/models/transaction.rb`) — B2C POS sales

Mirrors the `CompanyTransaction` gating: the invoice's `payment_status` is derived from `SUM(price_cents)` of `completed` transactions only, so pending Mock QR payments never pay the invoice early. The model also carries a `status` enum (`pending/completed/failed`, DB default 0) and `store_accessor :metadata, :gateway_payload` for raw gateway responses.

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_create :sync_invoice_payment_status, if: -> { completed? && !price_cents.zero? }` | — | `sync_invoice_payment_status` | Derives `Invoice.payment_status` from `SUM(transactions.price_cents)` — fires only when the transaction is created already `completed` (instant cash path). Pending QR creations are silent. |
| `after_update :sync_invoice_payment_status, if: :completed?` | — | `sync_invoice_payment_status` | Same derivation when a webhook completes a pending transaction (`OrderProcessingV1::CompletePaymentService`). |
| `after_destroy :sync_invoice_payment_status` | — | `sync_invoice_payment_status` | Re-derives (reverts to `unpaid`) when any transaction row is destroyed. |

---

### Invoice (`app/models/invoice.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_update :sync_discount_state, if: :saved_change_to_payment_status?` | — | `sync_discount_state` | Discount lifecycle hook (commerce-chain mirror of `CompanyInvoice#complete_order_if_paid!`): when the invoice **becomes paid**, consumes the pending `Discount` reserved on the order (`consume!` → binds `invoice_id`/`used_at`, increments `discount_group.current_spent_cents`); when the invoice **leaves paid** (transaction destroyed → re-derived `unpaid`/`voided`), reverts used codes (`revert!` → refunds the group budget, may reactivate an exhausted group). See `docs/DISCOUNTS.md` §4. |

---

### Branch (`app/models/branch.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | 18 | ActiveRecord `touch` | Touches the parent `Company` (bumps `updated_at`) on create, update, and destroy of a Branch. Invalidates the client cache for all users who have this company in their accessible companies. |

---

### Department (`app/models/department.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | 29 | ActiveRecord `touch` | Touches the parent `Company` on create, update, and destroy of a Department. Invalidates the client cache. |

---

### Category (`app/models/category.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | 4 | ActiveRecord `touch` | Touches the parent `Company` on create, update, and destroy of a Category. Invalidates the client cache. |

---

### Employee (`app/models/employee.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_discard :prevent_discard_if_owner` | 54 | `prevent_discard_if_owner` | Blocks soft-delete (Discard) if `business_type == "owner"`. Adds error and `throw(:abort)`. Owner employees cannot be discarded to prevent orphaned companies. |
| `before_destroy :prevent_destroy_if_owner` | 55 | `prevent_destroy_if_owner` | Blocks hard-delete if `business_type == "owner"`. Adds error and `throw(:abort)`. Owner employees cannot be destroyed — except as part of their parent `Company` destruction (`Company.destroying_cascade?(company_id)`). |
| `after_create :subscribe_to_all_employees_tag` | — | `subscribe_to_all_employees_tag` | Subscribes the new employee to the company's `All Employees` system `NotificationTag` (no-op when the tag is missing, e.g. legacy companies). Idempotent via `find_or_create_by!`; rescues `RecordNotUnique`. |
| `after_commit :refresh_cache, on: [:create, :update]` | — | `refresh_cache` | Writes the employee attributes hash to `Rails.sync_cache` under `CacheKeyService.employee_record(user_id:, company_id:)` (TTL `CACHE_DEFAULT_EXPIRY` = 1 hour). |
| `after_commit :remove_cache, on: :destroy` | — | `remove_cache` | Deletes `CacheKeyService.employee_record(user_id:, company_id:)` from `Rails.sync_cache` (pub/sub evicts other instances). |

> `Employee#managers` (see `docs/CACHE.md`) caches the employee's group-manager ids in `Rails.sync_cache` for 1 hour. The appointment and group callbacks below evict it.

---

### EmployeeGroup (`app/models/employee_group.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_save :clear_members_managers_cache, if: :saved_change_to_manager_id?` | — | `clear_members_managers_cache` | Deletes each member's `CacheKeyService.employee_manager_ids(id)` sync-cache key when the team's manager changes. |

---

### EmployeeEmployeeGroupAppointment (`app/models/employee_employee_group_appointment.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_save :clear_employee_managers_cache` | — | `clear_employee_managers_cache` | Deletes the member's `CacheKeyService.employee_manager_ids(id)` sync-cache key after the membership row is created or updated. |
| `after_destroy :clear_employee_managers_cache` | — | `clear_employee_managers_cache` | Same eviction after the membership row is removed. |

---

### Policy (`app/models/policy.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_update :touch_roles` | 48 | `touch_roles` | Iterates all associated `Role` records and calls `.touch` on each. Triggers `Role#after_touch :invalidate_employee_caches` which cascades timestamps to all employees. Used for cache invalidation when policy name/action/resource changes. |

---

### PropertyMapping (`app/models/property_mapping.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | 102 | ActiveRecord `touch` | Touches the parent `Company` on create, update, and destroy of a PropertyMapping. Invalidates the client cache. |
| `after_create :create_default_table_config` | 143 | `create_default_table_config` | Auto-creates a default `TableConfig` (with default `columns_metadata`) linked to the same `company` and `category`. Guarantees every PropertyMapping has at least one TableConfig. |
| `after_update :sync_table_configs` (if metadata changed) | 144 | `sync_table_configs` | Re-syncs TableConfig columns with the mapping (names, removals, sensitive columns forced hidden). |
| `after_update :enqueue_person_reindex_on_sensitive_change` (if metadata changed) | 145 | `enqueue_person_reindex_on_sensitive_change` | PDP: when the sensitive slot set changes on a person-resource mapping, enqueues `MeilisearchIndexJob` for every bound/category person record so sensitive values leave (or re-enter) the index. No-op when the sensitive set is unchanged. |
| `validate :must_have_table_config` | 141 | `must_have_table_config` | Safety net — validates that at least one `TableConfig` exists for persisted records. Skipped for new records (where `after_create` hasn't run yet). |

---

### Purchase (`app/models/purchase.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :bind_category_workflow, on: :create` | — | `bind_category_workflow` | On create, binds the **category's** default `purchase_process` `Workflow` (sets `workflow_step` to the first step + `workflow_status: pending`). Skipped when the transient `skip_workflow` flag is set or the category has no workflow (or its workflow has no steps) — in both no-bind cases the purchase stays `workflow_status: draft`. |
| `after_create :record_submission_log` | — | `record_submission_log` | When a workflow was bound, writes the audit `WorkflowStepLog` (`outcome: :submitted`, actor from the transient `created_by_employee` accessor, `metadata.from_step_id` = first step). No log when unbound (draft) or the workflow has no steps. |

> Both callbacks honor the transient `created_by_employee` / `skip_workflow` attr accessors — the log row is the permanent record; neither is persisted as a column.

---

### Refund (`app/models/refund.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :bind_category_workflow, on: :create` | — | `bind_category_workflow` | On create, binds the **category's** default `refund_process` `Workflow` (sets `workflow_step` to the first step + `workflow_status: pending`). Skipped when the transient `skip_workflow` flag is set or the category has no workflow (or its workflow has no steps) — in both no-bind cases the refund stays `workflow_status: draft`. |
| `after_create :record_submission_log` | — | `record_submission_log` | When a workflow was bound, writes the audit `WorkflowStepLog` (`outcome: :submitted`, actor from the transient `created_by_employee` accessor, `metadata.from_step_id` = first step). No log when unbound (draft) or the workflow has no steps. |

> Both callbacks honor the transient `created_by_employee` / `skip_workflow` attr accessors — the log row is the permanent record; neither is persisted as a column.

---

### AttendanceRequest (`app/models/attendance_request.rb`)

_No callbacks._ State moves only through `AttendanceRequests::ApproveService` /
`RejectService` (approve creates the `AttendanceDay` in the same transaction) —
never through model callbacks, mirroring the no-callback rule for direct day writes.

---

### Workflow (`app/models/workflow.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_destroy :release_subject_pointers, prepend: true` | — | `release_subject_pointers` | Clears `purchases.workflow_step_id` for purchases whose step belongs to this workflow **before** its steps are destroyed, so `workflow_steps`' `dependent: :destroy` cascade cannot violate the `purchases.workflow_step_id` FK. **`prepend: true` is mandatory** — the dependent-destroy hook is registered at association declaration time and would otherwise run first. |

---

### CompanyTicket (`app/models/company_ticket.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :mirror_workflow_status` | — | `mirror_workflow_status` | Mirrors the dedicated ticket `status` into generic `workflow_status` (`open→pending`, `in_progress→in_progress`, `waiting_customer→confirmed`, `resolved`/`closed→completed`, `cancelled→cancelled`). The ticket `status` is the source of truth; `workflow_status` exists only for the System Fields convention. |
| `before_update :stamp_sla_timestamps` | — | `stamp_sla_timestamps` | Sets `resolved_at` (once, `||=`) when `status` becomes `resolved`/`closed`; clears it when the ticket leaves those states (reopen). `first_responded_at` is never touched here — only `CompanyTicketComment` stamps it. |
| `after_create :log_created` | — | `log_created` | Writes the audit `CompanyTicketLog` (`action: :created`, actor = creator employee). |
| `after_create :invalidate_count_caches` | — | `invalidate_count_caches` | Deletes `CacheKeyService.admin_open_ticket_count` and `CacheKeyService.admin_dashboard` (DB stays the source of truth). Also called by `assign_to!` / `transition_to!`. The company index counts its viewer-scoped open tickets live, so no company count cache exists. |

---

### CompanyTicketComment (`app/models/company_ticket_comment.rb`)

| Callback / validation | Line | Method | Description |
|----------|------|--------|-------------|
| `validate :acceptable_image_attachment` | — | `acceptable_image_attachment` | Checks the `image` StoredFile (`has_stored_file :image`, slot `system/company_ticket_comments/image`): PNG/JPEG only, max 2MB, using the StoredFile effective fields. |
| `validate :acceptable_file_attachment` | — | `acceptable_file_attachment` | Checks the `file` StoredFile (`has_stored_file :file`, slot `system/company_ticket_comments/file`): Excel only, max 1MB. |
| `validate :only_one_attachment` | — | `only_one_attachment` | Enforces image XOR file. `create_for!` routes uploads by MIME (Marcel inference lives here) through `Storage::AttachService`, wrapped in a transaction + `with_upload_guard`. |
| `after_create :stamp_first_response_and_log` | — | `stamp_first_response_and_log` | When the author is a system employee (platform staff identity in the system company) and the ticket has no `first_responded_at`, stamps it; tenant employee comments never stamp. Always writes the audit `CompanyTicketLog` (`action: :commented`, actor = comment author employee). |

---

### TicketComment (`app/models/ticket_comment.rb`)

| Callback / validation | Method | Description |
|----------|--------|-------------|
| `validate :employee_in_ticket_company` / `validate :ticket_same_company` | model validations | Author and ticket must belong to the comment's company. |
| `has_stored_file :image` / `:file` slots | `HasStoredFilesConcern` | One image XOR one file under `system/ticket_comments/{image,file}`; `create_for!` routes by declared MIME (no Marcel) through `Storage::AttachService` with transaction + `with_upload_guard`. Unlike `CompanyTicketComment`, it adds no owner-level type/size limits — StoredFile's allowlist is the only gate. |
| `after_create :stamp_log` | `stamp_log` | Writes the audit `TicketLog` (`action: :commented`, actor = employee); errors are swallowed so a log failure never blocks the comment. |

---

### CompanyPaymentMethodAppointment (`app/models/company_payment_method_appointment.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_update :cascade_lifecycle_to_branch_appointments, if: :saved_change_to_lifecycle_status?` | 16 | `cascade_lifecycle_to_branch_appointments` | When the company-level row's `lifecycle_status` changes, mirrors that status to all `BranchPaymentMethodAppointment` rows for the same company + payment method via `update_all(lifecycle_status:)`. Branch-level updates never recurse (no callback on the branch model). |
| `validate :payment_method_country_matches_company` | 14 | `payment_method_country_matches_company` | Requires `payment_method.country` to match `company.country`; adds `payment_method: "country (...) does not match company country (...)"` otherwise. Skipped when either side is nil. |

### BranchPaymentMethodAppointment (`app/models/branch_payment_method_appointment.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `validate :payment_method_country_matches_company` | 15 | `payment_method_country_matches_company` | Same country-match rule as the company-level model. |
| `validate :payment_method_must_be_active_in_company` | 16 | `payment_method_must_be_active_in_company` | Requires an active (`lifecycle_status: :active`) `CompanyPaymentMethodAppointment` for the same company + payment method. Adds `branch: "payment method is not active at the company level"` otherwise. Skipped when `company_id`/`payment_method_id` are blank (e.g. pre-derivation). |
| `validate :branch_must_belong_to_company` | 17 | `branch_must_belong_to_company` | Requires `branch.company_id == company_id` (`company_id` itself is derived from `branch` by `SetDefaultCompanyConcern`). Adds `branch: "does not belong to this company"` otherwise. |

---

### PolicyRoleAppointment (`app/models/policy_role_appointment.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_create :clear_company_permissions_cache` | 16 | `clear_company_permissions_cache` | Clears company-level permissions cache when a policy is newly assigned to a role. |
| `after_update :clear_company_permissions_cache, if: :workflow_status_changed?` | 17 | `clear_company_permissions_cache` | Clears permissions cache when appointment `workflow_status` changes (e.g., active ↔ inactive toggle). |
| `before_update :prevent_modification_if_owner` | 18 | `prevent_modification_if_owner` | Raises `ActiveRecord::ReadOnlyRecord` if `business_type == "owner"`. Owner policy appointments are immutable; skipped during the parent `Company` destruction cascade. |
| `before_destroy :prevent_modification_if_owner` | 19 | `prevent_modification_if_owner` | Same guard — blocks deletion of owner policy appointments, except during the parent `Company` destruction cascade. |

---

### Role (`app/models/role.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_touch :invalidate_employee_caches` | 30, 87 | `invalidate_employee_caches` | Bulk-updates `updated_at` on all associated employees via `employees.update_all(updated_at: Time.current)` — avoids loading records. Triggered when the Role is touched (e.g., by `Policy#touch_roles` or `PolicyRoleAppointment` `touch: true`). |
| `after_create :ensure_paired_notification_tag` | — | `ensure_paired_notification_tag` | Creates the role's `All <Role>` system `NotificationTag` (`find_or_create_by!`, rescues `RecordNotUnique`). Skipped for the `owner` role. See `Role#paired_tag_name`. |
| `after_update :rename_paired_notification_tag, if: :saved_change_to_name?` | — | `rename_paired_notification_tag` | Renames the paired tag found by the old name (`saved_change_to_name.first`); recreates it when missing; destroys the old tag when renamed to `owner`. Collision (`RecordInvalid`) is swallowed (tag keeps its name). |
| `before_destroy :destroy_paired_notification_tag` | — | `destroy_paired_notification_tag` | Destroys the paired tag via `NotificationTag#destroy_paired_for_role!` (bypasses the system-tag guard, cascades run). Skipped for the `owner` role. |

> **Note**: Line 87 is a duplicate declaration of the same callback. Both refer to the same private method.

---

### Role appointments (atomic: `EmployeeRoleAppointment`, `CustomerRoleAppointment`, `CustomerGroupRoleAppointment`, `DepartmentRoleAppointment`, `EmployeeGroupRoleAppointment`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_create :clear_company_permissions_cache` | 19 | `clear_company_permissions_cache` | Clears company-level permissions cache when a role is assigned. |
| `after_create :subscribe_employee_to_notification_tags` (`EmployeeRoleAppointment` only) | — | `subscribe_employee_to_notification_tags` | Subscribes the employee to `All Employees` + `All <Role>` system `NotificationTag`s (plus `Owner` when the employee is the owner). No-op when a tag is missing, e.g. legacy companies. Idempotent via `find_or_create_by!`; rescues `RecordNotUnique`. |
| `before_update :prevent_modification_if_owner` | 20 | `prevent_modification_if_owner` | Raises `ActiveRecord::ReadOnlyRecord` if `business_type == "owner"`. Owner role appointments are immutable; skipped during the parent `Company` destruction cascade. |
| `before_destroy :prevent_modification_if_owner` | 21 | `prevent_modification_if_owner` | Same guard — blocks deletion of owner role appointments, except during the parent `Company` destruction cascade. |
| `validate :only_one_owner_appointment_per_company, on: :create` | — | `only_one_owner_appointment_per_company` | Only one `owner` appointment per company per table (`EmployeeRoleAppointment` additionally requires the employee to have `owner` business_type). |

---

### Session (`app/models/session.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_create :set_request_details` | 8 | `set_request_details` | Sets `user_agent` and `ip_address` from `Current` attributes (`Current.user_agent`, `Current.ip_address`) before creating the session record. |
| `after_commit :refresh_cache, on: [:create, :update]` | — | `refresh_cache` | Writes a compact hash (`id`, `user_id`) to `Rails.sync_cache` under `CacheKeyService.session(id)` (TTL `CACHE_DEFAULT_EXPIRY` = 1 hour) for the per-request auth hot path. |
| `after_commit :remove_cache, on: :destroy` | — | `remove_cache` | Deletes `CacheKeyService.session(id)` from `Rails.sync_cache` (pub/sub evicts other instances). |

---

### NotificationTag (`app/models/notification_tag.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_destroy :prevent_destroy_if_system` | — | `prevent_destroy_if_system` | Raises `ActiveRecord::ReadOnlyRecord` if `business_type == "system"`. System tags (seeded at company init: `Owner`, `All Employees`, `All <Role>`) cannot be deleted; custom tags are unaffected. See `Seed::NotificationTagService`. Skipped when `destroying_paired_for_role` is set by `destroy_paired_for_role!` (the paired-tag removal owned by `Role#destroy_paired_notification_tag`). |

---

### Stock (`app/models/stock.rb`)

_No direct model callbacks since the 2026-09-09 stocks-taxonomy change._ The previous
`before_validation :inherit_category_from_product` and
`validate :category_must_match_product_category` were removed: stocks now belong to
their **own** `stocks`-resource categories (assigned by `CategoryConcern` / seed
services), independent of the product's category. `StockTransaction#recalibrate_stock_metrics`
now matches a stock by `company_id + warehouse_id + product_id` only.

---

### StockTransaction (`app/models/stock_transaction.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `after_create :recalibrate_stock_metrics` | 23 | `recalibrate_stock_metrics` | **The single quantity AND pending mutator for the stock domain** (docs/superpowers/specs/2026-09-23-stock-source-of-truth-design.md; pending branch added 2026-10-02, docs/superpowers/specs/2026-10-02-stock-pending-design.md). Hardened (2026-09-23): resolves the Stock row with `find_by!` (no lazy `find_or_initialize_by` creation — a missing row is a programming error), wraps the mutation in `stock.with_lock` (concurrent movements serialize), raises `StockMovementService::Error` when the delta would push `quantity` negative (whole movement rolls back — document + ledger + quantity), and saves via `stock.save!` so `Stock#after_save :sync_available_counter` keeps the Redis counter in step. All movement paths (`StockMovementService::*`, POS finalize, purchase completion) create ledger rows whose callback applies the quantity delta. `hold`/`release` rows (transaction_type 4/5) instead move `pending` only: hold requires `quantity − pending >= qty`, release requires `pending >= qty` (strict — over-release fails fast, never silent-floored). |

---

### StockPending (`app/models/stock_pending.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :stamp_status_changed_at, on: :create` | — | `stamp_status_changed_at` | Stamps `status_changed_at` on creation (default `Time.current` when blank). Every `release!`/`cancel!` transition re-stamps it alongside `released_at`. |
| `before_destroy :prevent_destroy_if_holding` | — | `prevent_destroy_if_holding` | Blocks destroy while the row is in the holding set (`pending`/`in_progress`/`initiated`). Adds error and `throw(:abort)` — open holds must be released/cancelled first so `pending` never leaks. |

> Holding lifecycle runs on `workflow_status` (holding set → released set); `release!` maps to `completed`, `cancel!` to `cancelled`. The rows never write `Stock` columns directly — `pending` moves only through the `hold`/`release` ledger rows created by `StockPendings::HoldService` / `ReleaseService`.

---

### Folder (`app/models/folder.rb`)

| Callback / validation | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | — | ActiveRecord `touch` | Touches the parent `Company` on create, update, and destroy. Invalidates the client cache. |
| `validate :name_not_reserved` | — | `name_not_reserved` | Rejects a non-system root folder named `system` case-insensitively (`STORAGE_SYSTEM_ROOT_NAME`); a user folder cannot shadow the hidden system tree. |
| `validate :parent_not_system_managed` | — | `parent_not_system_managed` | Rejects a non-system folder whose parent is `system_managed: true`; user folders cannot be created inside the hidden tree. |
| `validate :system_managed_immutable` | — | `system_managed_immutable` | On a persisted system folder, rejects rename, reparent (`parent_id` change), or clearing `system_managed`. |
| `before_destroy :prevent_destroy_if_not_empty` | — | `prevent_destroy_if_not_empty` | Blocks destroy when `children` or `stored_files` exist. Adds base error and `throw(:abort)` — non-empty folders must be emptied first so metering stays honest (docs/STORAGE.md). |

`scope :visible` (`where(system_managed: false)`) is used by every browser
query and by Storage Statistics' folder count. `Company#destroy` tears down
storage through its own cascade (§ Company above), not through a
`dependent: :destroy` on `folders`/`stored_files`.

---

### StoredFile (`app/models/stored_file.rb`)

| Callback / validation | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | — | ActiveRecord `touch` | Touches the parent `Company` on create, update, and destroy. Invalidates the client cache. |
| `validate :attachable_name_pairing` | — | `attachable_name_pairing` | When `attachment_name` is present, `attachable` must also be present (slot uploads always name their owner slot; plain folder uploads leave both blank). |
| `validate :folder_same_company` / `validate :attachable_same_company` | — | same-company guards | Folder and (when it responds to `company_id`) the attachable must belong to the StoredFile's company. |
| `validate :file_must_be_attached` | — | `file_must_be_attached` | Requires the Active Storage `file` attachment to be attached. |
| `validate :acceptable_file` | — | `acceptable_file` | Enforces `ACCEPTABLE_STORED_FILE_TYPES` and `STORED_FILE_MAX_SIZES_BY_TYPE` (category via `StoredFile.file_category`); reports MIME/size errors on the candidate before save. |
| `before_save :sync_file_metadata` | — | `sync_file_metadata` | Copies `file.blob` audit columns (`file_size`, `content_type`, `extension` from filename) so billing can sum without touching blobs. Fills `name` from blob filename when blank. |
| `after_commit :enqueue_storage_replica, on: :create` | — | `enqueue_storage_replica` | Storage migration dual-write (docs/STORAGE.md §10): when a sync-active `StorageCampaign` exists, registers this file's `StorageReplica` via `Storage::ReplicaRegistrarService` and enqueues its copy to the target service. No-op without an active campaign (one indexed lookup per upload). |
| `before_destroy :enqueue_storage_replica_cleanups` | — | `enqueue_storage_replica_cleanups` | Marks this file's campaign replicas obsolete and enqueues `StorageReplicas::CleanupJob` with captured key+provider args for the target copy (plus the source copy when already promoted), so erasure reaches every replica copy; the normal blob `purge_later` still removes the serving copy. |

Associations: `belongs_to :folder`, `belongs_to :attachable, polymorphic: true,
optional: true`, `has_one_attached :file, dependent: :purge_later` with variants
`:mini`, `:medium`, `:profile`, `:display`, `:card`, `:full`, `:thumb`,
`:preview` (see `docs/STORAGE.md`). `effective_content_type` /
`effective_byte_size` expose blob values before metadata sync, so owner
validations can run pre-save. `discard_failed_upload!` destroys a persisted row
after a storage upload failure (rescued/logged best-effort). `Storage::AttachService`
is the single slot write path; only folder-browser upload and import ingest
attach directly.

---

### StorageCampaign / StorageReplica (`app/models/storage_campaign.rb`, `app/models/storage_replica.rb`)

No callbacks. Campaign lifecycle transitions are explicit guarded methods
(`start!`, `pause!`/`resume!`, `begin_verification!`, `begin_promotion!`,
`mark_promoted!`, `cancel!`, `complete!`, `reset_failed_replicas!`) raising
`StorageCampaign::InvalidTransition`; replica state changes go through
`claim!` (atomic pending/failed → copying) and `mark_verified!` /
`mark_failed!` / `mark_obsolete!` / `mark_cleaned!`, driven by
`Storage::ReplicaSyncService`, `Storage::CampaignSweeperService`,
`Storage::AuditService`, and `Storage::PromotionService` (docs/STORAGE.md §10).

---

### TaxCode (`app/models/tax_code.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :normalize_code` | — | `normalize_code` | Uppercases and strips an entered code; when blank on a new record it generates an uppercase identifier from the name (`VAT 10%` → `VAT_10`) and appends `_2`, `_3`, … until unique inside the company. |

---

### TableConfig (`app/models/table_config.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `belongs_to :company, touch: true` | 12 | ActiveRecord `touch` | Touches the parent `Company` on create, update, and destroy of a TableConfig. Invalidates the client cache. |
| `before_validation :normalize_columns` | 106 | `normalize_columns` | Resolves each column's source: real DB standard columns get canonical labels and keep search/filter; computed model columns get canonical name/type and have search/filter stripped; ghost standard keys are dropped; property/extra labels come from the PropertyMapping. Unknown keys keep their submitted name. See `docs/COMPUTED_COLUMNS.md`. |

---

### System (`app/models/system.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_create :ensure_company!` | — | `ensure_company!` | Creates (or heals) the dedicated system company: finds-or-creates a `super_admin` user (`<code>@system.com`, random password) and a `Company` (`business_type: :system`, `Company#system_owned = true` → owner records only, no retail/hospital seeding, no owner-role demotion) inside the System's save transaction, then links `systems.company_id`. Idempotent — also used by `Seed::Global::Seeder` on every server boot to repair links after reseeding wipes. |
| `validate :prevent_identity_changes, on: :update` | 17 | `prevent_identity_changes` | Blocks changes to `code` and `name` on update. Geographic records (`system_global`, `system_us`, `system_vn`) keep permanent identity. |
| `before_destroy :prevent_destruction` | 20 | `prevent_destruction` | Blocks deletion of System records. Adds error and `throw(:abort)`. System records are permanent. |

*Rationale for the system-company callback: see `docs/SYSTEM_COMPANY.md`.*

---

### PurgeUser (`app/models/purge_user.rb`)

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :derive_schedule, on: :create` | 50 | `derive_schedule` | Stamps `requested_at` (when blank) and derives `purge_at = requested_at + grace_period_days.days` (when blank), so the deadline always comes from the snapshotted column, never a hard-coded duration. Explicit `purge_at` values are preserved. |

---

### User (`app/models/user.rb`)

| Callback | Line | Block/Method | Description |
|----------|------|-------------|-------------|
| `before_validation if: :email_changed?, on: :update do` | 23 | Block | Invalidates email verification by setting `self.verified = false` when the email address is changed on an update. |
| `after_update if: :password_digest_previously_changed? do` | 27 | Block | Invalidates all other sessions (except current session) when the password changes. Uses `sessions.where.not(id: current_session).delete_all` for security. |
| `after_commit :ms_perform_index_tasks` (via `Meilisearch::Rails`, declared in `User::SearchConcern`) | — | gem-internal | Enqueues `MeilisearchIndexJob("User", id, false)` on create/update — async indexing, same pipeline as `DynamicSearchConcern` models. |
| `after_commit(on: :destroy) :ms_enqueue_remove_from_index!` (via `Meilisearch::Rails`) | — | gem-internal | Enqueues `MeilisearchIndexJob("User", id, true)` to remove the document from the `User` index. |
| `after_commit :refresh_cache, on: [:create, :update]` | — | `refresh_cache` | Writes the user attributes hash to `Rails.sync_cache` under `CacheKeyService.user(id)` (TTL `CACHE_DEFAULT_EXPIRY` = 1 hour). |
| `after_commit :remove_cache, on: :destroy` | — | `remove_cache` | Deletes `CacheKeyService.user(id)` from `Rails.sync_cache` (pub/sub evicts other instances). |

---

## 2. Concern Callbacks

Callbacks defined in shared concerns that apply to any model that includes them.

---

### ImmutableRecordConcern (`app/models/concerns/immutable_record_concern.rb`)

Renders records read-only after creation. Prevents both updates and deletion.

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_update :prevent_modification` | 7 | `prevent_modification` | Raises `ActiveRecord::ReadOnlyRecord` with message: `"#{self.class} is shared and immutable. You can only create new records."` |
| `before_destroy :prevent_modification` | 10 | `prevent_modification` | Same guard applied to deletion. |

**Included in (3 models):** `Address`, `SubscriptionGroup`, `Membership`

---

### SetDefaultCompanyConcern (`app/models/concerns/set_default_company_concern.rb`)

Auto-derives `company_id` on atomic pairwise Appointment records from the associated concrete resource.

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :set_default_company_from_resource` | 34 | `set_default_company_from_resource` | Derives `company_id` from the first associated record that responds to `company_id` (e.g., `employee.company_id` for `EmployeeTaskAppointment`). Only sets if not already present. Iterates all `belongs_to` associations except `company`; falls back to the company pair side (e.g., `AddressCompanyAppointment#company`). |

**Included in (127 models):** All atomic `*_appointments` tables, named alphabetically per pair (`A_B_appointments`, e.g., `ArticleEmployeeAppointment`, `DepartmentEmployeeAppointment`, `EmployeeTaskAppointment`, `CustomerCustomerGroupAppointment`, `FacilityFacilityGroupAppointment`, `ProductProductGroupAppointment`, `ServiceServiceGroupAppointment`, `EmployeeServiceAppointment`, `CustomerServiceAppointment`, plus address/tag/order/payment/policy/role/purchase/subscription pairs owned by their domain docs).

The ERP schema wave (2026-11-17) added 21 more includers — they are child rows or atomic
pairs whose company must derive from the owning record rather than from the caller:
`ApplicantInterview`, `BomLine`, `CommentMention`, `CommissionTier`, `CourseLesson`,
`CustomerUserAppointment`, `EmployeeManagerAppointment`, `LandedCostAllocation`,
`MaintenanceCheck`, `OrderPickWaveAppointment`, `PickTask`, `PriceListItem`,
`ProductBundleComponent`, `ProductionOperation`, `ProductionOrderMaterial`,
`ProductionOrderOperation`, `PurchaseMatchAppointment`, `PurchaseParentAppointment`,
`QualityCheck`, `ServiceVisitPart`, `StockCountLine`.

---

### OperationAppointmentConcern (`app/models/concerns/operation_appointment_concern.rb`)

Gives a location model the company's full operation catalog as atomic appointment rows. The includer declares its appointment model, operation scope, and foreign key:

```ruby
operation_appointments_for BranchOperationAppointment, scope: :branch, foreign_key: :branch
```

| Callback | Method | Description |
|----------|--------|-------------|
| `after_create :ensure_operation_appointments` | `ensure_operation_appointments` | Calls `Seed::OperationService.ensure_appointments_for!` with the includer's appointment model/scope/foreign key. Idempotent. Returns early when `company` is blank. |

**Included in (2 models):** `Branch`, `Warehouse`.

---

### OperationPageCacheConcern (`app/models/concerns/operation_page_cache_concern.rb`)

Deletes the company-level Operations and Operation Configs index cache keys whenever an operation-domain row changes.

| Callback | Method | Description |
|----------|--------|-------------|
| `after_save :clear_operation_page_caches` + `after_destroy :clear_operation_page_caches` | `clear_operation_page_caches` | Deletes `CacheKeyService.company_operation_appointments(company_id)` and `CacheKeyService.company_operation_configs(company_id)` through `Rails.sync_cache`. Delete-only, so it is safe inside transactional tests. |

**Included in (5 models):** `Operation`, `BranchOperationAppointment`, `OperationWarehouseAppointment`, `Branch`, `Warehouse`.

---

### CategoryConcern (`app/models/concerns/category_concern.rb`)

Auto-assigns a default category on create if none is provided. Ensures every resource record has a category for dynamic property resolution and ABAC permission evaluation.

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :ensure_category, on: :create` | 10 | `ensure_category` | If `category` is nil and `company` is present, finds or creates a default `Category` record using `find_or_create_by!(company:, resource_name:)` with the model's plural name. Uses the same `find_or_create_for` pattern as seed services. |

**Included in (19 models):** `Branch`, `Brand`, `Customer`, `Department`, `Employee`, `EmployeeGroup`, `Facility`, `Invoice`, `Order`, `Product`, `PropertyMapping`, `Service`, `Stock`, `StockExport`, `StockImport`, `StockTransfer`, `Supplier`, `TableConfig`, `Warehouse`

---

### PropertySlotValidationConcern (`app/models/concerns/property_slot_validation_concern.rb`)

Validates every configured `property_*` slot against the limits of its real database column. There are no user-defined validation rules: strings max 255 characters, integers stay within the column's byte range, decimals obey precision/scale, booleans are true/false, and datetimes must be valid. Blank values are allowed. Auto-included via `PropertyMappingConcern`.

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `validate :property_slot_type_validations` | 20 | `property_slot_type_validations` | Iterates `property_mapping.properties`, looks up each key in the model's `columns_hash`, and applies the matching column-type rule. Metadata-only `extra_*` keys are skipped. |

**Included in (45 models):** All models including `PropertyMappingConcern` (products, services, branches, employees, customers, etc.)

---

### DynamicSearchConcern (`app/models/concerns/dynamic_search_concern.rb`)

Includes `Meilisearch::Rails` and declares one `meilisearch` block for every included model. Indexes `name`/`description`/`code`/`title`/`email` (when the columns exist) plus all `property_*` dynamic columns; `company_id`/`category_id`/`branch_id`/`workflow_status`/`business_type` + numeric/boolean/datetime properties are filterable. Auto-sync runs through the gem's callbacks, enqueued to `MeilisearchIndexJob` (Solid Queue) via the `enqueue:` proc.

| Callback | Method | Description |
|----------|--------|-------------|
| `after_commit :ms_perform_index_tasks` (via `Meilisearch::Rails`) | gem-internal | Indexes create/update in Meilisearch (async via `MeilisearchIndexJob` through the `enqueue:` proc). |
| `after_commit(on: :destroy) :ms_enqueue_remove_from_index!` (via `Meilisearch::Rails`) | gem-internal | Removes the document from the Meilisearch index on destroy (async via `MeilisearchIndexJob`). |

**Included in (45 models):** All models that include `PropertyMappingConcern` (products, services, branches, employees, customers, etc.).

---

### PropertyMappingConcern (`app/models/concerns/property_mapping_concern.rb`)

Auto-assigns a default property_mapping on create if none is provided. Derives `property_mapping` from `category.default_property_mapping`.

| Callback | Line | Method | Description |
|----------|------|--------|-------------|
| `before_validation :ensure_property_mapping, on: :create` | 10 | `ensure_property_mapping` | If `property_mapping` is nil and `category` is present, sets `self.property_mapping = category.default_property_mapping`. Ensures every resource record has a property_mapping for dynamic property resolution. |
| `validate :category_matches_property_mapping_category` | 11 | `category_matches_property_mapping_category` | Ensures the resource's `category_id` matches the `property_mapping.category_id`. Prevents inconsistency on update or manual assignment. Returns early if either association is blank. |

> **Opt-out for imports**: `before_validation :auto_populate_property_fields` fills empty property slots with seed-time random values. Set `record.skip_property_auto_population = true` to skip it. `Imports::DryRunService` and `Imports::RunService` set this flag so blank CSV cells stay blank instead of being invented.

**Included in (42 models):** All models that include `CategoryConcern` (19 models) plus additional managed resources: `Answer`, `Article`, `ArticleGroup`, `Cart`, `CartGroup`, `CustomerGroup`, `Document`, `DocumentGroup`, `Event`, `EventGroup`, `Exam`, `ExamGroup`, `FacilityGroup`, `Membership`, `OrderGroup`, `Payment`, `ProductGroup`, `Project`, `ProjectGroup`, `Question`, `ServiceGroup`, `Task`, `TaskGroup`

---

### HasStoredFilesConcern (`app/models/concerns/has_stored_files_concern.rb`)

The single DSL binding owners to `StoredFile` slots instead of Active Storage
attachments. `has_stored_file :avatar` declares a scoped `has_one` StoredFile
association (`where(attachment_name: "avatar")`, `as: :attachable`,
`class_name: "StoredFile"`, `dependent: :destroy`); `has_stored_files :images`
declares the matching `has_many`. The association name is the owner slot name
and becomes the hidden system folder leaf
`system/<owner.class.table_name>/<slot>`. Uploads go through
`Storage::AttachService`.

### AvatarConcern (`app/models/concerns/avatar_concern.rb`)

Included in `Employee` (load-bearing; not deleted). `has_stored_file :avatar`
stores the photo in `system/employees/avatar` of the employee's company;
`validate :acceptable_avatar` checks the StoredFile's `effective_byte_size`
(max 500KB) and `effective_content_type` (JPEG/PNG only). `avatar_url(variant)`
maps UI names through `AVATAR_VARIANT_MAP` (`thumb→mini`, `medium`, `profile`,
`card`, `full`, `display`) and falls back to the original `download_url` then
`/placeholders/default.png`. `User#avatar_url`/`#avatar` delegate via
`avatar_employee` (see `docs/AVATAR.md`).

### Document::AttachmentConcern (`app/models/concerns/document/attachment_concern.rb`)

Included in `Document`. `has_stored_files :images` / `:files` (slots under
`system/documents/images` and `system/documents/files`). Validations:
`acceptable_image_attachments` (max 10 images, max 1MB each, JPEG/PNG/GIF) and
`acceptable_file_attachments` (max 5 files, max 5MB each, allowed ticket file
types). Update appends new uploads and keeps existing StoredFiles; blank upload
params are a no-op.

### CompanyTicket::FileAttachmentConcern (`app/models/concerns/company_ticket/file_attachment_concern.rb`)

Included in `CompanyTicket`. `has_stored_files :files` (slot
`system/company_tickets/files`). `validate :acceptable_file_attachments`: max 5
files, max 5MB each, allowed images/PDF/text/Word/Excel types. Ticket-level
image URLs use blob download paths (not display representations).

### ImageConcern per-model (`app/models/concerns/{resource}/image_concern.rb`)

Each business resource gets its own namespaced `ImageConcern` (e.g., `Branch::ImageConcern`, `Brand::ImageConcern`). Provides `has_stored_files :images` (StoredFile rows in `system/<table>/images`) with validation for file size, content type, and count, and exposes `#image_urls` via `download_url`.

Each concern defines the same callback:

| Callback | Method | Description |
|----------|--------|-------------|
| `validate :acceptable_image_attachments` | `acceptable_image_attachments` | Validates each StoredFile image through `effective_byte_size`/`effective_content_type`: max 3 images total, max 1MB per file, only JPEG/PNG/GIF types allowed. |

**Included in (6 models + Product):**
- `Branch::ImageConcern` → `Branch`
- `Brand::ImageConcern` → `Brand`
- `Customer::ImageConcern` → `Customer`
- `Department::ImageConcern` → `Department`
- `Employee::ImageConcern` → `Employee`
- `Service::ImageConcern` → `Service`
- `Product::ImageConcern` → `Product` (pre-existing)

---

## 3. Summary Table

| Callback Type | Count | Models with Direct Declarations |
|--------------|-------|---------------------------------|
| `before_validation` | 5 | Address, User, (SetDefaultCompanyConcern → 34+ appointment models), (CategoryConcern → 19 models), (PropertyMappingConcern → 43 models) |
| `after_initialize` | 1 | Branch |
| `before_create` | 1 | Session |
| `after_create` | 6 | Category, Company, Branch (1), PolicyAppointment, PropertyMapping, RoleAppointment (plus OperationAppointmentConcern → Branch, Warehouse) |
| `belongs_to :company, touch: true` | 6 | Branch, Department, Category, PropertyMapping, TableConfig, Role |
| `after_update` (conditional) | 4 | Company (`workflow_status` suspension cache), CompanyPaymentMethodAppointment, PolicyAppointment, Operation (`metadata` reset) |
| `after_save` | 5 | (OperationPageCacheConcern → Operation, BranchOperationAppointment, OperationWarehouseAppointment, Branch, Warehouse) |
| `after_destroy` | 5 | (OperationPageCacheConcern → Operation, BranchOperationAppointment, OperationWarehouseAppointment, Branch, Warehouse) |
| `before_update` | 3 | PolicyAppointment, RoleAppointment, (ImmutableRecordConcern → 3 models) |
| `before_destroy` | 7 | Company (storage cascade), Folder, Employee, System, PolicyAppointment, RoleAppointment, (ImmutableRecordConcern → 3 models) |
| `before_discard` | 1 | Employee |
| `after_touch` | 2* | Role (duplicate declaration on lines 30 and 87) |
| `after_commit` | 4 | Session, User, Company, Employee (`refresh_cache`/`remove_cache` for compact record cache) |
| `after_rollback` | 1 | Company (`workflow_status` suspension cache cleanup) |
| `validate` | 5+ | CompanyPaymentMethodAppointment, BranchPaymentMethodAppointment, PropertyMapping, StoredFile/Folder validation methods, (PropertySlotValidationConcern → 45 models), (PropertyMappingConcern → 45 models), (Image concerns → 6 models + Product), (HasStoredFiles slots → Avatar, Document, CompanyTicket, TicketComment) |

**Total unique callback declarations: ~36 directly across 15 model files + 9 concern files propagating to ~70+ models.**

> **Note:** The image-concern entry covers the 6 per-model ImageConcern files (Branch, Brand, Customer, Department, Employee, Service) + the pre-existing `Product::ImageConcern`, all of which define the same `validate :acceptable_image_attachments` callback. Attachment slots now bind through `HasStoredFilesConcern` to `StoredFile` rows (not Active Storage `has_*_attached`); `Company#before_destroy :destroy_storage_cascade` owns storage teardown.

---

*Last updated: 2026-12-18. Auto-generated by codebase exploration.*
