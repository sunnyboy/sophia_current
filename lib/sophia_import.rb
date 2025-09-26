# encoding: utf-8
require 'pathname'

module SophiaImport
  class << self
    def array_rnd(array)
        array[rand(array.size)]
    end

    def cleanup!
      SophiaRedis.connection.flushdb
      puts 'cleaning ...'
      `rm -rf #{Rails.root}/tmp/incoming_files`

      `rm -rf #{Rails.root}/public/contact_thumbnails/*`

      `rm -rf #{Rails.root}/public/thumbnails`

      `rm -rf #{Rails.root}/tmp/s3fakeroot/*`

      `rm -rf #{Rails.root}/tmp/zips/*`
      `rm -rf #{Rails.root}/tmp/files_to_zip/*`
      `rm -rf #{Rails.root}/vendor/elasticsearch_data/*`
      `rm -rf #{Rails.root}/vendor/elasticsearch_logs/*`

      `rm -rf #{Rails.root}/tmp/cache/assets/*`
      `rm -rf #{Rails.root}/tmp/cache/sass/*`

      [
        FileContent, Event, Library, User, Employment,
        DocumentBase, DocumentVersion, DocumentAmount, DropboxManualImport,
        DocumentException, AutoUserSharing, Share, ZipRequestDownloadFile,
        Contact, SavedQuery, SavedQueryShare, HideColumnConfiguration, Payment].each(&:delete_all)

      [Category, Invitation, Project, ZipRequest].each(&:delete_all!)

      %w(documents_projects documents_recipients documents_senders documents_saved_queries projects_saved_queries).each do |t|
        DocumentBase.connection.execute "delete from #{t}"
      end
    end

    def create_libraries(library_names)
      libraries = []

      library_names.each_slice(2) do|name, code|
        libraries.push Library.create!(name: name, code: code, no_index: true)
      end
      libraries.each(&:setup_library_search_index)
      libraries
    end

    def create_admin_user(name, email, password, libraries, employment_to_roles_mapping)
      admin = User.new(
        name: name,
        email: email,
        password: password,
        password_confirmation: password
      )
      admin.setup_done = true
      admin.confirmed_at = Time.zone.now
      admin.save!

      libraries.each { |library| admin.assign_to_library(library) }

      employment_to_roles_mapping.each do |range, role|
        admin.employments[range].each { |empl| empl.update_attribute(:role, Employment::ROLES[role]) }
      end
      admin
    end

    def create_superadmin(name, email, password)
      super_admin = User.new(
        name: name,
        email: email,
        password: password,
        password_confirmation: password
      )
      super_admin.super_admin = true
      super_admin.setup_done = true
      super_admin.confirmed_at = Time.zone.now
      super_admin.save!
      super_admin
    end

    def create_fake_groups(libraries, groups_to_create)
      libraries.each do |library|
        groups_created = 0

        while groups_created < groups_to_create
          group = Group.new
          group.name = Faker::Lorem.word
          group.library = library
          groups_created += 1 if group.save
        end
      end
    end

    def create_fake_projects(libraries, projects_to_create)
      libraries.each do |library|
        projects_created  = 0

        while projects_created < projects_to_create
          project = Project.new
          project.library = library
          project.name    = Faker::Lorem.word
          projects_created += 1 if project.save
        end
      end
    end

    def create_fake_doc_types(libraries, doc_types_to_create)
      libraries.each do |library|
        doc_types_created = 0

        while doc_types_created < doc_types_to_create
          category = Category.new
          category.name = Faker::Lorem.word
          category.library = library
          doc_types_created += 1 if category.save
        end
      end
    end

    def create_fake_contacts(libraries, contacts_to_create)
      libraries.each do |library|
        contacts_created = 0

        while contacts_created < contacts_to_create
          contact = Contact.new
          contact.first_name = Faker::Name.first_name
          contact.last_name  = Faker::Name.last_name
          contact.middle_name  = Faker::Name.first_name
          contact.library  = library
          contacts_created += 1 if contact.save
        end
      end
    end

    def create_fake_docs_for_library(to_create, library)
      content_types = {
        'pdf' => 'application/pdf',
        'png' =>  'image/png',
        'jpg' =>  'image/jpeg',
        'jpeg' =>  'image/jpeg',
        'txt' =>  'text/plain',
        'html' =>  'text/html'
      }

      categories = library.categories

      contacts = library.contacts
      projects = library.projects

      non_reader_users = library.users.reject { |u| u.is_reader_for?(library) }

      if non_reader_users.empty?
        puts "CANNOT CREATE DOCUMENTS FOR COMPANY #{library.name} because there are no non-reader users who can upload documents"
        return
      end

      created = 0

      while created < to_create

        Dir.glob('./spec/files/seed_files/*').each do |filepath|
          created += 1

          user = array_rnd non_reader_users

          path = Pathname.new(filepath)

          puts "#{created}/#{to_create} #{user.name} uploads #{path.basename}"

          doc = create_document(user,
                                library,
            # path.basename.to_s,
                                Faker::Lorem.word + path.extname,
                                path.stat.size,
                                content_types[path.extname[1..-1]],
                                File.new(path)
          )

          if rand(3) != 0 # in 2 cases out of 3 we will upgrade the File to Document

            doc.category = array_rnd categories

            doc.projects = (0..rand(3)).to_a.map { array_rnd projects }
            doc.recipients = (0..rand(3)).to_a.map { array_rnd contacts }
            doc.senders = (0..rand(3)).to_a.map { array_rnd contacts }

            doc.document_date = Date.new(
              array_rnd((2010..2013).to_a),
              array_rnd((1..12).to_a),
              array_rnd((1..28).to_a)
            )

            doc.save

            doc.upgrade_to_document_if_needed

          end

          doc.file_processing_after_upload index: false
        end

      end
    end

    def create_fake_users(users_to_create, libraries, password, base_email, admin)
      users_to_create.times do |i|
        name = "#{Faker::Name.first_name} #{Faker::Name.last_name}"
        email = base_email.sub(/@/, "+#{i}@")

        library = array_rnd libraries

        inv = Invitation.create!(
          invited_by_id: admin.id,
          library_id: library.id,
          email: email,
          name: name
        )

        params = {
          'name' => name,
          'email' => email,
          'invitation' => inv.code,
          'password' => password,
          'password_confirmation' => password
        }

        user = User.new(params)
        user.confirmed_at = Time.zone.now
        user.save!

        # author, editor or reader
        user.employment_for(library).change_role!(rand(3) + 3)
      end
    end

    def create_document(user, library, filename, length, content_type, tempfile)
      doc = DocumentFile.create!(
        author:        user,
        library:       library,
        name:          filename,
        size:          length,
        content_type:  content_type,
        tempfile:      tempfile,
        imported_at:   Time.new + (rand(10_000) - 5000)
      )
    end

    def setup_fake_auto_sharing(admin, super_admin)
      Library.all.to_a.each do |library|
        library.groups.each do |group|
          2.times do
            group.users << array_rnd(library.users.to_a)
          end
        end

        groups = library.groups.to_a
        library_employments = library.employments.to_a

        admin_employment = admin.employment_for(library)
        super_admin_employment = super_admin.employment_for(library)

        library_employments_without_admin =  library_employments - [admin_employment]
        library_employments_without_super_admin =  library_employments - [super_admin_employment]

        sh = AutoGroupSharing.new
        sh.group = array_rnd groups
        sh.employment = admin_employment
        sh.save!

        sh = AutoGroupSharing.new
        sh.group = array_rnd groups
        sh.employment = super_admin_employment
        sh.save!

        2.times do
          sh = AutoUserSharing.new
          sh.share_to_employment = array_rnd library_employments_without_super_admin
          sh.employment = super_admin_employment
          sh.save!

          sh = AutoUserSharing.new
          sh.share_to_employment = array_rnd library_employments_without_admin
          sh.employment = admin_employment
          sh.save!
        end
      end
    end

    DATA_DIR = 'db/data'

    def each_something(filename)
      CSV.foreach(File.join(Rails.root, DATA_DIR, filename), col_sep: ',') do |row|
        yield row
      end
    end

    # ID, CODE, Name, Note
    def each_category_to_import
      each_something('Export_Sophia_Category.utf8.csv') do|r|
        r[3] = '' if r[3] == '0'
        yield r
      end
    end

    # ID, CompanyName, FirstName, Surname, Title
    def each_contact_to_import
      each_something('Export_Sophia_Contact.utf8.csv') { |r| yield r }
    end

    # ID, Code, Name, Note
    def each_project_to_import
      each_something('Export_Sophia_Project.utf8.csv') { |r| yield r }
    end

    # ID, DocDate, DeliveryDate, ContactFrom, ContactTo, Project, Amount, Currency, Netto, VAT, DB_link
    def each_document_to_import
      each_something('Export_Sophia_Documents.utf8.csv') { |r| yield r }
    end

    def each_document_to_import_version2
      each_something('Export_Sophia_Documents_v01.csv') { |r| yield r }
    end

    def download_all_source_documents_sequentially
      all_files = 32_166
      output = './doc_import'
      time_started = Time.now
      count  = 1
      each_document_to_import do |_id, _doc_date, _delivery_date, _contact_from, _contact_to, _project, _amount, _currency, _netto, _vat, db_link|
        basename = File.basename(db_link)

        target_name = File.join(output, basename)

        if File.exist?(target_name)
          puts "#{count}/#{all_files}) #{target_name} exists"
        else
          command = "wget -q --no-check-certificate -O #{target_name} \"#{db_link}\""
          seconds_passed = Time.now - time_started
          minutes_passed = (seconds_passed / 60).to_i
          one_file_download = seconds_passed / count
          files_left = all_files - count
          eta = (files_left * one_file_download / 60).to_i
          puts "minutes passed: #{minutes_passed} / minutes estimated: #{eta}"
          puts "#{count}/#{all_files}) getting #{target_name}"
          system command
          count += 1
        end
      end
    end

    def download_all_source_documents_concurrently
      all_files = 32_166
      output = './doc_import'
      time_started = Time.now
      count  = 1
      each_document_to_import do |_id, _doc_date, _delivery_date, _contact_from, _contact_to, _project, _amount, _currency, _netto, _vat, db_link|
        basename = File.basename(db_link)

        target_name = File.join(output, basename)

        puts "#{count}/#{all_files}) getting #{target_name}"

        count += 1

        DownloadFileWorker.perform_async target_name, db_link
      end
    end

    CONTENT_TYPES = {
      'pdf'  => 'application/pdf',
      'png'  =>  'image/png',
      'jpg'  =>  'image/jpeg',
      'gif'  =>  'image/gif',
      'jpeg' =>  'image/jpeg',
      'doc'  =>  'application/msword',
      'txt'  =>  'text/plain',
      'csv'  =>  'text/csv',
      'html' =>  'text/html',
      'htm'  =>  'text/html'
    }

    def guess_content_type(filename)
      ext = File.extname(filename).downcase
      CONTENT_TYPES[ext[1..-1]] || 'unknown'
    end

    def import_files_with_metadata_into_library(directory, uploader_id, library_id)
      user    = User.find uploader_id
      library = Library.find library_id

      n = 1

      category_table = {}
      SophiaImport.each_category_to_import do |legacy_id, code, _|
        category_table[legacy_id] = code
      end

      # SophiaImport.each_document_to_import          do |_id, doc_date, delivery_date, contact_from, contact_to, project, amount_src, currency, netto_src, vat_src, db_link|
      SophiaImport.each_document_to_import_version2 do |_id, doc_date, delivery_date, contact_from, contact_to, project, category, amount_src, currency, netto_src, vat_src, db_link|
        if File.exist?(File.join(directory, File.basename(db_link)))

          category_id = if category !~ /^DOCTYPE_NOT-SET/ || !category.blank?
            code = category_table[category]
            if !code.blank? && (category_ar = Category.where(code: code).first)
              category_ar.id
            end
          end

          puts n
          n += 1
          ImportFilesWithMetadataIntoLibraryWorker.perform_async uploader_id, library_id, directory, _id, doc_date, delivery_date, contact_from, contact_to, project, category_id, amount_src, currency, netto_src, vat_src, db_link

        end
      end
    end

    def assign_dropbox_link(_directory)
      found = 0
      not_found = 0

      n = 0

      SophiaImport.each_document_to_import_version2 do |_id, _doc_date, _delivery_date, _contact_from, _contact_to, _project, _category, _amount_src, _currency, _netto_src, _vat_src, db_link|
        filename = File.basename db_link

        doc = DocumentBase.where(name: filename).first

        n += 1
        puts n

        if doc
          found += 1
          # puts 'found'
          doc.dropbox_link = db_link
          doc.save
        else
          puts filename
          not_found += 1
          # puts 'not found'
        end
      end

      puts found
      puts not_found
    end

    def assign_categories(_directory)
      category_table = {}
      SophiaImport.each_category_to_import do |legacy_id, code, _|
        category_table[legacy_id] = code
      end

      SophiaImport.each_document_to_import_version2 do |_id, _doc_date, _delivery_date, _contact_from, _contact_to, _project, category, _amount_src, _currency, _netto_src, _vat_src, db_link|
        next if category =~ /^DOCTYPE_NOT-SET/ || category.blank?

        # puts category
        code = category_table[category]

        # puts category
        # raise if code.blank?

        unless code.blank?
          category_ar = Category.where(code: code).first

          name = File.basename db_link

          doc = DocumentBase.where(name: name).first

          if doc
            puts "#{code} #{category_ar.id} #{name}"
            doc.category = category_ar
            doc.save
            doc.upgrade_to_document_if_needed!
          end

        end
      end
    end
  end
end
