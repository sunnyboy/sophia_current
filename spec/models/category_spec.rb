require 'spec_helper'

describe Category do
  it { should belong_to(:library)}
end

# == Schema Information
#
# Table name: categories
#
#  id             :integer          not null, primary key
#  name           :string(255)
#  library_id     :integer
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  code           :string(255)
#  description    :string(255)
#  note           :text
#  deleted_at     :datetime
#  document_count :integer          default(0)
#
