require 'spec_helper'

describe ZipRequestDownloadFile do

  it { should belong_to(:document)}
  it { should belong_to(:zip_request)}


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
