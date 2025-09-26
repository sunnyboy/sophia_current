# Read about factories at https://github.com/thoughtbot/factory_girl

FactoryGirl.define do

  factory :document_with_remote_thumbnails, class: DocumentFile do
    name "filename_with_remote_thumbnails.png"
    public_name "filename_with_remote_thumbnails.png"
    size 666
    content_type "image/png"
    author_id 1
    library_id 1
  end


  factory :document_with_local_thumbnails, class: DocumentFile do
    name "filename_with_local_thumbnails.png"
    public_name "filename_with_local_thumbnails.png"
    size 666
    content_type "image/png"
    author_id 1
    library_id 1
    local_thumbnails true
    local_secure_path_prefix "12345abc"
  end


  factory :document do
    name "filename.doc"
    public_name "filename.doc"
    size 666
    content_type "application/ms-word"
    author_id 1
    library_id 1
  end

  factory :image_document, class: Document do
    name "filename.png"
    public_name "filename.png"
    size 777
    content_type "image/png"
    author_id 1
    library_id 1
    version 1
    id 1
  end

  factory :image_file, class: DocumentFile do
    name "filename2.png"
    public_name "filename2.png"
    size 777
    content_type "image/png"
    author_id 1
    library_id 1
    version 1
  end

  factory :document_of_a_library2, class: Document do
    name "filename.png"
    public_name "filename.png"
    size 777
    content_type "image/png"
    author_id 147548
    version 1
    id 1454
  end


  factory :document_of_a_library, class: DocumentFile do
    name "some_filename.doc"
    public_name "some_filename.doc"
    size 666
    content_type "application/ms-word"
    author_id 1678
    library_id 1
    association :library, factory: :library_ibm
  end

  factory :document_of_apple, class: DocumentFile do
    name "apple_doc.doc"
    public_name "apple_doc.doc"
    size 666
    content_type "application/ms-word"
    author_id 16782
    library_id 1
    association :library, factory: :library_apple
  end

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
