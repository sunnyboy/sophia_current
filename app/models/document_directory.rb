# encoding: utf-8
class DocumentDirectory < DocumentFile
end

# == Schema Information
#
# Table name: documents
#
#  id                                :integer          not null, primary key
#  name                              :string(255)
#  size                              :integer
#  content_type                      :string(255)
#  author_id                         :integer
#  library_id                        :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  category_id                       :integer
#  document_date                     :date
#  version                           :integer
#  type                              :string(255)
#  public                            :boolean          default(TRUE)
#  currency                          :string(255)
#  public_name                       :string(255)
#  uploaded_to_remote_storage_at     :datetime
#  thumbnail_status                  :string(255)
#  time_hours                        :integer
#  time_minutes                      :integer
#  delivery_date                     :date
#  reference                         :string(255)
#  booking_reference                 :string(255)
#  local_thumbnails                  :boolean
#  local_secure_path_prefix          :string(255)
#  imported_at                       :datetime
#  booked                            :boolean
#  dropbox_link                      :string(255)
#  total_payment_date_amount         :decimal(10, 2)
#  total_amount_brutto               :decimal(10, 2)
#  total_amount_netto                :decimal(10, 2)
#  secret_access_code                :string(255)
#  paid                              :integer
#  filled                            :integer
#  last_indexed_at                   :datetime
#  processing_finished_at            :datetime
#  body_of_document_indexed          :boolean
#  bookable                          :boolean
#  explicit_deletion_request_present :boolean
#  move_deletion_request_present     :boolean
#
