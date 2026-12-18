# frozen_string_literal: true

# Folder — Atomic purpose: company-scoped container that groups StoredFiles and
# child folders.
#
# Why it exists: gives uploads a tenant-owned tree for browsing, permissions, and
# import chunk storage; a folder cannot be deleted while it still has contents.
# How it works: self-referential parent/children with same-company, not-self, and
# no-cycle validations. The hidden `system` root + its descendants carry
# system_managed: true (owned by Storage::SystemFolderService), are reserved
# against user folders, and cannot be renamed/reparented/unflagged; `visible`
# is the user-folder scope every browser query uses. before_destroy blocks
# deletion when children or stored_files exist (no dependent: :destroy on
# purpose, so the 422 carries one friendly message).
# Main associations: belongs_to :company (touch), :parent (Folder, optional);
# has_many :children (Folder), :stored_files (no dependent).
class Folder < ApplicationRecord
  attribute :permission_resource_name, :string, default: -> { self.name }

  # --- Enums ---
  enum :lifecycle_status, LIFECYCLE_STATUS, prefix: true
  enum :workflow_status, WORKFLOW_STATUS, prefix: true
  enum :business_type, { general: 0 }, prefix: true

  # --- Associations ---
  belongs_to :company, touch: true
  belongs_to :parent, class_name: "Folder", optional: true, foreign_key: :parent_id, inverse_of: :children
  # NOTE: no dependent option — the before_destroy guard below is the single
  # gate so the 422 carries one friendly message (restrict_with_error would
  # halt first with Rails' generic text and hide it).
  has_many :children, class_name: "Folder", foreign_key: :parent_id, inverse_of: :parent
  has_many :stored_files

  # --- Scopes ---
  # User-facing folders only — hides the system-managed attachment tree.
  scope :visible, -> { where(system_managed: false) }

  # --- Validations ---
  validates :name, presence: true, uniqueness: { scope: [ :company_id, :parent_id ] }, length: { maximum: 255 }
  validate :parent_same_company
  validate :parent_not_self
  validate :parent_not_descendant
  validate :name_not_reserved
  validate :parent_not_system_managed
  validate :system_managed_immutable

  # --- Callbacks ---
  before_destroy :prevent_destroy_if_not_empty

  private

  def name_not_reserved
    return if system_managed?
    return unless parent_id.blank?
    return unless name.to_s.casecmp?(STORAGE_SYSTEM_ROOT_NAME)

    errors.add(:name, "is reserved")
  end

  def parent_not_system_managed
    return if system_managed? || parent.blank?
    return unless parent.system_managed?

    errors.add(:parent, "is not accessible")
  end

  def system_managed_immutable
    return unless persisted? && (system_managed_in_database || system_managed_changed?)

    if name_changed? || parent_id_changed? || system_managed_changed?
      errors.add(:base, "System folder cannot be modified")
    end
  end

  def parent_same_company
    return if parent.blank? || company_id.blank?

    errors.add(:parent, "must belong to the same company") unless parent.company_id == company_id
  end

  def parent_not_self
    return if parent.blank? || id.blank?

    errors.add(:parent, "cannot be itself") if parent_id == id
  end

  def parent_not_descendant
    return if parent.blank? || id.blank?

    ancestor = parent
    while ancestor
      if ancestor.id == id
        errors.add(:parent, "cannot be a descendant (cycle detected)")
        break
      end
      ancestor = ancestor.parent
    end
  end

  def prevent_destroy_if_not_empty
    if children.exists? || stored_files.exists?
      errors.add(:base, "Cannot delete a folder that is not empty. Remove children and files first.")
      throw(:abort)
    end
  end
end
