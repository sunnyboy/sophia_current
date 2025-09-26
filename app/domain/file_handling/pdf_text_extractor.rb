# extracts text from PDFs

module FileHandling::PdfTextExtractor
  def self.extract(doc)
    if doc.file_paths_for_master_file.pdf?
      filepath = doc.file_paths_for_master_file_in_local_file_cache.full_absolute_path
      fc = FileContent.new
      out = `pdftotext "#{filepath}"  -`
      out.force_encoding(Encoding::BINARY)
      unless out.blank?
        fc.content = out
        fc.contentable = doc
        fc.save
      end
    end
  rescue ActiveRecord::StatementInvalid
    Rails.logger.error "Error saving file contents for file #{doc.file_paths_for_master_file.full_absolute_path}"
  end
end
