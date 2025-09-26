module Elastic::Common
  class << self
    def setup_library_indexing(library)
      Elastic::DocumentIndexer.new.configure_attachments_for_library(library)
      library.indexing_setup = Time.zone.now
      library.save
    end

    def index_name(library)
      library_id = library.is_a?(Library) ? library.id : library

      "library-#{library_id}"
    end

    def elastic_id_to_id_and_version(el_id)
      if el_id =~ /^(\d+)\-(\d+)$/
        [Regexp.last_match(1).to_i, Regexp.last_match(2).to_i]
      else
        [nil, nil]
      end
    end

    def get_id(doc)
      _id = case doc
        when DocumentVersion
          doc.document_id
        when DocumentBase
          doc.id
        else
          raise InvalidArgument.new('doc must be a DocumentBase or a DocumentVersion')
        end
      make_id _id, doc.version
    end

    def make_id(_id, _version)
      "#{_id}-#{_version}"
    end
  end
end
