# encoding: utf-8
class DocumentVersion < ActiveRecord::Base
  include DocumentAndDocumentVersionMixin

  attr_accessible :content_type, :created_at, :document_id, :name, :replaced_at, :size, :version, :public_name,
                  :uploaded_to_remote_storage_at, :thumbnail_status, :local_thumbnails, :local_secure_path_prefix

  belongs_to :document_base, foreign_key: 'document_id'

  has_one :file_content, as: :contentable, dependent: :destroy

  def file_paths_for_master_file(relative_application_local_root = nil)
    produce_file_paths_for_master_file(
      relative_application_local_root,
      document_id,
      version,
      name
    )
  end
end

# == Schema Information
#
# Table name: document_versions
#
#  id                            :integer          not null, primary key
#  name                          :string(255)
#  size                          :integer
#  content_type                  :string(255)
#  version                       :integer
#  created_at                    :datetime
#  replaced_at                   :datetime
#  document_id                   :integer
#  uploaded_to_remote_storage_at :datetime
#  thumbnail_status              :string(255)
#  local_thumbnails              :boolean
#  local_secure_path_prefix      :string(255)
#  public_name                   :string(255)
#  imported_at                   :datetime
#  booked                        :boolean
#  dropbox_link                  :string(255)
#  last_indexed_at               :datetime
#  body_of_document_indexed      :boolean
#
