# app/controllers/users/avatar_concern.rb
#
# Users::AvatarConcern — updates the signed-in user's avatar from a multipart
# upload. The photo is stored on the user's first employee record (User stores
# no avatar of its own; see User#avatar_employee). Shared by every page that
# renders the editable avatar() helper.
# Serves Stimulus: avatar_controller (web employee profile, mobile profile)
# Endpoints: PATCH /users/update_avatar (multipart: user[avatar_attachment])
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

      uploaded = params.require(:user).permit(:avatar_attachment)[:avatar_attachment]
      errors = avatar_upload_errors(uploaded)
      if errors.any?
        render json: { errors: errors }, status: :unprocessable_content
        return
      end

      employee.avatar_attachment.attach(uploaded)
      if employee.save
        render json: {
          url: current_user.avatar_url(:profile),
          message: "Avatar updated!"
        }
      else
        render json: { errors: employee.errors.full_messages }, status: :unprocessable_content
      end
    end

    private

    def avatar_upload_errors(uploaded)
      return [ "Avatar attachment is required" ] if uploaded.blank?

      errors = []
      if uploaded.size > AVATAR_MAX_FILE_SIZE
        errors << "Avatar attachment is too big (#{AVATAR_MAX_FILE_SIZE / 1.kilobyte}KB)"
      end
      unless AVATAR_ACCEPTABLE_TYPES.include?(uploaded.content_type)
        errors << "Avatar attachment must be a JPEG or PNG"
      end
      errors
    end
  end
end
