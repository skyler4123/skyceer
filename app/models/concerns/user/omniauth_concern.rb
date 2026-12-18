# frozen_string_literal: true

# User::OmniauthConcern — Atomic purpose: find-or-create from an OmniAuth
# provider payload.
#
# Why it exists: OAuth sign-in must reconcile provider/uid with an existing
# email account. The User stores no profile data, so provider name fields are
# never persisted (PDP: name/photo belong to the tenant Employee record).
# How it works: .from_omniauth finds by provider/uid or email, fills missing
# provider/uid/password, saves, and returns the user.
# Main associations: none directly; operates on User records.
module User::OmniauthConcern
  extend ActiveSupport::Concern

  included do
    def self.from_omniauth(auth_data)
      # Find existing user or initialize a new one
      user = find_by(provider: auth_data.provider, uid: auth_data.uid) || find_by(email: auth_data.info.email)

      if user.nil?
        user = User.new(
          provider: auth_data.provider,
          uid: auth_data.uid,
          email: auth_data.info.email,
          verified: true, # Google emails are pre-verified
          system_role: :company_employee
        )
      else
        # Ensure provider and uid are synced if they logged in via email previously
        user.provider ||= auth_data.provider
        user.uid ||= auth_data.uid
      end

      # If your password_digest is required, provide a random fallback for OAuth accounts
      if user.password_digest.blank?
        user.password = SecureRandom.hex(16)
      end

      user.save
      user
    end
  end
end
