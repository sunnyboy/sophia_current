# encoding: utf-8
# for rake tasks, admin purposes

require 'sophia_import.rb'

class ImportFilesWithMetadataIntoLibraryWorker
  include Sidekiq::Worker

  sidekiq_options retry: 1, queue: :sophia_default

  def perform(user_id, library_id, directory, _id, doc_date, delivery_date, contact_from, contact_to, project, category_id, amount_src, currency, netto_src, vat_src, db_link)
    find_contact = lambda do |legacy_id|
      if legacy_id =~ /^SUBJ_NOT-SET/ || legacy_id.blank?
        nil
      else
        id = legacy_id.sub(/^SUBJ0*/, '')
        Contact.where(legacy_id: id).first
      end
    end

    find_project = lambda do |legacy_id|
      if legacy_id =~ /^PROJ_NOT-SET/ || legacy_id.blank? || legacy_id == 'NOT-SET'
        nil
      else
        id = legacy_id.sub(/^PROJ0*/, '')
        Project.where(legacy_id: id).first

      end
    end

    possible_vats = [0, 3, 4, 7, 12, 16, 17, 18, 19, 20, 22]

    find_closest_vat = lambda do |value|
      possible_vats[
        possible_vats.map { |possible_vat| (possible_vat - value).abs }
        .each_with_index.to_a.min_by { |v, _| v }[1]
      ]
    end

    normalize_amounts = lambda do |amount_src_, netto_src_, vat_src_|
      amount_normalized, netto_normalized, vat_normalized = [amount_src_, netto_src_, vat_src_].map do|v|
        if v.blank?
          nil
        else
          v.sub(',', '.').to_f
        end
      end

      if vat_src_.blank?
        [amount_normalized, netto_normalized, vat_normalized]
      else

        if amount_src_.blank? || netto_src_.blank? # bad, we don't have enough data to calculate VAT as %
          [amount_normalized, netto_normalized, nil]

        else

          vat_percentage = vat_normalized / netto_normalized * 100

          vat_percentage = find_closest_vat.(vat_percentage)
          [amount_normalized, netto_normalized, vat_percentage]

        end
      end
    end

    user    = User.find user_id
    library = Library.find library_id

    doc_date =  doc_date.blank? ? nil : Date.parse(doc_date)
    delivery_date =  delivery_date.blank? ? nil : Date.parse(delivery_date)

    from = find_contact.(contact_from)
    to   = find_contact.(contact_to)

    proj = find_project.(project)

    amount, netto, vat = normalize_amounts.(amount_src, netto_src, vat_src)

    filename = File.basename db_link

    fullpath = File.join(directory, filename)

    filename_to_use, io, content_type = if File.exist?(fullpath)
      [filename, File.new(fullpath), SophiaImport.guess_content_type(filename)]
    else
      [filename.sub(/\..*$/, ''), File.new(File.join(directory, 'empty.txt')), 'unknown']
    end

    fail filename if content_type.blank?

    DocumentFile.create_from_tempfile(
      filename_to_use,
      io,
      content_type,
      library,
      user
    ) do |doc|
      doc.document_date = doc_date
      doc.delivery_date = delivery_date
      doc.currency      = currency.upcase unless currency.blank?

      doc.set_projects([proj]) unless proj.nil?
      doc.set_senders([from])  unless from.nil?
      doc.set_recipients([to]) unless to.nil?

      doc.public_name = doc.public_name.sub(/(DOK\d+)_[^.]+./) { Regexp.last_match(1) }

      doc.dropbox_link = db_link

      if category_id
        doc.category = Category.find(category_id)
      end

      if  amount || netto || vat
        doc.document_amounts.create(
          amount: amount,
          netto:  netto,
          vat:    vat
        )
        doc.total_amount_brutto = amount
        doc.total_amount_netto  = netto
      end

      doc.save
    end
  end
end
