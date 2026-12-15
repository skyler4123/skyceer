# Boot-provisioned Skyceer staff accounts (see docs/AUTHENTICATION.md §9).
#
# Runs inside Seed::Global::Seeder at every server boot, AFTER
# Seed::Global::SystemService (the @system.com system users are created
# there first, so this service never duplicates them or mails them).
# Guarantees every email on SKYCEER_SUPER_ADMIN_EMAILS / SKYCEER_ADMIN_EMAILS
# has a User with the matching role:
#
# - missing            → created (production: random password + invitation
#                        email after commit; dev/test: the shared initial
#                        password, no mail)
# - already correct    → untouched (boot never resets passwords)
# - staff role, email not on the matching list → disabled: demoted to
#                        company_employee and all sessions revoked
# - listed email held by a non-staff account → conflict: left untouched and
#                        error-logged by user id, never silently promoted
#
# Passwords and allowlist emails are never logged. Invitation mail is sent
# with deliver_later after the seeder transaction commits: boot runs from
# after_initialize, before routes exist in production, so mail must never
# be rendered synchronously here.
class Seed::Global::StaffService
  def self.ensure_all!
    created = []
    SKYCEER_SUPER_ADMIN_EMAILS.each { |email| ensure_staff_user!(email, :super_admin, created) }
    SKYCEER_ADMIN_EMAILS.each { |email| ensure_staff_user!(email, :admin, created) }
    disable_unsupported_staff!
    created
  end

  # Production-only password-setup mail for staff created by this boot.
  # The mail carries a signed reset link only — never the password.
  def self.deliver_invitations(users)
    return unless Rails.env.production?

    users.each do |user|
      UserMailer.with(user: user, company: nil).invitation_instructions.deliver_later
    rescue StandardError => e
      Rails.logger.warn("[Seed] Staff invitation failed for user_id=#{user.id}: #{e.class}")
    end
  end

  def self.ensure_staff_user!(email, role, created)
    user = User.find_by(email: email)

    if user.nil?
      password = initial_password
      created << User.create!(
        email: email,
        system_role: role,
        verified: true,
        password: password,
        password_confirmation: password
      )
    elsif user.system_role.to_s != role.to_s && !staff_role?(user)
      Rails.logger.error(
        "[Seed] Staff email conflict: user_id=#{user.id} holds a listed staff email " \
        "with role=#{user.system_role.inspect}; left untouched for manual resolution"
      )
    end
  end
  private_class_method :ensure_staff_user!

  def self.disable_unsupported_staff!
    User.where(system_role: %i[super_admin admin]).find_each do |user|
      next if supported_staff?(user)

      previous_role = user.system_role
      user.update!(system_role: :company_employee)
      user.sessions.destroy_all
      Rails.logger.warn(
        "[Seed] Disabled unsupported staff account user_id=#{user.id} " \
        "from=#{previous_role} to=company_employee"
      )
    end
  end
  private_class_method :disable_unsupported_staff!

  def self.supported_staff?(user)
    (user.system_role_super_admin? && SKYCEER_SUPER_ADMIN_EMAILS.include?(user.email)) ||
      (user.system_role_admin? && SKYCEER_ADMIN_EMAILS.include?(user.email))
  end
  private_class_method :supported_staff?

  def self.staff_role?(user)
    %w[super_admin admin].include?(user.system_role.to_s)
  end
  private_class_method :staff_role?

  def self.initial_password
    Rails.env.production? ? SecureRandom.hex(20) : SKYCEER_STAFF_INITIAL_PASSWORD
  end
  private_class_method :initial_password
end
