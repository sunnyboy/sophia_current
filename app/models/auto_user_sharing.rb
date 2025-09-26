# encoding: utf-8
class AutoUserSharing < ActiveRecord::Base
  attr_accessible :employment_id, :share_to_employment_id

  belongs_to :employment, inverse_of: :auto_user_sharings
  belongs_to :share_to_employment, class_name: 'Employment'
end

# == Schema Information
#
# Table name: auto_user_sharings
#
#  id                     :integer          not null, primary key
#  employment_id          :integer
#  share_to_employment_id :integer
#
