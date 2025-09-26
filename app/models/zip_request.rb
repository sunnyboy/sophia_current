# encoding: utf-8
class ZipRequest < ActiveRecord::Base
  acts_as_paranoid

  belongs_to :library
  belongs_to :recipient, class_name: 'User'
  has_many :zip_request_download_files, inverse_of: :zip_request, dependent: :destroy

  serialize :ids

  validates_presence_of :ids
  validates_presence_of :library_id
  validates_presence_of :recipient_id

  cattr_accessor :relative_zip_dir
  self.relative_zip_dir = 'tmp/zips'

  scope :finished, where('finished_at is not null')

  scope :never_downloaded_and_older_than_5_days, lambda {
    now = Time.zone.now.advance(days: -5)
    where(['last_downloaded_at is null and created_at < ?', now]).order('created_at asc')
  }

  scope :ordered_by_download_time, where('last_downloaded_at is not null').order('last_downloaded_at asc')

  before_save :update_hashes

  before_destroy :cleanup!

  def zipfile
    "documents_#{id}.zip"
  end

  def local_zip_path
    File.join(ZipRequest.zip_dir, zipfile)
  end

  def remote_zip_path
    "zips/#{zipfile}"
  end

  class << self
    def total_size
      self.sum(:size)
    end

    def zip_dir
      File.join(Rails.root, relative_zip_dir)
    end

    def get_versions_for_ids(_ids)
      sql = 'select version from documents where id in (' +
            _ids.sort.join(', ') +
            ') order by id;'

      res = connection.execute sql

      [].tap do |versions|
        res.each do |row|
          versions << row[0]
        end
      end
    end

    def hash_string_for_ids_or_versions(numbers)
      hash_string_for_ids_or_versions_unsorted numbers.sort
    end

    def hash_string_for_ids_or_versions_unsorted(numbers)
      Digest::MD5.hexdigest(numbers.join(' '))
    end

    def count_size_of_files(ids)
      bytes = DocumentBase.sum(:size, conditions: ['documents.id in (?)', ids])
    end

    LIMITS_MB = {
      ad_hoc: 100,
      reader: 100,
      editor: 200,
      author: 1024,
      admin:  5 * 1024
    }

    BYTES_IN_MEGABYTE = 1024 * 1024

    LIMITS_BYTES = Hash[LIMITS_MB.map { |k, v| [k, v * BYTES_IN_MEGABYTE] }]

    def allowed_for(user, library, bytes)
      if user.super_admin?
        [true, :super_admin, nil]
      else
        role = user.ad_hoc? ? :ad_hoc : user.role_name_for(library)
        [bytes < LIMITS_BYTES[role], role, LIMITS_MB[role]]
      end
    end

    def save_and_start_processing(recipient, ids, library)
      if (zip_request = ZipRequest.finished.where(ids_hash: hash_string_for_ids_or_versions(ids)).first) &&
         (versions = get_versions_for_ids(ids)) &&
         hash_string_for_ids_or_versions_unsorted(versions) == zip_request.versions_hash

        logger.debug('zip already generated')
        SendZipLinkMailWorker.perform_async(zip_request.id, recipient.id)
      else
        request = ZipRequest.new.tap do |zr|
          zr.recipient = recipient
          zr.ids = ids
          zr.library = library
        end

        request.save!

        ZipInitializeAndPlanDownloadingWorker.perform_async request.id

        request
      end
    end

    def initialize_and_plan_downloading(zip_request_id)
      zip_request = ZipRequest.find(zip_request_id)

      zip_request.ids.each do |doc_id|
        if DocumentBase.exists?(doc_id)
          zip_request.zip_request_download_files.create(document_id: doc_id)
        end
      end

      zip_request.zip_request_download_files.each do |zip_request_download_file|
        ZipDownloadWorker.perform_async zip_request_download_file.id
      end
    end

    def zip_upload_and_notify(zip_request_id)
      require 'zip'

      zip_request = nil

      SemaphorBlock.run_exclusively_for("zip_upload_and_notify_#{zip_request_id}") do
        zip_request = ZipRequest.find(zip_request_id)

        if zip_request.finalizing_started? || !zip_request.all_downloaded? || zip_request.finished?
          return
        end
        zip_request.mark_as_finalizing_started!
      end

      # WORK HERE

      FileHandling::CommonLocalFileOperationsMixin.create_directory_if_needed ZipRequest.zip_dir

      added = {}

      Zip::File.open(zip_request.local_zip_path, Zip::File::CREATE) do |zipfile|
        zip_request.zip_request_download_files.each do |zip_request_download_file|
          filename = File.basename zip_request_download_file.full_path_to_downloaded_file

          if added[filename]
            added[filename] += 1
            filename = "#{added[filename]}_#{filename}"
          else
            added[filename] = 1
          end

          # puts filename
          zipfile.add(filename, zip_request_download_file.full_path_to_downloaded_file)
        end
      end

      # puts 'zipped'

      remote_file_storage = FileHandling::RemoteFileStorage.new
      remote_file_storage.store_to zip_request.local_zip_path, zip_request.remote_zip_path

      send_link_of_zip_to_user(zip_request, zip_request.recipient)

      # WORK HERE

      size_of_zip = File.stat(zip_request.local_zip_path).size
      zip_request.mark_as_finished!(size_of_zip)
    rescue
      zip_request.mark_as_finalizing_not_started! if zip_request
    end

    def send_link_of_zip_to_user(zip_request, user)
      # remote_file_storage = FileHandling::RemoteFileStorage.new
      # url = remote_file_storage.url_for_path(zip_request.remote_zip_path)
      zip_request.email_sent_at = Time.zone.now
      zip_request.save
      UserMailer.zip_generated(user, zip_request.id, zip_request.ids_hash).deliver
    end
  end

  def delete_local_file!
    file = self.local_zip_path
    File.unlink file if File.exist?(file)
  end

  def delete_remote_file!
    FileHandling::RemoteFileStorage.new.delete_by_path self.remote_zip_path
  end

  def cleanup!
    delete_local_file!
    delete_remote_file!
  end

  def all_downloaded?
    zip_request_download_files.count > 0 && zip_request_download_files.not_downloaded.count == 0
  end

  def finished?
    finished_at
  end

  def finalizing_started?
    finalizing_started_at
  end

  def to_be_finalized?
    all_downloaded? && !finalizing_started_at
  end

  def inspect_for_event
    "#{id} (#{ids.size} files)"
  end

  def mark_as_finished!(size_of_zip)
    versions = self.zip_request_download_files
               .map { |zrdf| [zrdf.document_id, zrdf.version] }
               .sort { |a, b| a[0] <=> b[0] }
               .map { |iv| iv[1] }

    self.versions_hash = ZipRequest.hash_string_for_ids_or_versions_unsorted versions
    self.finished_at = Time.zone.now
    self.size        = size_of_zip

    self.zip_request_download_files.delete_all

    save!
  end

  def mark_as_finalizing_started!
    self.finalizing_started_at = Time.zone.now
    save!
  end

  def mark_as_finalizing_not_started!
    self.finalizing_started_at = nil
    save!
  end

  def update_hashes
    self.ids_hash = ZipRequest.hash_string_for_ids_or_versions(self.ids)
  end

  def update_last_downloaded_at
    self.last_downloaded_at = Time.zone.now
    self.save
  end
end

# == Schema Information
#
# Table name: zip_requests
#
#  id                    :integer          not null, primary key
#  library_id            :integer
#  recipient_id          :integer
#  ids                   :text(2147483647)
#  _hash                 :string(255)
#  finalizing_started_at :datetime
#  finished_at           :datetime
#  email_sent_at         :datetime
#  failed                :boolean
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  size                  :integer
#  ids_hash              :string(255)
#  versions_hash         :string(255)
#  last_downloaded_at    :datetime
#  deleted_at            :datetime
#
