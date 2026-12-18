class Seed::UserService
  def self.new(
    parent_user: nil,
    email: "user_#{SecureRandom.hex}@gmail.com",
    password: SYSTEM_STAFF_INITIAL_PASSWORD,
    password_confirmation: SYSTEM_STAFF_INITIAL_PASSWORD,
    verified: true,
    system_role:,
    index: nil
  )
    email ||= "#{email}#{index}@example.com"
    User.new(
      parent_user: parent_user,
      email: email,
      password: password,
      password_confirmation: password_confirmation,
      system_role: system_role,
      verified: verified
    )
  end

  def self.create(...)
    user = new(...)
    user.save!
    user
  end
end
