# encoding: utf-8
class ZipRequestDownloadFile < ActiveRecord::Base
  belongs_to :document, class_name: 'DocumentBase', foreign_key: 'document_id'
  belongs_to :zip_request, inverse_of: :zip_request_download_files

  validates_presence_of :document_id
  validates_presence_of :zip_request_id

  scope :downloaded,     where('zip_request_download_files.finished_at is not null')
  scope :not_downloaded, where('zip_request_download_files.finished_at is null')

  class << self
    def download(id)
      zip_request_download_file = self.find(id, include: :document)
      doc = zip_request_download_file.document

      path_to_file = doc.download_to_zip_cache_if_not_there

      zip_request_download_file.mark_as_finished!(path_to_file, doc.version)

      zip_request = zip_request_download_file.zip_request

      SemaphorBlock.run_exclusively_for("planning_zip_upload_worker_#{zip_request.id}") do
        if zip_request.zip_request_download_files.not_downloaded.count == 0 && !zip_request.finalizing_started_at
          ZipUploadAndNotifyWorker.perform_async zip_request.id
        end
      end
    end
  end

  def mark_as_finished!(downloaded_file, file_version)
    self.full_path_to_downloaded_file = downloaded_file
    self.finished_at = Time.zone.now
    self.version = file_version
    save!
  end
end

# == Schema Information
#
# Table name: zip_request_download_files
#
#  id                           :integer          not null, primary key
#  zip_request_id               :integer
#  document_id                  :integer
#  finished_at                  :datetime
#  full_path_to_downloaded_file :string(255)
#  version                      :integer
#
