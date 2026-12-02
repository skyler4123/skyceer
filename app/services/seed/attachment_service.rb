class Seed::AttachmentService
  # Attaches demo images from faker/images/randoms. Never generate route URLs
  # here: this runs from boot-time seeding inside config.after_initialize, and
  # Rails draws routes after that hook (production has no lazy route loading).
  def self.attach(record:, relation: :image_attachments, number: 2)
    (Dir.glob("./faker/images/randoms/*.*").sample(number).map { |dir| File.open(dir) }).each do |file|
      file_name, file_type = file.path.split("/").last.split(".")
      record.send(relation).attach(io: file, filename: file_name, content_type: "image/#{file_type}")
    end
    record.update_avatar if record.respond_to?(:update_avatar)
  end
end
