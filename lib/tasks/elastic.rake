# encoding: utf-8
namespace 'app' do
  task indexing_stats: :environment do
    with_info_from_elastic = true

    all         = DocumentBase.count
    all_version = DocumentVersion.count

    indexed     = DocumentBase.indexed.count
    not_indexed = DocumentBase.not_indexed.count

    puts "All docs: #{all}:   #{indexed} / #{not_indexed}"
    puts "All versions: #{all_version}"

    elastic = Elastic::Elasticsearch.new if with_info_from_elastic

    Library.all.each do|lib|
      all         = lib.documents.count
      not_indexed = lib.documents.processing_finished.not_indexed.count
      indexed = all - not_indexed

      ratio = (all > 0 && indexed != 0) ? (indexed.to_f / all * 100) : 0
      ratio = sprintf('%.1f', ratio)

      index_name = Elastic::Common.index_name lib

      report_line = [
        "#{lib.id})",
        index_name,
        nil,
        nil,
        "#{lib.name}:",
        all,
        'not indexed:',
        not_indexed,
        "(#{ratio}%)"
      ]

      if with_info_from_elastic

        index_exists = elastic.index_exists?(index_name)

        report_line[2] = if index_exists
          'index exists'
        else
          'NO INDEX!!!'
        end

        attachment_initialized = index_exists && elastic.attachment_initialized_for_index_and_type?(index_name, :sophia_document)

        report_line[3] = attachment_initialized ? 'attachments OK' : 'NO attachments'

      end

      puts report_line.compact.join("\t")
    end
  end

  task run_indexing: :environment do
    lib = Library.find(ENV['lib'])

    number = ENV['number']

    fail 'number absent' unless number

    number = number.to_i

    lib.documents.not_indexed.processing_finished.limit(number).pluck(:id).each do |doc_id|
      p doc_id
      DocumentIndexerWorker.perform_async(doc_id)
    end
  end

  task run_indexing_for_all_unindexed: [:environment, :create_elasticsearch_index_for_all_libraries] do
    Elastic::DocumentIndexer.run_indexing_for_all_unindexed_document_and_document_versions do |doc_id|
      p doc_id
    end
  end

  task create_elasticsearch_index_for_all_libraries: :environment do
    Library.all.each { |lib| Elastic::Common.setup_library_indexing(lib) }
  end

  task elastic_seed:  :create_elasticsearch_index_for_all_libraries do
    Library.all.each do |lib|
      lib.documents.not_indexed.pluck(:id).each do |doc_id|
        # p doc_id
        DocumentIndexerWorker.perform_async(doc_id)
      end
    end
  end
end
