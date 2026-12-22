# app/controllers/system_referrals_controller.rb
# Serves Stimulus: system_referrals--show (system referral page)
# Endpoints: GET /system_referral (show) — Shell-First shell + JSON state;
#            POST /system_referral/redeem — paste a referral code (owners
#            who have not redeemed yet);
#            POST /system_referral/allocate — move referral pool credits
#            into one of the owner's own companies.
# Owner-only (system_role company_owner); all failures return
# { errors: [...] } with :unprocessable_content (see docs/API_ERROR_FORMAT.md).

class SystemReferralsController < ApplicationController
  before_action :require_company_owner!

  def show
    respond_to do |format|
      format.html { render html: "", layout: true }
      format.json { render json: referral_state }
    end
  end

  def redeem
    result = SystemReferrals::RedeemService.call(
      code: params[:code].to_s, referred_user: current_user
    )
    render_redeem_result(result)
  end

  def allocate
    company = current_user.companies.find_by(id: params[:company_id])
    result = SystemReferrals::AllocateService.call(
      user: current_user, company: company, amount: params[:amount]
    )
    return render_allocate_result(result) if result[:success]

    render json: { errors: result[:errors] }, status: :unprocessable_content
  end

  private
    def require_company_owner!
      return if current_user&.system_role_company_owner?

      respond_to do |format|
        format.html { redirect_to root_path, alert: "The referral program is available to company owners." }
        format.json { render json: { errors: [ "The referral program is available to company owners." ] }, status: :forbidden }
      end
    end

    def render_redeem_result(result)
      if result[:success]
        render json: {
          success: true,
          message: "Referral code applied. Credits are added after both accounts are ready.",
          state: referral_state
        }
      else
        render json: { errors: result[:errors] }, status: :unprocessable_content
      end
    end

    def render_allocate_result(result)
      render json: {
        success: true,
        message: "Referral credits added to #{result[:allocation].company.name}.",
        state: referral_state
      }
    end

    def referral_state
      referral = SystemReferrals::CodeService.ensure_for(current_user)
      as_referrer = SystemReferralAppointment.where(referrer_user: current_user)
      as_referred = SystemReferralAppointment.find_by(referred_user: current_user)
      pending_as_referrer = as_referrer.where(granted_at: nil)

      {
        code: referral.code,
        share_link: "#{request.base_url}/sign_up?ref=#{referral.code}",
        available_credits: referral.available_credits,
        earned_credits: referral.earned_credits,
        allocated_credits: SystemReferralAllocation.where(system_referral: referral).sum(:credits),
        referrer_credits: SYSTEM_REFERRAL_REFERRER_CREDITS,
        referred_credits: SYSTEM_REFERRAL_REFERRED_CREDITS,
        redeemed: as_referred.present?,
        my_redemption: as_referred && {
          status: as_referred.granted_at.present? ? "granted" : "pending",
          credits: as_referred.referred_credits,
          granted_at: as_referred.granted_at&.iso8601,
          created_at: as_referred.created_at.iso8601
        },
        stats: {
          invited_count: as_referrer.count,
          granted_count: as_referrer.where.not(granted_at: nil).count,
          pending_count: pending_as_referrer.count,
          pending_credits: pending_as_referrer.sum(:referrer_credits)
        },
        companies: companies_state,
        referrals: as_referrer.order(created_at: :desc).limit(20).map { |a| appointment_state(a, :referrer) } +
                   (as_referred ? [ appointment_state(as_referred, :referred) ] : []),
        allocations: SystemReferralAllocation.where(system_referral: referral)
                                             .includes(:company)
                                             .order(created_at: :desc)
                                             .limit(20)
                                             .map { |al| allocation_state(al) }
      }
    end

    def companies_state
      current_user.companies.order(:created_at).map do |company|
        {
          id: company.id,
          name: company.name,
          credit_balance: company.company_wallet&.total_credit_balance || 0
        }
      end
    end

    def appointment_state(appointment, role)
      {
        role: role.to_s,
        credits: role == :referrer ? appointment.referrer_credits : appointment.referred_credits,
        status: appointment.granted_at.present? ? "granted" : "pending",
        granted_at: appointment.granted_at&.iso8601,
        created_at: appointment.created_at.iso8601
      }
    end

    def allocation_state(allocation)
      {
        company_name: allocation.company.name,
        credits: allocation.credits,
        created_at: allocation.created_at.iso8601
      }
    end
end
