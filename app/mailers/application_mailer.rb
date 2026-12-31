class ApplicationMailer < ActionMailer::Base
  default from: "#{SYSTEM_NAME} <#{MAIL_FROM_ADDRESS}>"
  layout "mailer"
end
