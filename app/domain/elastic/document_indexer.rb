class Elastic::DocumentIndexer
  FIELDS = {
    name:                      :string,
    public_name:               :string,
    reference:                 :string,
    booking_reference:         :string,
    time:                      :string,
    total_payment_date_amount: :money,
    total_amount_brutto:       :money,
    total_amount_netto:        :money,
    sophia_attachment:         :attachment
  }

  VERSION_FIELDS = {
    name:                      :string,
    public_name:               :string
  }

  def self.searchable_fields
    @_keys ||= FIELDS.keys
  end

  def self.run_indexing_for_all_unindexed_document_and_document_versions
    Library.all.each do |lib|
      lib.documents.not_indexed.processing_finished.pluck(:id).each do |doc_id|
        yield doc_id if block_given?
        DocumentIndexerWorker.new.perform doc_id
        DocumentVersionIndexerWorker.new.perform doc_id
      end
    end
  end

  def initialize(logging = false)
    @elastic = Elastic::Elasticsearch.new logging
  end

  def index(document, filepath = nil, library = nil)
    library ||= document.library

    doc_id      = get_id(document)
    values_hash = document.is_a?(DocumentVersion) ? form_field_hash_for_version(document) : form_field_hash_for_document(document)
    index       = index_name(library)

    if document.image_content_type? || document.file_paths_for_master_file.image? || document.file_paths_for_master_file.media?
      filepath = nil
    else
      begin
        filepath ||= document.download_to_local_cache_if_not_there
      rescue FileHandling::RemoteFileStorage::RemoteFileStorageNonExistantFile
        puts "FileHandling::RemoteFileStorage::RemoteFileStorageNonExistantFile"
        filepath = nil
      end
    end

    log("indexing -> id: #{get_id(document)}, index: #{index}, filepath: #{filepath}, values: #{values_hash}")

    begin
      @elastic.index_document(doc_id, index, values_hash, filepath)
    rescue
      puts "Oops!!!"
    end

    index_timestamp document, filepath
  end

  def doc_exists_internal?(elastic_id, idx)
    @elastic.get_document(elastic_id, idx)
  rescue Elasticsearch::Transport::Transport::Errors::NotFound
    false
  end

  def doc_exists?(doc, library = nil)
    library ||= doc.library

    doc_id = Elastic::Common.make_id(doc.id, doc.version)

    idx = Elastic::Common.index_name(library)
    doc_exists_internal?(doc_id, idx)
  end

  def remove_index_for_document(document_id, library_id, version)
    idx = index_name(library_id)

    doc_id = Elastic::Common.make_id(document_id, version)

    if doc_exists_internal?(doc_id, idx)
      @elastic.delete_document(doc_id, idx)
    end
  end

  def configure_attachments_for_library(library)
    @elastic.init_attachment_for_index!(index_name(library))
  end

  def remove_index_for_library(library)
    idx = index_name(library)

    if @elastic.list_of_indices.index(idx)
      @elastic.delete_index!(idx)
    end
  end

  protected

  def index_timestamp(document, filepath)
    table = case document
      when DocumentVersion
        'document_versions'
      when DocumentBase
        'documents'
    end

    body_of_document_indexed = filepath ? 1 : 0

    t = Time.zone.now.to_s(:db)

    sql = "update #{table} set last_indexed_at = \"#{t}\", body_of_document_indexed = #{body_of_document_indexed} where id = #{document.id}"

    DocumentBase.connection.execute sql
  end

  def index_name(library)
    Elastic::Common.index_name(library)
  end

  def get_id(doc)
    Elastic::Common.get_id doc
  end

  def form_field_hash_for_document(doc)
    {}.tap do |fields_hash|
      fields_hash['version'] = 0

      FIELDS.each do |field, type|
        if type != :attachment && (val = doc.send(field))
          case type
          when :string
            fields_hash[field] = val
          when :money
            fields_hash[field] = Utilities.as_money(val)
          end
        end
      end
    end
  end

  def form_field_hash_for_version(doc)
    {}.tap do |fields_hash|
      fields_hash['version'] = 1

      VERSION_FIELDS.each do |field, _type|
        fields_hash[field] = doc.send(field)
      end
    end
  end

  def log(message)
    Rails.logger.debug message
    # if Rails.env.development?
    #   puts message
    # end
  end
end
