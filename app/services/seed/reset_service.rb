# Destroys all seeded data before a development/test reseed.
#
# This is the ONLY destructive seeding operation. It is called exclusively by
# Seed::DemoService, which enforces the development/test environment guard.
#
# Why delete_all with referential integrity disabled:
#   1) bypasses Rails callbacks (restrict_with_error, before_destroy guards)
#   2) handles the Discard default_scope (unscoped removes discarded_at filter)
#   3) covers all models automatically — no manual table list to maintain
class Seed::ResetService
  # Tables that survive a reset: schema bookkeeping and the platform System rows
  # (healed by Seed::Global::Seeder afterwards). Active Storage rows are wiped
  # with every other model table; blobs are purged first so no detached storage
  # objects remain on disk/S3.
  SYSTEM_TABLES = %w[
    schema_migrations ar_internal_metadata
    systems
  ].freeze

  def self.call
    Rails.application.eager_load!
    reset_meilisearch_indexes
    purge_active_storage_blobs

    ActiveRecord::Base.connection.disable_referential_integrity do
      ApplicationRecord.descendants.each do |model|
        next if SYSTEM_TABLES.include?(model.table_name)
        next if model == ApplicationRecord || model.abstract_class?

        model.unscoped.delete_all
      end
    end
    true
  end

  # delete_all bypasses AR callbacks, so the gem's auto-remove-from-index never
  # fires — stale docs from the previous seed survive. Drop every Meilisearch
  # index outright, then recreate it empty: the gem's own recreation is a
  # fire-and-forget task (no awaited primary key), which previously left indexes
  # with a null primary key and made every document add fail. An empty recreated
  # index is still "cleared for all"; the gem syncs settings (searchable/
  # filterable) on the next write.
  def self.reset_meilisearch_indexes
    meili_client = Meilisearch::Rails.client
    ApplicationRecord.descendants.select { |model| model.respond_to?(:ms_index_uid) }.each do |model|
      uid = model.ms_index_uid
      meili_client.delete_index(uid).await
      meili_client.create_index(uid, { primary_key: "id" }).await
      model.instance_variable_set(:@ms_indexes, nil) # forget the dropped index so the gem rebuilds it fresh
    rescue StandardError => e
      Rails.logger.warn("[Seed] Meilisearch index delete failed for #{model}: #{e.message}")
    end
  end
  private_class_method :reset_meilisearch_indexes

  # Purges every blob (rows + local/S3 objects) before the delete_all pass
  # removes Active Storage tables, so reseeding leaves no orphan storage objects.
  # Detach attachments first: Blob#purge silently rescues InvalidForeignKey when
  # an attachment still references the blob.
  def self.purge_active_storage_blobs
    ActiveStorage::Attachment.find_each do |attachment|
      attachment.purge
    rescue StandardError => e
      Rails.logger.warn("[Seed] ActiveStorage attachment purge failed for #{attachment.id}: #{e.class}: #{e.message}")
    end
    ActiveStorage::Blob.find_each do |blob|
      blob.purge
    rescue StandardError => e
      Rails.logger.warn("[Seed] ActiveStorage blob purge failed for #{blob.id}: #{e.class}: #{e.message}")
    end
  end
  private_class_method :purge_active_storage_blobs
end
