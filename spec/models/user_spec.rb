# spec/models/user_spec.rb
require 'rails_helper'

RSpec.describe User, type: :model do
  describe "associations" do
    it { should have_many(:sessions).dependent(:destroy) }
    it { should have_many(:sign_in_tokens).dependent(:destroy) }
    it { should have_many(:companies).dependent(:destroy) }
    it { should have_many(:employees).dependent(:destroy) }
    it { should have_many(:customers).dependent(:destroy) }
    it { should belong_to(:parent_user).class_name("User").optional }
    it { should have_many(:child_users).class_name("User").with_foreign_key("parent_user_id").dependent(:destroy) }
  end

  describe "validations" do
    it { should validate_presence_of(:email) }
describe "name uniqueness" do
      let!(:user) { create(:user, name: "Skyceer User") }

      it "validates uniqueness when present" do
        new_user = build(:user, name: "Skyceer User")
        expect(new_user).not_to be_valid
        expect(new_user.errors[:name]).to include("has already been taken")
      end

      it "allows multiple users with blank names" do
        create(:user, name: "")
        expect { create(:user, name: "") }.not_to raise_error

        create(:user, name: nil)
        expect { create(:user, name: nil) }.not_to raise_error
      end
    end
  end

  describe "enums" do
    it { should define_enum_for(:system_role).with_values(super_admin: 0, admin: 1, company_owner: 2, company_employee: 3, company_customer: 4).with_prefix(:system_role) }
    it { should define_enum_for(:country) }
  end

  describe "password reset token" do
    let(:user) do
      create(:user,
             email: "token_expiry@example.com",
             password: "Password@1234",
             password_confirmation: "Password@1234")
    end

    it "has a 15-minute expiry constant" do
      expect(PASSWORD_RESET_TOKEN_EXPIRY).to eq(15.minutes)
    end

    it "resolves before 15 minutes" do
      token = user.generate_token_for(:password_reset)

      travel_to 14.minutes.from_now do
        expect(User.find_by_token_for(:password_reset, token)).to eq(user)
      end
    end

    it "does not resolve after 15 minutes" do
      token = user.generate_token_for(:password_reset)

      travel_to 15.minutes.from_now + 1.second do
        expect(User.find_by_token_for(:password_reset, token)).to be_nil
      end
    end

    it "is invalidated when the password changes" do
      token = user.generate_token_for(:password_reset)
      user.update!(password: "NewPassword@1234", password_confirmation: "NewPassword@1234")

      expect(User.find_by_token_for(:password_reset, token)).to be_nil
    end
  end

  describe "#platform_staff?" do
    it "returns true for a super_admin whose email is on the super admin list" do
      user = User.new(system_role: :super_admin, email: SKYCEER_SUPER_ADMIN_EMAILS.first)
      expect(user).to be_platform_staff
    end

    it "returns true for an admin whose email is on the admin list" do
      user = User.new(system_role: :admin, email: SKYCEER_ADMIN_EMAILS.first)
      expect(user).to be_platform_staff
    end

    it "returns false for a super_admin whose email is not on any staff list" do
      user = User.new(system_role: :super_admin, email: "not_staff@example.com")
      expect(user).not_to be_platform_staff
    end

    it "returns false for an admin whose email is not on any staff list" do
      user = User.new(system_role: :admin, email: "not_staff@example.com")
      expect(user).not_to be_platform_staff
    end

    it "returns false when the role and the list disagree" do
      expect(User.new(system_role: :admin, email: SKYCEER_SUPER_ADMIN_EMAILS.first)).not_to be_platform_staff
      expect(User.new(system_role: :super_admin, email: SKYCEER_ADMIN_EMAILS.first)).not_to be_platform_staff
      expect(User.new(system_role: :company_owner, email: SKYCEER_SUPER_ADMIN_EMAILS.first)).not_to be_platform_staff
    end

    it "returns false for company roles" do
      %i[company_owner company_employee company_customer].each do |role|
        expect(User.new(system_role: role)).not_to be_platform_staff
      end
    end
  end

  describe "#platform_super_admin?" do
    it "returns true only for a super_admin on the super admin list" do
      user = User.new(system_role: :super_admin, email: SKYCEER_SUPER_ADMIN_EMAILS.first)
      expect(user).to be_platform_super_admin
    end

    it "returns false for a listed admin" do
      user = User.new(system_role: :admin, email: SKYCEER_ADMIN_EMAILS.first)
      expect(user).not_to be_platform_super_admin
    end

    it "returns false for a super_admin off the list" do
      user = User.new(system_role: :super_admin, email: "not_staff@example.com")
      expect(user).not_to be_platform_super_admin
    end

    it "returns true for the last super admin allowlist entry" do
      user = User.new(system_role: :super_admin, email: SKYCEER_SUPER_ADMIN_EMAILS.last)
      expect(user).to be_platform_super_admin
    end
  end

  describe "staff email allowlist validation" do
    it "allows creating a staff user whose email is on the matching list" do
      user = build(:user, system_role: :super_admin, email: SKYCEER_SUPER_ADMIN_EMAILS.first)
      expect(user).to be_valid
    end

    it "rejects creating a super_admin whose email is not on the super admin list" do
      user = build(:user, system_role: :super_admin, email: "not_staff@example.com")
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is not authorized for Skyceer staff access")
    end

    it "rejects creating an admin whose email is on the super admin list (lists do not cross)" do
      user = build(:user, system_role: :admin, email: SKYCEER_SUPER_ADMIN_EMAILS.first)
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is not authorized for Skyceer staff access")
    end

    it "rejects promoting an existing user to a staff role off the lists" do
      user = create(:user)
      expect(user.update(system_role: :admin)).to be(false)
      expect(user.reload.system_role).to eq("company_employee")
    end

    it "still allows non-staff users with any email" do
      user = build(:user, system_role: :company_owner, email: "owner@example.com")
      expect(user).to be_valid
    end

    it "rejects creating a non-staff user whose email is on the super admin list (staff are sign-in only)" do
      user = build(:user, system_role: :company_employee, email: SKYCEER_SUPER_ADMIN_EMAILS.last)

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is reserved for Skyceer staff sign-in")
    end

    it "rejects creating a company_owner whose email is on the admin list" do
      user = build(:user, system_role: :company_owner, email: SKYCEER_ADMIN_EMAILS.last)

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is reserved for Skyceer staff sign-in")
    end

    it "still allows updating an existing account that holds a listed email (grandfathered rows)" do
      user = create(:user)
      user.update_columns(email: SKYCEER_SUPER_ADMIN_EMAILS.last)

      expect(user.update(name: "Renamed Owner")).to be(true)
    end
  end

  describe "#company_owner" do
    it "returns self when parent_user is nil" do
      user = build_stubbed(:user, parent_user: nil)
      expect(user.company_owner).to eq(user)
    end

    it "returns parent_user when parent_user is present" do
      parent = build_stubbed(:user)
      user = build_stubbed(:user, parent_user: parent)
      expect(user.company_owner).to eq(parent)
    end
  end

  describe "#employee_users" do
    it "is an alias for child_users" do
      user = build_stubbed(:user)
      expect(user.employee_users).to eq(user.child_users)
    end
  end

  describe "#can_create_company?" do
    let(:owner_user) { create(:user, :company_owner) }
    let(:company) { create(:company, user: owner_user) }

    it "returns true for a company owner" do
      expect(owner_user.can_create_company?).to be true
    end

    it "returns true for an account that does not belong to any company yet" do
      fresh_user = create(:user)

      expect(fresh_user.can_create_company?).to be true
    end

    it "returns false for a platform admin" do
      admin = create(:user, :admin)

      expect(admin.can_create_company?).to be false
    end

    it "returns false for an employee of a company" do
      employee_user = create(:user)
      create(:employee, company: company, user: employee_user)

      expect(employee_user.can_create_company?).to be false
    end

    it "returns false for a customer of a company" do
      customer_user = Seed::UserService.create(system_role: :company_customer)
      Seed::CustomerService.create(company: company, user: customer_user)

      expect(customer_user.can_create_company?).to be false
    end

    it "returns false for a fresh account once the owner cap is reached" do
      stub_const("MAX_COMPANY_OWNERS", 1)
      create(:company)
      fresh_user = create(:user)

      expect(fresh_user.can_create_company?).to be false
      expect(fresh_user.company_creation_block_reason).to eq(:owner_limit)
    end

    it "still returns true for an existing owner once the owner cap is reached" do
      stub_const("MAX_COMPANY_OWNERS", 1)
      owner_user = create(:user, :company_owner)
      create(:company, user: owner_user)
      fresh_user = create(:user)

      expect(fresh_user.can_create_company?).to be false
      expect(owner_user.can_create_company?).to be true
      expect(owner_user.company_creation_block_reason).to be_nil
    end

    it "counts owner accounts, not the companies they own" do
      stub_const("MAX_COMPANY_OWNERS", 2)
      owner_user = create(:user, :company_owner)
      create(:company, user: owner_user)
      create(:company, user: owner_user)
      fresh_user = create(:user)

      expect(fresh_user.can_create_company?).to be true
    end
  end

  describe "cache keys" do
    it "writes the user record under the service key" do
      user = create(:user)
      user.send(:refresh_cache)

      expect(Rails.sync_cache.read(CacheKeyService.user(user.id))).to be_present
    end

    it "removes the user record key on destroy" do
      user = create(:user)
      key = CacheKeyService.user(user.id)
      user.send(:refresh_cache)
      expect(Rails.sync_cache.read(key)).to be_present

      user.send(:remove_cache)

      expect(Rails.sync_cache.read(key)).to be_nil
    end
  end
end
