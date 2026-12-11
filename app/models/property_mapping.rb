# frozen_string_literal: true

# PropertyMapping — Atomic purpose: per-category schema definition for dynamic
# property slots (property_string_1, property_integer_1, ...).
#
# Why it exists: Skyceer stores category-specific fields in a fixed set of typed
# property columns instead of adding database columns; this record defines which
# slots exist and their display names/types.
# How it works: belongs to company/category; the metadata shape documented below
# is validated by the model and consumed by CategoryConcern and
# PropertyMappingConcern. Categories create a default mapping on create.
# Main associations: belongs_to :company (touch), :category (required); has_many
# :table_configs (dependent: :destroy) and resource records such as products,
# services, orders, and employees that belong to :property_mapping (restricted
# while present).

# PropertyMapping configuration for the "invoices" resource (e.g., Category: "B2C Retail Invoice")
# [
#   {
#     "key" => "property_string_1",
#     "name" => "payment_method",
#     "type" => "string"
#   },
#   {
#     "key" => "property_integer_1",
#     "name" => "total_items_quantity",
#     "type" => "integer"
#   },
#   {
#     "key" => "property_decimal_1",
#     "name" => "vat_amount_vnd",
#     "type" => "decimal"
#   },
#   {
#     "key" => "property_boolean_1",
#     "name" => "is_e_invoice_sent",
#     "type" => "boolean"
#   },
#   {
#     "key" => "property_string_2",
#     "name" => "bank_account",
#     "type" => "string",
#     "personal_data_class" => "sensitive",
#     "purpose" => "Payroll payout"
#   }
# ]
#
# === Per-Config Object Schema
#
# Each element in the array must be a Hash with these keys:
#
#   key:        String  — The resource column this config describes
#                        (e.g. "property_string_1"). Required.
#   name:       String  — Human-readable display name. Required.
#   type:       String  — One of: string, integer, decimal, boolean,
#                        datetime. Derivable from the key prefix.
#
# Values are validated against the real database column limits by
# PropertySlotValidationConcern. Users cannot define custom validations.
class PropertyMapping < ApplicationRecord
  include CategoryConcern

  # Allowed metadata keys per property type in metadata["properties"].
  # personal_data_class/purpose are PDP labelling (docs/PERSONAL_DATA_PROTECTION.md):
  # none/basic/sensitive + why the field is collected. Unlabeled entries default
  # to none on every resource (owner decision, 2026-12-11): the tenant labels
  # sensitive fields explicitly; see effective_personal_data_class.
  SUPPORTED_KEYS = {
    property_string:  %w[input_type placeholder suffix prefix default personal_data_class purpose].freeze,
    property_integer: %w[input_type placeholder suffix prefix default min max options personal_data_class purpose].freeze,
    property_decimal: %w[input_type placeholder suffix prefix default currency precision personal_data_class purpose].freeze,
    property_boolean: %w[input_type placeholder suffix prefix default true_label false_label personal_data_class purpose].freeze,
    property_datetime: %w[input_type placeholder suffix prefix default format timezone personal_data_class purpose].freeze
  }.freeze

  PERSONAL_DATA_CLASSES = %w[none basic sensitive].freeze
  PERSON_RESOURCE_NAMES = %w[employees customers employee_profiles employee_subprofiles customer_profiles customer_subprofiles users].freeze
  # Person resource => searchable model class name, for reindexing records when
  # a field's sensitive label changes (PDP: a newly-sensitive value must leave
  # the Meilisearch index; a newly-none/basic value must re-enter it).
  PERSON_SEARCH_MODELS = {
    "employees" => "Employee",
    "customers" => "Customer",
    "employee_profiles" => "EmployeeProfile",
    "employee_subprofiles" => "EmployeeSubprofile",
    "customer_profiles" => "CustomerProfile",
    "customer_subprofiles" => "CustomerSubprofile"
  }.freeze

  # Allowed input_type values per property type.
  VALID_INPUT_TYPES = {
    property_string:  %w[text].freeze,
    property_integer: %w[select progress_bar slider star].freeze,
    property_decimal: %w[currency number percentage].freeze,
    property_boolean: %w[toggle].freeze,
    property_datetime: nil
  }.freeze

  store_accessor :metadata, :properties
  attribute :permission_resource_name, :string, default: -> { self.name }

  belongs_to :company, touch: true
  belongs_to :category

  has_many :table_configs, dependent: :destroy
  has_many :brands, dependent: :restrict_with_error
  has_many :branches, dependent: :restrict_with_error
  has_many :carts, dependent: :restrict_with_error
  has_many :cart_groups, dependent: :restrict_with_error
  has_many :customers, dependent: :restrict_with_error
  has_many :customer_groups, dependent: :restrict_with_error
  has_many :departments, dependent: :restrict_with_error
  has_many :documents, dependent: :restrict_with_error
  has_many :employees, dependent: :restrict_with_error
  has_many :employee_groups, dependent: :restrict_with_error
  has_many :events, dependent: :restrict_with_error
  has_many :event_groups, dependent: :restrict_with_error
  has_many :facilities, dependent: :restrict_with_error
  has_many :facility_groups, dependent: :restrict_with_error
  has_many :invoices, dependent: :restrict_with_error
  has_many :memberships, dependent: :restrict_with_error
  has_many :orders, dependent: :restrict_with_error
  has_many :order_groups, dependent: :restrict_with_error
  has_many :payments, dependent: :restrict_with_error
  has_many :products, dependent: :restrict_with_error
  has_many :product_groups, dependent: :restrict_with_error
  has_many :projects, dependent: :restrict_with_error
  has_many :project_groups, dependent: :restrict_with_error
  has_many :services, dependent: :restrict_with_error
  has_many :service_groups, dependent: :restrict_with_error
  has_many :stocks, dependent: :restrict_with_error
  has_many :stock_exports, dependent: :restrict_with_error
  has_many :stock_imports, dependent: :restrict_with_error
  has_many :stock_transfers, dependent: :restrict_with_error
  has_many :tasks, dependent: :restrict_with_error
  has_many :task_groups, dependent: :restrict_with_error
  has_many :warehouses, dependent: :restrict_with_error

  # --- Validations ---
  validate :validate_property_metadata
  validate :must_have_table_config

  after_create :create_default_table_config
  after_update :sync_table_configs, if: :saved_change_to_metadata?
  after_update :enqueue_person_reindex_on_sensitive_change, if: :saved_change_to_metadata?

  def default_table_config
    table_configs.first
  end

  def effective_resource_name
    resource_name.presence || category&.resource_name
  end

  def personal_resource?
    PERSON_RESOURCE_NAMES.include?(effective_resource_name.to_s)
  end

  # Declared class wins; unlabeled entries default to none on every resource.
  # Owner decision 2026-12-11 (PDP): most dynamic data is not sensitive, so the
  # pre-PDP behaviour (shown/searchable) is the default; the tenant labels
  # sensitive fields explicitly and the editor/forms carry notices saying so.
  def effective_personal_data_class(entry)
    declared = entry["personal_data_class"].to_s
    return declared if PERSONAL_DATA_CLASSES.include?(declared)

    "none"
  end

  def property_entry_for(key)
    (properties || []).find { |entry| entry["key"].to_s == key.to_s }
  end

  def sensitive_property_keys
    sensitive_keys_for(properties)
  end

  def sensitive_keys_for(props)
    (props || []).select { |entry| effective_personal_data_class(entry) == "sensitive" }.map { |entry| entry["key"] }
  end

  def sync_table_configs
    props = self.properties || []
    pm_property_keys = props.select { |pm| pm["key"].to_s.start_with?("property_") }
    pm_keys = pm_property_keys.map { |pm| pm["key"] }
    extra_columns = (metadata || {})["extra_columns"]
    extras_by_key = (extra_columns.is_a?(Array) ? extra_columns : []).index_by { |entry| entry["key"] }

    table_configs.reset.each do |tc|
      columns = (tc.columns || []).dup
      changed = false

      original_size = columns.size
      columns.reject! { |col| col["key"].to_s.start_with?("property_") && !pm_keys.include?(col["key"]) }
      changed ||= columns.size != original_size

      columns.each do |col|
        key = col["key"].to_s
        entry =
          if key.start_with?("property_")
            pm_property_keys.find { |pm| pm["key"] == key }
          elsif key.start_with?("extra_")
            extras_by_key[key]
          end

        next unless entry

        if key.start_with?("property_") && effective_personal_data_class(entry) == "sensitive" && col["visible"] != false
          col["visible"] = false
          changed = true
        end

        next if entry["name"].blank? || entry["name"] == col["name"]

        col["name"] = entry["name"]
        changed = true
      end

      pm_keys.each do |key|
        next if columns.any? { |c| c["key"] == key }
        pm_entry = pm_property_keys.find { |pm| pm["key"] == key }
        columns << {
          "key" => key,
          "name" => pm_entry["name"],
          "visible" => effective_personal_data_class(pm_entry) != "sensitive"
        }
        changed = true
      end

      if changed
        tc.update!(columns: columns)
      end
    end
  end

  private

  def create_default_table_config
    table_configs.create!(company: company, category: category)
  end

  # PDP: when a field's sensitive label flips, existing records keep their old
  # indexed document until reindexed (sensitive values must leave the index,
  # newly-non-sensitive values must re-enter it). Enqueue a reindex for every
  # person record bound to this mapping (or in its category, defensively).
  def enqueue_person_reindex_on_sensitive_change
    return unless personal_resource?

    before_keys = sensitive_keys_for(metadata_before_last_save&.dig("properties")).sort
    return if before_keys == sensitive_property_keys.sort

    model_name = PERSON_SEARCH_MODELS[effective_resource_name.to_s]
    klass = model_name&.safe_constantize
    return unless klass

    scope = klass.where(property_mapping_id: id)
    if klass.column_names.include?("category_id") && category_id.present?
      scope = scope.or(klass.where(category_id: category_id))
    end
    scope.find_each do |record|
      MeilisearchIndexJob.perform_later(klass.name, record.id, false)
    end
  end

  def must_have_table_config
    return unless persisted?
    return if table_configs.any?

    errors.add(:base, "must have at least one table config")
  end

  def validate_property_metadata
    props = self.properties || []
    unless props.is_a?(Array)
      errors.add(:metadata, "properties must be an array")
      return
    end

    props.each_with_index do |entry, idx|
      unless entry.is_a?(Hash)
        errors.add(:metadata, "properties element #{idx} must be a hash")
        next
      end

      key = entry["key"]
      if key.blank?
        errors.add(:metadata, "properties element #{idx}: key is required")
        next
      end

      name = entry["name"]
      if name.blank?
        errors.add(:metadata, "properties element #{idx}: name is required")
      end

      prefix = key.to_s.sub(/_\d+\z/, "").to_sym
      supported = SUPPORTED_KEYS[prefix]

      if supported
        unexpected = entry.keys - supported - %w[key type name]
        if unexpected.any?
          errors.add(:metadata, "properties element #{idx}: unsupported keys #{unexpected.join(", ")} for #{key}. Supported: #{supported.join(", ")}")
        end
      end

      classification = entry["personal_data_class"]
      if classification.present? && !PERSONAL_DATA_CLASSES.include?(classification.to_s)
        errors.add(:metadata, "properties element #{idx}: personal_data_class must be one of: #{PERSONAL_DATA_CLASSES.join(", ")}")
      end
      if entry["purpose"].to_s.length > 140
        errors.add(:metadata, "properties element #{idx}: purpose is too long (maximum 140 characters)")
      end

      input_type = entry["input_type"]
      next if input_type.blank?

      valid_types = VALID_INPUT_TYPES[prefix]
      if valid_types && !valid_types.include?(input_type)
        errors.add(:metadata, "properties element #{idx}: input_type must be one of: #{valid_types.join(", ")}")
        next
      end

      validate_enum_options(entry, idx, errors) if input_type == "select"
    end
  end

  def validate_enum_options(entry, idx, errors)
    options = entry["options"]

    unless options.is_a?(Array) && options.any?
      errors.add(:metadata, "properties element #{idx}: options must be a non-empty array of objects with value and label keys")
      return
    end

    unless options.all? { |option| option.is_a?(Hash) && option.key?("value") && option.key?("label") }
      errors.add(:metadata, "properties element #{idx}: options must be an array of objects with value and label keys")
      return
    end

    values = options.map { |option| option["value"] }
    unless values.all? { |value| value.is_a?(Integer) }
      errors.add(:metadata, "properties element #{idx}: option values must be whole numbers")
    end

    if values.uniq.length != values.length
      errors.add(:metadata, "properties element #{idx}: option values must be unique")
    end

    if options.any? { |option| option["label"].blank? }
      errors.add(:metadata, "properties element #{idx}: option labels are required")
    end

    default = entry["default"]
    return if default.blank?

    unless values.include?(default)
      errors.add(:metadata, "properties element #{idx}: default must be one of the option values")
    end
  end
end
