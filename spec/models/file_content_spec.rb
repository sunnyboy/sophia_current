require 'spec_helper'

describe FileContent do
    it { should belong_to(:contentable)}
end

# == Schema Information
#
# Table name: file_contents
#
#  id               :integer          not null, primary key
#  content          :binary(16777215)
#  contentable_id   :integer
#  contentable_type :string(255)
#

