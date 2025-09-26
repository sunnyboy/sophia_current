describe DocumentVersion do
  it { should belong_to(:document_base)}

  it { should have_one(:file_content)}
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
