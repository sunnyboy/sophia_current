# example: http://localhost:9200/library-1/sophia_document/1041-1

class Elastic::Elasticsearch
  SearchResult = Struct.new(:id, :score, :public_name, :is_a_version)

  def initialize(log = false)
    @client = Elasticsearch::Client.new log: log
  end

  TYPES = {
    sophia_document:         'sophia_document'
    # sophia_document_version: 'sophia_document_version'
  }

  ATTACHMENT_KEY = 'sophia_attachment'

  def health
    @client.cluster.state
  end

  # a list of all indexes
  def list_of_indices
    state['metadata']['indices'].keys
  end

  def index_exists?(idx)
    list_of_indices.index idx
  end

  # a hash
  def types_by_indices
    with_cached do
      list = list_of_indices.map do |idx|
        # Hash[ idx, mapping_for_index(idx).keys  ]
        [idx, mapping_for_index(idx).keys]
      end

      Hash[list]
    end
  end

  # {"library-1"=>{"sophia_document"=>{"properties"=>{"total_payment_date_amount"=>{"type"=>"string"},
  # "total_amount_brutto"=>{"type"=>"string"}, "total_amount_netto"=>{"type"=>"string"},
  # "booking_reference"=>{"type"=>"string"}, "sophia_attachment"=>{"type"=>"string"}, "name"=>{"type"=>"string"},
  # "public_name"=>{"type"=>"string"}, "reference"=>{"type"=>"string"}, "version"=>{"type"=>"long"}}}}}
  def mappings
    with_cached do
      res = list_of_indices.map do |idx|
        [idx, mapping_for_index(idx)]
      end

      Hash[res]
    end
  end

  # {"ind2"=>6, "ind1"=>6}
  def document_counts_by_indices
    Hash[list_of_indices.map do |idx|
      resp = @client.cat.count index: idx
      resp =~ /^\d+\s+\d\d:\d\d:\d\d\s+(\d+)/
      [idx, Regexp.last_match(1).to_i]
    end]
  end

  # Delete one index
  def delete_index!(index)
    @client.indices.delete index: index
  end

  # Delete all indexes
  def delete_all_indices!
    list_of_indices.each{|idx| delete_index!(idx)}
  end

  # init attachments for all types in one index
  def init_attachment_for_index!(idx)
    with_cached do
      TYPES.keys.each{|type| init_attachment_for_index_and_table!(idx, type) }
    end
  end

  # init attachments for all indexes
  def init_attachment_for_all_indices
    with_cached do
      list_of_indices.each{|idx| init_attachment_for_index!(idx)}
    end
  end

  # boolean: whether the attachment mapping has been initialized
  def attachment_initialized_for_index_and_type?(idx, type)
    validate_type type

    mapping = mapping_for_index(idx)

    mapping[TYPES[type]] &&
      mapping[TYPES[type]]['properties'] &&
      mapping[TYPES[type]]['properties'].key?(ATTACHMENT_KEY)
  end

  def index_document(id, idx, fields_values_hash, filepath = nil)
    if filepath
      content = File.open(filepath).read
      content_base_64 = Base64.encode64(content)
      fields_values_hash[ATTACHMENT_KEY] = content_base_64
    end

    @client.index(
      index: idx,
      type:  TYPES[:sophia_document],
      id:    id,
      body:  fields_values_hash
    )
  end

  # def search_files(idx, words)
  #   extract_ids @client.search(index: idx, body: { query: { match: { ATTACHMENT_KEY => words} } })
  # end

  def search(idx, fields_to_search, fields_to_return, query, size: 20, from: 0)
    results = @client.search(
      index: idx,
      fields: fields_to_return,
      body: {
        from:  from,
        size:  size,

        # query: {
        #   multi_match: {
        #     "query"  => query,
        #     "fields" => fields_to_search
        #   }
        # }

        query: { # with boolean expressions
          query_string: {
            'query'  => query,
            'fields' => fields_to_search
          }
        }

      }
    )

    [extract_total_number_of_results(results), extract_ids(results)]
  end

  def get_all_ids(idx)
    res = @client.search(index: idx, type: TYPES[:sophia_document], body: { query: { match_all: { } } })
    extract_ids(res).map(&:id)
  end

  def get_document(id, idx)
    @client.get index: idx, type: TYPES[:sophia_document], id: id
  end

  def delete_document(id, idx)
    @client.delete index: idx, type: TYPES[:sophia_document], id: id
  end

  protected

  def validate_type(type)
    unless TYPES.keys.index(type)
      raise ArgumentError.new("invalid type #{type.inspect}")
    end
  end

  def state
    if @_cache
      @_state ||= get_state
    else
      get_state
    end
  end

  def get_state
    @client.cluster.state
  end

  def with_cached
    @_cache = true
    res = yield
    @_cache = false
    res
  end

  def mapping_for_index(idx)
    state['metadata']['indices'][idx]['mappings']
  end

  def extract_ids(res)
    res['hits']['hits'].map do |hit|
      name = if hit['fields'] && hit['fields']['public_name']
        hit['fields']['public_name'][0]
      end

      version = if hit['fields'] && hit['fields']['version']
        hit['fields']['version'][0]
      end

      SearchResult.new(hit['_id'], hit['_score'].to_f, name, version)
    end
  end

  def extract_total_number_of_results(res)
    res['hits']['total']
  end

  # https://github.com/elasticsearch/elasticsearch-mapper-attachments/tree/es-1.3
  # DO THIS ONLY ONCE FOR ONE INDEX/TYPE!
  def init_attachment_for_index_and_table!(idx, type)
    existed_before = if index_exists? idx
      true
    else
      index_document(1, idx, 'dummy' => 'dummy')
      false
    end

    if ! existed_before || ! attachment_initialized_for_index_and_type?(idx, type)
      @client.indices.put_mapping index: idx, type: type, body: {
        type => {
          properties: {
            ATTACHMENT_KEY => { type: 'attachment' }
          }
        }
      }
    end

    if ! existed_before
      delete_document(1, idx)
    end
  end
end
