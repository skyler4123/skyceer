# frozen_string_literal: true

# AvatarConcern — Atomic purpose: shared avatar StoredFile slot, variants, and
# URL helper for user-like records (currently Employee; User delegates here).
#
# Why it exists: avatar handling is identical across user-like models (one
# photo, multiple image variants, placeholder default, JPEG/PNG 500KB limit),
# so the behavior lives here.
# How it works: `has_stored_file :avatar` stores one StoredFile in the hidden
# `system/<table>/avatar` folder (StoredFile declares the :mini/:medium/
# :profile/:card/:full variants). The validation checks the StoredFile's
# effective MIME/size so Storage::AttachService rejects bad uploads at the
# owner layer. #avatar_url(variant) maps UI variant names to StoredFile
# variants, falling back to the original blob then the placeholder.
# Main associations: adds has_one :avatar (StoredFile) to includers.
module AvatarConcern
  extend ActiveSupport::Concern

  AVATAR_VARIANT_MAP = {
    thumb: :mini,
    medium: :medium,
    profile: :profile,
    card: :card,
    full: :full,
    display: :display
  }.freeze

  included do
    include HasStoredFilesConcern

    has_stored_file :avatar

    validate :acceptable_avatar

    def acceptable_avatar
      return if avatar.blank?

      if avatar.effective_byte_size.to_i > AVATAR_MAX_FILE_SIZE
        errors.add(:avatar, "is too big (#{AVATAR_MAX_FILE_SIZE / 1.kilobyte}KB)")
      end

      unless AVATAR_ACCEPTABLE_TYPES.include?(avatar.effective_content_type)
        errors.add(:avatar, "must be a JPEG or PNG")
      end
    end

    def avatar_url(variant = :profile)
      return default_avatar_path unless avatar.present?

      mapped = AVATAR_VARIANT_MAP.fetch(variant.to_sym, variant.to_sym)
      avatar.variant_url(mapped) || avatar.download_url || default_avatar_path
    end

    private

    def default_avatar_path
      # You could return a specific placeholder based on the class name
      # e.g., "placeholders/company.png" vs "placeholders/user.png"
      "/placeholders/default.png"
    end
  end
end
