# encoding: utf-8
class DropboxManualImport < ActiveRecord::Base
  attr_accessible :library_id, :state, :user_id, :struct

  belongs_to :library
  belongs_to :user

  # :all_files_number
  # :percentage_complete
  # :downloaded
  # :failed
  # :to_download

  serialize :state
  serialize :struct

  def self.plan(struct, library_id, user_id)
    struct_without_empty_files = struct.reject { |f| f[1] == 0 }

    if struct.size > struct_without_empty_files.size
      return :empty_files
    end

    self.create(library_id: library_id, user_id: user_id, struct: struct_without_empty_files).tap do |import|
      ManualDropboxImportWorker.perform_async import.id
    end
  end

  def download_state
    Downloader::State.from_hash(self.state)
  end

  def total_files_number
    struct.size
  end

  def if_download_state_present?
    if self.state
      yield download_state
    end
  end

  def percentage_complete
    if_download_state_present? do |_download_state|
      return _download_state.percentage_complete
    end

    0
  end

  def finished?
    percentage_complete == 100
  end
end

# == Schema Information
#
# Table name: dropbox_manual_imports
#
#  id         :integer          not null, primary key
#  user_id    :integer
#  state      :text
#  struct     :text(2147483647)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
