# smtp_settings = {
#   :address              => "smtp.domicilis.sk",
#   :port                 => 587,
#   :user_name            => "sophia@domicilis.sk",
#   :password             => "sophiaPASS1",
#   :authentication       => "plain" ,
#   :enable_starttls_auto => true,
#   :openssl_verify_mode => 'none'
# }


# smtp_settings = {
#   :address              => "smtp.mandrillapp.com",
#   :port                 => 587,
#   :user_name            => "sopira@me.com",
#   :password             => "mnFCHNSPdIbZDTQ-09vaSg",
#   :authentication       => "plain",
#   :enable_starttls_auto => true
# }


# smtp_settings = {
#   :address              => "smtp.elasticemail.com",
#   :port                 => 2525,
#   :user_name            => "yuri.leikind@profy.be",
#   :password             => "bf1edf3b-637e-40d0-a98e-9393659a48a1",
#   :authentication       => "plain",
#   :enable_starttls_auto => true
# }


smtp_settings = {
  address:               "smtp.gmail.com",
  port:                  587,
  domain:                "gmail.com",
  user_name:             "sophiasophia3210@gmail.com",
  password:              "yell0wyell0w",
  authentication:        :plain,
  enable_starttls_auto:  true
}

if Rails.env.production?
  # ActionMailer::Base.default_url_options[:host] = smtp_settings[:domain] = 'coletia.com'
  ActionMailer::Base.default_url_options[:host] = 'coletia.com'
else
  ActionMailer::Base.default_url_options[:host] = "localhost"
  ActionMailer::Base.default_url_options[:port] = "3000"
  # Mail.register_interceptor(DevelopmentMailInterceptor)
end

ActionMailer::Base.smtp_settings = smtp_settings
