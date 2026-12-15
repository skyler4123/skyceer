require "rails_helper"

RSpec.describe Seed::Global::StaffService do
  let(:all_staff_emails) { SKYCEER_SUPER_ADMIN_EMAILS + SKYCEER_ADMIN_EMAILS }

  describe ".ensure_all!" do
    it "creates every allowlisted staff user with the matching role" do
      created = described_class.ensure_all!

      SKYCEER_SUPER_ADMIN_EMAILS.each do |email|
        expect(User.find_by(email: email)).to be_platform_super_admin
      end
      SKYCEER_ADMIN_EMAILS.each do |email|
        expect(User.find_by(email: email)).to be_platform_staff
      end
      expect(created.map(&:email)).to match_array(all_staff_emails)
    end

    it "signs created staff in with the dev/test initial password" do
      described_class.ensure_all!

      user = User.find_by!(email: SKYCEER_SUPER_ADMIN_EMAILS.last)

      expect(user.authenticate("Password@1234")).to eq(user)
      expect(user.verified).to be(true)
    end

    it "is idempotent and never resets an existing staff password on rerun" do
      described_class.ensure_all!
      user = User.find_by!(email: SKYCEER_SUPER_ADMIN_EMAILS.last)
      user.update!(password: "ChangedByOwner@9876", password_confirmation: "ChangedByOwner@9876")

      expect { described_class.ensure_all! }
        .not_to change { User.where(email: all_staff_emails).count }
      expect(user.reload.authenticate("ChangedByOwner@9876")).to eq(user)
    end

    it "disables a staff-role user whose email is no longer allowlisted" do
      user = create(:user)
      user.update_columns(system_role: :super_admin)
      user.sessions.create!(single_access_token: SecureRandom.hex(20))

      described_class.ensure_all!

      expect(user.reload.system_role).to eq("company_employee")
      expect(user.sessions).to be_empty
    end

    it "keeps an allowlisted staff user and their sessions untouched" do
      user = create(:user, :super_admin)
      session = user.sessions.create!(single_access_token: SecureRandom.hex(20))

      described_class.ensure_all!

      expect(user.reload.system_role).to eq("super_admin")
      expect(user.sessions).to include(session)
    end

    it "leaves a non-staff account holding a staff email untouched instead of promoting it" do
      user = create(:user)
      user.update_columns(email: SKYCEER_SUPER_ADMIN_EMAILS.last)

      described_class.ensure_all!

      expect(user.reload.system_role).to eq("company_employee")
    end
  end

  describe ".deliver_invitations", active_job: true do
    it "sends no invitation mail outside production" do
      user = create(:user, :super_admin)

      expect { described_class.deliver_invitations([ user ]) }
        .not_to have_enqueued_mail(UserMailer, :invitation_instructions)
    end

    it "enqueues the password-setup invitation in production" do
      user = create(:user, :super_admin)
      allow(Rails.env).to receive(:production?).and_return(true)

      expect { described_class.deliver_invitations([ user ]) }
        .to have_enqueued_mail(UserMailer, :invitation_instructions)
    end
  end
end
