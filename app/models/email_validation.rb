# encoding: utf-8
module EmailValidation
  def self.validate(email, user)
    if email.blank?
      :invalid
    else
      stripped_email = email.strip.downcase

      if user.email.downcase == stripped_email

        :unchanged

      elsif stripped_email =~ Devise.email_regexp

        if User.where(email: stripped_email).where(['users.id != ?', user.id]).first
          :taken
        else
          :valid
        end

      else
        :invalid
      end
    end
  end
end
