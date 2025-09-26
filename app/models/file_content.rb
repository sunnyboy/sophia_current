# encoding: utf-8
class FileContent < ActiveRecord::Base
  belongs_to :contentable, polymorphic: true

  acts_as_textile :content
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
