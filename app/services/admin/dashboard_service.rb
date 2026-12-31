# frozen_string_literal: true

# Admin::DashboardService — platform-wide counts for the admin dashboard.
#
# Why it exists: staff need one glanceable answer to "is the platform
# growing, and is anything waiting on us?" without a DB console. Every
# number is a live COUNT; each total also carries its last-30-days count so
# growth is visible without charts.
# How it works: counts are global (no company scope, admin precedent). Owner
# usage mirrors User#company_creation_block_reason exactly (company_owner
# users vs MAX_COMPANY_OWNERS). Open-ticket counts reuse
# CompanyTicket.open_tickets and the shared admin_open_ticket_count cache
# key so this page, the tickets pool, and mobile admin cannot drift.
# The whole payload is cached for CACHE_DEFAULT_EXPIRY (1 hour, TTL only;
# ticket changes bust it via CompanyTicket#invalidate_count_caches). The
# cache is display-only: owner gating must never read it — that check
# counts live in the DB (User#company_creation_block_reason).
# Money is never summed across companies — mixed currencies would make the
# sum meaningless; totals are counts only.
# Count scopes: models count through their default scope. Employee includes
# Discard::Model, so discarded employees are excluded; the other totalled
# models have no discard scope.
module Admin
  class DashboardService
    WINDOW = 30.days

    # model key => model class, in display order.
    TOTAL_MODELS = {
      branches: Branch,
      departments: Department,
      employees: Employee,
      customers: Customer,
      suppliers: Supplier,
      products: Product,
      services: Service,
      orders: Order,
      invoices: Invoice
    }.freeze

    def self.call
      new.call
    end

    def call
      Rails.sync_cache.fetch(CacheKeyService.admin_dashboard, expires_in: CACHE_DEFAULT_EXPIRY) do
        build_payload
      end
    end

    private

    def build_payload
      {
        owners: owners_summary,
        companies: count_summary(Company),
        users: users_summary,
        totals: totals_summary,
        waiting: waiting_summary
      }
    end

    def count_summary(model)
      {
        total: model.count,
        new_last_30_days: model.where(created_at: WINDOW.ago..).count
      }
    end

    def owners_summary
      used = User.where(system_role: :company_owner).count
      limit = MAX_COMPANY_OWNERS
      {
        used: used,
        limit: limit,
        remaining: [ limit - used, 0 ].max,
        status: owner_status(used: used, limit: limit),
        new_last_30_days: User.where(system_role: :company_owner, created_at: WINDOW.ago..).count
      }
    end

    def owner_status(used:, limit:)
      return "closed" if limit.zero?
      return "full" if used >= limit

      "open"
    end

    def users_summary
      # Enum GROUP BY returns label keys ("admin") on this stack; normalize
      # through system_roles so both label and integer keys resolve.
      role_counts = User.group(:system_role).count.transform_keys { |key| User.system_roles.key(key) || key.to_s }
      {
        total: User.count,
        new_last_30_days: User.where(created_at: WINDOW.ago..).count,
        by_role: {
          company_owner: role_counts["company_owner"].to_i,
          company_employee: role_counts["company_employee"].to_i,
          company_customer: role_counts["company_customer"].to_i,
          platform_staff: role_counts["admin"].to_i + role_counts["super_admin"].to_i
        }
      }
    end

    def totals_summary
      TOTAL_MODELS.transform_values { |model| count_summary(model) }
    end

    def waiting_summary
      open_tickets = Rails.sync_cache.fetch(CacheKeyService.admin_open_ticket_count, expires_in: CACHE_DEFAULT_EXPIRY) do
        CompanyTicket.open_tickets.count
      end
      {
        open_tickets: open_tickets,
        unassigned_tickets: CompanyTicket.open_tickets.where(assigned_user_id: nil).count,
        urgent_tickets: CompanyTicket.open_tickets.where(priority: :urgent).count,
        unreviewed_ai_conversations: AiChatConversation.with_ai_chat_messages.triage_status_unreviewed.count,
        companies_zero_credits: CompanyWallet.where(
          "main_credit_balance + promo_credit_balance + subscription_credit_balance <= 0"
        ).count
      }
    end
  end
end
