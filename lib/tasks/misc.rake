# encoding: utf-8
namespace 'app' do

  task recalculate_document_counts: :environment do
    Project.find_each(&:recalculate_document_count)
    Contact.find_each(&:recalculate_document_count)
    Category.find_each(&:recalculate_document_count)
  end

  task restore_sro: :environment do
    require './sro.rb'

    global_sro = Contact.find 7116

    $saved.each do |action, doc_id, contacts|
      # doc = DocumentBase.where(id: doc_id).first
      # p doc.id
      # p doc.send(action).to_a.map(&:name)
      # next
      # p doc_id
      # p DocumentBase.where(id: doc_id).first
      if doc = DocumentBase.where(id: doc_id).first

        contacts_to_add = contacts.map do |contact_id_to_add, contact_name_to_add|
          if contact_name_to_add == 'DOMICILIS, s.r.o.'
            global_sro
          else
            Contact.where(id: contact_id_to_add).first
          end
        end.flatten

        if action == 'senders'
          doc.set_senders(contacts_to_add)
        else
          doc.set_recipients(contacts_to_add)
        end

        p doc.send(action).to_a.map{|c| "#{c.name} #{c.library_id}"}
      end

    end
  end

  task fix_sro: :environment do
    sro = Contact.find 2128

    p 'senders'

    sro.docs_with_senders.each do |doc|

      # p doc.senders.reject{|c| c == sro}.map{|c| "#{c.id} #{c.name}"}
      p ['senders', doc.id.to_s,  doc.senders.map{|c| [c.id, c.name] } ]
    end

    p 'recipients'

    sro.docs_with_recipients.each do |doc|

      p ['recipients', doc.id.to_s, doc.recipients.map{|c| [c.id, c.name] } ]

    end
  end

  def merge_two_contacts(contact_to_be_deleted_id, contact_to_be_retained_id)

    contact_to_be_deleted =  Contact.find contact_to_be_deleted_id
    contact_to_be_retained = Contact.find contact_to_be_retained_id

    log = ->(m){
      # f.puts m
      # puts m
    }

    contact_to_be_deleted.docs_with_senders.each do |doc|
      log.("  doc #{doc.id} #{doc.name}")
      if doc.senders.include?(contact_to_be_retained)
        log.("  already there")
      else
        log.("  adding")
        doc.senders << contact_to_be_retained
      end
    end

    contact_to_be_deleted.docs_with_recipients.each do |doc|
      log.("  doc #{doc.id} #{doc.name}")

      if doc.recipients.include?(contact_to_be_retained)
        log.("  already there")
      else
        log.("  --- adding ---")
        # p doc.recipients.map{|c| "#{c.id} #{c.name}"}
        doc.recipients << contact_to_be_retained
        # p doc.recipients.map{|c| "#{c.id} #{c.name}"}
      end
    end


    contact_to_be_deleted.to_contacts_saved_queries.each do |sq|
      log.("  sq #{sq.id} #{sq.name}")
      sq.to_contacts << contact_to_be_retained
    end

    contact_to_be_deleted.from_contacts_saved_queries.each do |sq|
      log.("  sq #{sq.id} #{sq.name}")
      sq.from_contacts << contact_to_be_retained
    end

    p "contact_to_be_deleted: #{contact_to_be_deleted.id}"
    contact_to_be_deleted.destroy
  end


  task merge_two_contacts: :environment do
    contact_to_be_retained_id = 2271

    [7011, 2128].each do |contact_to_be_deleted_id|
      merge_two_contacts(contact_to_be_deleted_id, contact_to_be_retained_id)
    end

    merge_two_contacts(7013, 71)
    merge_two_contacts(896, 147)
    merge_two_contacts(7012, 3601)
    merge_two_contacts(1339, 1340)
    merge_two_contacts(1644, 1645)
    merge_two_contacts(3079, 3078)
    # merge_two_contacts(3704, 3078)
    # merge_two_contacts(3531, 3078)
  end

  task merge_global_and_local_attributes: :environment do

    Library.with_global_attribute_scope.each do |l|

      puts "   =======  #{l.name}  ======="

      f = nil

      log = ->(m){
        f.puts m
        puts m
      }

      f = File.open("#{l.id}_#{l.code}_projects.txt", 'w')

      log.("==== PROJECTS ====")

      l.projects.each do |local_project|
        if global_project = Project.global.where(name: local_project.name, code: local_project.code).first
          log.("-- found local project identical to global:  '#{local_project.name}' / #{local_project.code} --")

          log.('  -- reassigning documents --')
          local_project.documents.each do |doc|
            log.("  doc #{doc.id} #{doc.name}")
            if doc.projects.index(global_project)
              log.('    no need to assign the global project, because the global project is already assigned to the doc')
            else
              log.("    assigning the global project to the doc")
              doc.projects << global_project
            end
          end

          log.('')
          log.('  -- reassigning document_amounts --')
          local_project.document_amounts.each do |document_amount|
            log.("  reassigning document_amount #{document_amount.id}")
            document_amount.project_id = global_project.id
            document_amount.save
          end

          log.('')
          log.('  -- reassigning document_project joins --')
          local_project.documents_projects.each do |document_project|
            log.("  reassigning document_projects #{document_project.id}")
            document_project.project_id = global_project.id
            document_project.save
          end

          log.("  Deleting local project '#{local_project.name}' / #{local_project.code} and all its links")
          local_project.destroy

        end
      end

      f = File.open("#{l.id}_#{l.code}_categories.txt", 'w')

      log.("==== CATEGORIES ====")

      l.categories.each do |local_category|
        if global_category = Category.global.where(name: local_category.name, code: local_category.code).first
          log.("-- found local category identical to global:  '#{local_category.name}' / #{local_category.code} --")

          log.('  -- reassigning documents --')
          local_category.documents.each do |doc|
            log.("  doc #{doc.id} #{doc.name}")

            doc.category_id = global_category.id
            doc.save
          end

          log.("  Deleting local category '#{local_category.name}' / #{local_category.code} and all its links")
          local_category.destroy

        end
      end

      f = File.open("#{l.id}_#{l.code}_contacts.txt", 'w')

      log.("==== CONTACTS ====")

      l.contacts.each do |local_contact|
        if global_contact = Contact.global.where(
          first_name:    local_contact.first_name,
          last_name:     local_contact.last_name,
          company_name:  local_contact.company_name
        ).first

          log.("-- found local contact identical to global:  '#{local_contact.first_name}' '#{local_contact.last_name}' / #{local_contact.company_name} --")

          log.('  -- reassigning document senders --')
          local_contact.docs_with_senders.each do |doc|
            log.("  doc #{doc.id} #{doc.name}")

            if doc.senders.index(global_contact)
              log.('    no need to assign the global contact, because the global contact is already assigned to the doc')
            else
              log.("    assigning the global contact to the doc")
              doc.senders << global_contact
            end
          end

          log.('  -- reassigning document recipients --')
          local_contact.docs_with_recipients.each do |doc|
            log.("  doc #{doc.id} #{doc.name}")

            if doc.recipients.index(global_contact)
              log.('    no need to assign the global contact, because the global contact is already assigned to the doc')
            else
              log.("    assigning the global contact to the doc")
              doc.recipients << global_contact
            end
          end

          log.("  Deleting local contact  '#{local_contact.first_name}' '#{local_contact.last_name}' / #{local_contact.company_name} and all its links")
          local_contact.destroy


        end
      end

    end
  end

  task update_set_move_and_explicit_deletion_request_present: :environment do
    all = DocumentBase.count
    n = 0
    DocumentBase.find_each do |doc|
      n += 1
      puts "#{n}/#{all}"
      doc.set_move_and_explicit_deletion_request_present
      doc.save
    end
  end

  task find_zombie_readonly_projects: :environment do
    DocumentBase.find_each do |doc|
      readonly_doc_projs = doc.documents_projects.added_by_document_amount

      readonly_doc_projs

      zombies = readonly_doc_projs.reject do |doc_proj|
        DocumentAmount.where(id: doc_proj.document_amount_id).first
      end

      unless zombies.blank?
        puts doc.library.name
        puts "doc id #{doc.id}"
        puts '   zombies:'
        zombies.each do|doc_proj|
          print "   #{doc_proj.project.name}"
          print '    deleting ...'
          doc_proj.destroy
          puts ' done'
        end
      end
    end
  end

  task find_documents_with_missing_projects_created_by_amounts: :environment do
    all = DocumentBase.count
    n = 1
    puts
    DocumentBase.find_each do |doc|
      print "\r#{n}/#{all}"
      n += 1

      amounts = doc.document_amounts.where('document_amounts.project_id is not null').to_a

      next if amounts.empty?

      amounts_projects = amounts.map(&:project)

      doc_projects = doc.projects.to_a

      missing_projects = amounts_projects - doc_projects

      unless missing_projects.blank?
        puts doc.library.name
        puts "doc id #{doc.id}"
        puts '   missing projects:'
        missing_projects.each do|project|
          print "   #{project.name}"
        end

      end
    end
  end

  task regenerate_secret_access_codes: :environment do
    DocumentBase.send(:public, :generate_secret_access_code)
    DocumentBase.where('secret_access_code is null').find_each do |doc|
      puts doc.id
      doc.generate_secret_access_code
      doc.save
    end
  end

  task outdated: :environment do
    exclusions = %w(rdiscount acts_as_markup_no_wikitext actionmailer actionpack activemodel
                    sass-rails   coffee-rails    activesupport activemodel activerecord activeresource arel builder rack
                    rails tzinfo uglifier sprockets railties execjs)

    regexp = /\* ([^ ]+) \((\S+) > ([^)]+)\)/
    outdated = `bundle outdated`.scan(regexp)
    all_days = 0

    max_days = 0
    max_gem = nil

    all_outdated = outdated.size

    outdated.each do |gem_name, available, current|
      if exclusions.index(gem_name)
        all_days -= 1
        next
      end

      data = JSON.parse(`curl --silent https://rubygems.org/api/v1/versions/#{gem_name}.json`)
      version = data.find { |e| e['number'] == current }
      days = Date.current - Time.parse(version['built_at']).to_date

      max_gem, max_days = gem_name, days if max_days < days

      all_days += days
      age = days / 30
      age = sprintf('%.2f', age)
      puts "  * #{gem_name}: (#{available} > #{current}, built #{age} months ago)"
    end

    average_days = all_days / all_outdated
    average_months =  sprintf('%.2f', average_days / 30)
    puts "-- average age of all outdated gems: #{average_months} months --"
    puts "--                the oldest gem is: #{max_gem}               --"
  end # 6.72

  task retrieve_info_about_files: :environment do
    library_id       = ENV['LIBRARY']

    if library_id.blank?
      STDERR.puts 'Missing id. Define environment variable LIBRARY=XYZ'
      exit 1
    end

    library = Library.where(id: library_id).find(:first)

    if library.nil?
      STDERR.puts "no such library #{library}"
      exit 2
    end

    count = library.documents.count

    library.documents.each do |doc|
      puts ([
        doc.id,
        doc.name,
        doc.public_name,
        doc.size,
        doc.content_type,
        doc.version,
        doc.uploaded_to_remote_storage_at
      ] + doc.thumbnail_status.to_a).join("\t")

      # p doc.thumbnail_status.values.map(&:class)
    end
  end

  task register_files_in_library_without_really_uploading: :environment do
    create_document = lambda do |user, library, doc_id, name, public_name, length, content_type, version, uploaded_to_remote_storage_at, thumbnail_status|
      doc = DocumentFile.create!(
        author: user,
        library: library,
        name: name,
        public_name: public_name,
        size: length,
        content_type: content_type,
        version: version,
        thumbnail_status: thumbnail_status,
        # :uploaded_to_remote_storage_at => uploaded_to_remote_storage_at.blank? ? nil : Time.zone.parse(uploaded_to_remote_storage_at)
        uploaded_to_remote_storage_at: uploaded_to_remote_storage_at
      )
      doc.save!

      ActiveRecord::Base.connection.execute "update documents set id=#{doc_id} where id=#{doc.id};"
    end

    library_id       = ENV['LIBRARY']
    uploader_id      = ENV['UPLOADER']

    if library_id.blank?
      STDERR.puts 'Missing id. Define environment variable LIBRARY=XYZ'
      exit 1
    end

    library = Library.where(id: library_id).find(:first)

    if library.nil?
      STDERR.puts "no such library #{library}"
      exit 2
    end

    if uploader_id.blank?
      STDERR.puts 'Missing uploader. Define environment variable UPLOADER=XYZ'
      exit 5
    end

    uploader = User.where(id: uploader_id).find(:first)

    if uploader.nil?
      STDERR.puts "no such user #{uploader_id}"
      exit 6
    end

    unless uploader.is_employed_at?(library)
      STDERR.puts "user #{uploader.name} is not member of library #{library.name}"
      exit 7
    end

    while line = STDIN.gets

      doc_id, doc_name, doc_public_name,
        doc_size, doc_content_type, version,
        uploaded_to_remote_storage_at, *thumbnail_status_raw = line.chomp.split("\t")

      thumbnail_status = thumbnail_status_raw
                         .each_slice(2).to_a
                         .reduce({}) do|hash, pair|
          hash[pair[0].intern] = pair[1] == 'started' ? pair[1] : Time.zone.parse(pair[1])
          hash
      end

      p [doc_id, doc_name, doc_public_name, doc_size, doc_content_type, version, thumbnail_status]

      create_document.(
        uploader,
        library,
        doc_id,
        doc_name,
        doc_public_name,
        doc_size,
        doc_content_type,
        version,
        uploaded_to_remote_storage_at,
        thumbnail_status
      )

    end
  end

  task retrieve_files: :environment do
    sequential       = ENV['SEQ']
    library_id       = ENV['LIBRARY']
    output_directory = ENV['DIR']

    concurrent = !sequential

    if library_id.blank?
      STDERR.puts 'Missing id. Define environment variable LIBRARY=XYZ'
      exit 1
    end

    library = Library.where(id: library_id).find(:first)

    if library.nil?
      STDERR.puts "no such library #{library}"
      exit 2
    end

    if output_directory.blank?
      STDERR.puts 'Missing output library. Define environment variable DIR=XYZ'
      exit 3
    end

    unless File.directory?(output_directory)
      STDERR.puts "No such directory or not a directory #{output_directory}"
      exit 4
    end

    count = library.documents.count

    puts "Documents to retrieve: #{count}"

    library.documents.each_with_index do |doc, i|
      puts "#{i} #{doc.name}"

      out = File.join(output_directory, doc.name)

      if File.exist?(out)
        puts "#{out} is already there, not downloading"
      else
        begin
          if concurrent
            DownloadFileWorker.perform_async out, doc.url
          else
            command = "wget -q --no-check-certificate -O #{out} \"#{doc.url}\""
            system command
          end
        rescue FileHandling::RemoteFileStorage::RemoteFileStorageNonExistantFile
          puts 'Ooops, non existant file'
        end

      end
    end
  end

  # TO DO: user the code from SophiaImport
  CONTENT_TYPES = {
    'pdf' => 'application/pdf',
    'png' =>  'image/png',
    'jpg' =>  'image/jpeg',
    'jpeg' =>  'image/jpeg',
    'txt' =>  'text/plain',
    'html' =>  'text/html'
  }

  task add_files_to_library: :environment do
    create_document = lambda do |user, library, filename, length, content_type, tempfile|
      doc = DocumentFile.create!(
        author: user,
        library: library,
        name: filename,
        size: length,
        content_type: content_type,
        tempfile: tempfile
      )

      doc.save

      doc.upgrade_to_document_if_needed

      doc.file_processing_after_upload

      # p user, library, filename, length, content_type, tempfile
    end

    library_id       = ENV['LIBRARY']
    input_directory  = ENV['DIR']
    uploader_id      = ENV['UPLOADER']

    if library_id.blank?
      STDERR.puts 'Missing id. Define environment variable LIBRARY=XYZ'
      exit 1
    end

    library = Library.where(id: library_id).find(:first)

    if library.nil?
      STDERR.puts "no such library #{library}"
      exit 2
    end

    if uploader_id.blank?
      STDERR.puts 'Missing uploader. Define environment variable UPLOADER=XYZ'
      exit 5
    end

    uploader = User.where(id: uploader_id).find(:first)

    if uploader.nil?
      STDERR.puts "no such user #{uploader_id}"
      exit 6
    end

    unless uploader.is_employed_at?(library)
      STDERR.puts "user #{uploader.name} is not member of library #{library.name}"
      exit 7
    end

    if input_directory.blank?
      STDERR.puts 'Missing output library. Define environment variable DIR=XYZ'
      exit 3
    end

    unless File.directory?(input_directory)
      STDERR.puts "No such directory or not a directory #{input_directory}"
      exit 4
    end

    files = Dir.glob(File.join(input_directory, '*'))

    puts "Documents to retrieve: #{files.size}"

    files.each_with_index do |file, i|
      io = File.new(file)
      name = File.basename(file)
      ext  = File.extname(file).downcase
      length = io.stat.size

      content_type = CONTENT_TYPES[ext[1..-1]]

      puts "#{i} #{name}"

      # user, library, filename, length, content_type, tempfile
      create_document.(uploader, library, name, length, content_type, io)
    end
  end
end
