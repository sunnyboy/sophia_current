class Elastic::DocumentSearcher
  # not used at the moment
  # Do not delete!
  # class AggregateResult

  #   attr_reader :doc_id, :versions, :names, :latest_version_of_the_document, :latest_version_name

  #   def initialize doc_id
  #     @doc_id = doc_id
  #     @versions = []
  #     @names = []
  #     @latest_version_of_the_document = false
  #   end

  #   def add(version, public_name, _latest_version_of_the_document)

  #     self.versions << version
  #     self.names    << public_name

  #     if ! @latest_version_of_the_document && _latest_version_of_the_document
  #       @latest_version_name = public_name
  #       @latest_version_of_the_document = true
  #     end

  #   end
  # end

  class ResultByVersion
    attr_reader :doc_id, :version, :name, :latest_version_of_the_document

    attr_accessor :doc

    def initialize(doc_id, version, name, latest_version_of_the_document)
      @doc_id = doc_id
      @version = version
      @name = name
      @latest_version_of_the_document = latest_version_of_the_document
    end
  end

  class SearchSource
    def initialize(library, query)
      @elastic = Elastic::Elasticsearch.new
      @fields  = Elastic::DocumentIndexer.searchable_fields
      @idx     = Elastic::Common.index_name(library)
      @query   = query
    end

    FIELDS_TO_RETURN = [:version, :public_name]

    def get(from_index, how_many)
      number_of_results = nil
      raw_results = nil

      benchmark_result = Benchmark.measure {
        number_of_results, raw_results =
          @elastic.search(
            @idx,
            @fields,
            FIELDS_TO_RETURN,
            @query,
            from: from_index,
            size: how_many
          )
      }

      if Rails.env.development?
        puts 'SEARCHING'
        puts benchmark_result
      end

      [number_of_results, raw_results]
    end
  end

  def initialize(library, query, user, can_view_versions, can_view_all_library_docs_even_not_shared)
    @search_source = SearchSource.new(library, query)
    @user = user
    @can_view_versions =  can_view_versions
    @can_view_all_library_docs_even_not_shared = can_view_all_library_docs_even_not_shared
  end

  PAGE_SIZE = 15

  FILTERS_DISABLED = false

  def search(offset: 0)
    source_wrapper = Elastic::SourceWrapper.new(@search_source, offset)

    rpb = Elastic::ResultsPageBuilder.new(PAGE_SIZE, source_wrapper)

    rpb.run do |results|
      filtered_search_results = nil

      benchmark_result = Benchmark.measure {
        unfiltered_search_results = raw_results_to_results(results)

        filtered_search_results = if FILTERS_DISABLED
          unfiltered_search_results
        else
          filterered_for_versions = if @can_view_versions
            remove_version_if_latest_version_present(unfiltered_search_results)
          else
            remove_versions_filter(unfiltered_search_results)
          end

          # if false # @can_view_all_library_docs_even_not_shared
          if @can_view_all_library_docs_even_not_shared
            filterered_for_versions
          else
            remove_nonshared_docs_from_results filterered_for_versions, @user
          end
        end
      }

      if Rails.env.development?
        puts 'filters'
        puts benchmark_result
      end
      loaded_docs = nil

      benchmark_result = Benchmark.measure {
        loaded_docs = load_docs(filtered_search_results)
      }

      if Rails.env.development?
        puts 'loading'
        puts benchmark_result
      end

      loaded_docs
    end

    _new_offset, results = rpb.get

    [_new_offset, results]
  end

  private

  def load_docs(filtered_search_results)
    compacted_filtered_search_results = filtered_search_results.compact

    doc_ids = compacted_filtered_search_results.map(&:doc_id)

    docs_by_id = DocumentBase
      .includes(:category, :projects, :senders, :recipients, :tags, :author)
      .where('documents.id in (?)', doc_ids)
      .index_by(&:id)

    compacted_filtered_search_results.each do |search_result|
      search_result.doc = docs_by_id[search_result.doc_id]
    end

    filtered_search_results.map do |search_result|
      if search_result.nil? || search_result.doc.nil?
        nil
      else
        search_result
      end
    end
  end

  def remove_nonshared_docs_from_results(results, user)
    ids = results.compact.map(&:doc_id)

    ids_of_shared_docs = user.shares.where('shares.document_id in (?)', ids).pluck('document_id').to_set

    results.map do |result|
      if result.nil? || ! ids_of_shared_docs.include?(result.doc_id)
        nil
      else
        result
      end
    end
  end

  def remove_versions_filter(search_results)
    search_results.map do |search_result|
      search_result.latest_version_of_the_document ? search_result : nil
    end
  end

  def remove_version_if_latest_version_present(search_results)
    latest_versions_id_set = search_results.select(&:latest_version_of_the_document).map(&:doc_id).to_set

    search_results.map do |search_result|
      if search_result.nil? ||
          (! search_result.latest_version_of_the_document && latest_versions_id_set.include?(search_result.doc_id))
        nil
      else
        search_result
      end
    end
  end

  def raw_results_to_results(raw_results)
    raw_results.map do |raw_result|
      doc_id, version = Elastic::Common.elastic_id_to_id_and_version(raw_result.id)

      latest_version_of_the_document = raw_result.is_a_version != 1

      ResultByVersion.new(doc_id, version, raw_result.public_name, latest_version_of_the_document)
    end
  end

  # not used at the moment
  # Do not delete!
  # def compact_by_doc_versions raw_results
  #   results = {}

  #   results_list = []

  #   raw_results.each do |raw_result|

  #     doc_id, version = Elastic::Common.elastic_id_to_id_and_version(raw_result.id)

  #     latest_version_of_the_document = raw_result.is_a_version != 1

  #     unless results.has_key?(doc_id)
  #       results[doc_id] = AggregateResult.new(doc_id)
  #       results_list << results[doc_id]
  #     end

  #     results[doc_id].add(version, raw_result.public_name, latest_version_of_the_document)

  #   end

  #   results_list
  # end
end
