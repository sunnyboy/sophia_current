require 'spec_helper'

describe Contact do
  it { should belong_to(:library)}
end

# == Schema Information
#
# Table name: contacts
#
#  id                        :integer          not null, primary key
#  first_name                :string(255)
#  last_name                 :string(255)
#  middle_name               :string(255)
#  library_id                :integer
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  name                      :string(255)
#  title                     :string(255)
#  note                      :text
#  thumbnail_key             :string(255)
#  deleted_at                :datetime
#  company_name              :string(255)
#  legacy_id                 :string(255)
#  document_senders_count    :integer          default(0)
#  document_recipients_count :integer          default(0)
#
