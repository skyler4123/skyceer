class Seed::AttachmentService
  # Attaches demo images from faker/images/randoms. Never generate route URLs
  # here: this runs from boot-time seeding inside config.after_initialize, and
  # Rails draws routes after that hook (production has no lazy route loading).
  #
  # Every attach is verified against storage: a blob row without its object
  # renders as a broken avatar (presigned URL -> NoSuchKey 404) with no error
  # anywhere, so a missing object purges the phantom attachment, retries
  # once with a fresh file, and then raises to fail seeding loudly.
  def self.attach(record:, relation: :image_attachments, number: 2)
    Dir.glob("./faker/images/randoms/*.*").sample(number).each do |path|
      attach_verified(record: record, relation: relation, path: path)
    end
  end

  def self.attach_verified(record:, relation:, path:)
    file_name, file_type = File.basename(path).split(".")
    attempts = 0
    loop do
      attempts += 1
      known_keys = current_attachments(record, relation).map { |attachment| attachment.blob.key }
      file = File.open(path)
      begin
        record.send(relation).attach(io: file, filename: file_name, content_type: "image/#{file_type}")

        new_attachments = current_attachments(record, relation).reject { |attachment| known_keys.include?(attachment.blob.key) }
        # attach defers the storage upload to after_commit inside a
        # transaction, so a missing object here may not be a failed upload
        # yet: force it synchronously from the rewound file, then re-verify.
        new_attachments.each do |attachment|
          next if attachment.blob.service.exist?(attachment.blob.key)

          file.rewind
          attachment.blob.upload(file)
        end
        missing = new_attachments.reject { |attachment| attachment.blob.service.exist?(attachment.blob.key) }
      ensure
        file.close
      end
      break if missing.empty?

      missing_keys = missing.map { |attachment| attachment.blob.key }
      missing.each(&:purge)
      if attempts >= 2
        raise "Seed::AttachmentService: stored object missing after attach " \
              "(record=#{record.class} #{record.id}, relation=#{relation}, keys=#{missing_keys.join(',')}, file=#{path})"
      end
    end
  end

  def self.current_attachments(record, relation)
    proxy = record.send(relation)
    proxy.is_a?(ActiveStorage::Attached::One) ? Array(proxy.attachment) : proxy.to_a
  end

  private_class_method :attach_verified, :current_attachments
end
