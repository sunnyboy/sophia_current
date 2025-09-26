# encoding: utf-8
class Email < ActiveRecord::Base
  belongs_to :emailable, polymorphic: true

  validates :email, presence: true, email: true
  validates :emailable_id,   presence: true
  validates :emailable_type, presence: true
end

# == Schema Information
#
# Table name: emails
#
#  id             :integer          not null, primary key
#  email          :string(255)
#  emailable_id   :integer
#  emailable_type :string(255)
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
