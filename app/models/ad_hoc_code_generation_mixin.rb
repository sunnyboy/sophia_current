# encoding: utf-8
module AdHocCodeGenerationMixin
  ALLOWED_CHARACTERS = (('A'..'Z').to_a + ('a'..'z').to_a + (0..9).to_a + ['_', '-'])
  ALLOWED_CHARACTERS_LENGTH = ALLOWED_CHARACTERS.length

  def generate_ad_hoc_code
    if ad_hoc
      self.ad_hoc_code = (1..20).collect{
        AdHocCodeGenerationMixin::ALLOWED_CHARACTERS[
          rand(AdHocCodeGenerationMixin::ALLOWED_CHARACTERS_LENGTH)
        ]
      }.join
    end
  end
end
