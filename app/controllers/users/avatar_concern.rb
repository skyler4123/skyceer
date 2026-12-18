# app/controllers/users/avatar_concern.rb
#
# Users::AvatarConcern — updates the signed-in user's avatar from a multipart
# upload. The photo is stored as the user's first employee record's `avatar`
# StoredFile (slot "avatar" under system/employees/avatar in that employee's
# company; User stores no avatar of its own — see User#avatar_employee).
# Shared by every page that renders the editable avatar() helper.
# Serves Stimulus: avatar_controller (web employee profile, mobile profile)
# Endpoints: PATCH /users/update_avatar (multipart: user[avatar])
# Docs: docs/AVATAR.md, docs/MOBILE.md
module Users::AvatarConcern
  extend ActiveSupport::Concern

  included do
    def update_avatar
      employee = current_user.avatar_employee
      unless employee
        render json: { errors: [ "You need an employee profile to set an avatar." ] },
               status: :unprocessable_content
        return
      end

      uploaded = begin
        params.require(:user).permit(:avatar)[:avatar]
      rescue ActionController::ParameterMissing
        nil
      end
      if uploaded.blank?
        render json: { errors: [ "Avatar is required" ] }, status: :unprocessable_content
        return
      end

      begin
        Storage::AttachService.call(
          owner: employee,
          attachment_name: "avatar",
          files: [ uploaded ],
          replace: true
        )
      rescue ActiveRecord::RecordInvalid => e
        errors = e.record.errors.full_messages
        errors = [ e.message ] if errors.empty?
        render json: { errors: errors }, status: :unprocessable_content
        return
      end

      render json: {
        url: current_user.avatar_url(:profile),
        message: "Avatar updated!"
      }
    end
  end
end
