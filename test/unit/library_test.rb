require 'test_helper'

class LibraryTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end

# == Schema Information
#
# Table name: libraries
#
#  id                     :integer          not null, primary key
#  code                   :string(255)
#  name                   :string(255)
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  vat                    :string(255)
#  id_number              :string(255)
#  indexing_setup         :datetime
#  global_attribute_scope :boolean
#
