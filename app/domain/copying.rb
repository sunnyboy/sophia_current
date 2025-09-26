module Copying
  class << self
    def save(from_library, to_library, user, move, docs)
      copy_task = CopyTask.new(
        from_library: from_library,
        to_library:   to_library,
        user:         user,
        move:         move
      )

      copy_task.validate_permissions!

      copy_task.save

      docs.each do |doc|
        if doc.is_accessible_for?(user)
          CopyDocumentTask.create(
            document:  doc,
            copy_task: copy_task
          )
        end
      end

      copy_task
    end

    COMMIT = true

    def copy(copy_task)
      copy_task.started_at =  Time.zone.now
      copy_task.save

      ability = if copy_task.move
        Ability.new(copy_task.user, copy_task.from_library)
      end

      copy_task.copy_document_tasks.not_finished.each do |copy_document_task|
        DocumentBase.transaction do
          copy_one_document copy_document_task, copy_task.from_library, copy_task.to_library, copy_task.user
          if copy_task.move && doc = copy_document_task.document

            if ability.can?(:delete_doc_for_real, doc)
              doc.destroy
            elsif ability.can?(:soft_delete_doc, doc)
              if share = doc.shared_to?(copy_task.user)
                share.destroy_and_add_share_specific_document_exception_for_if_share_caused_by_dynamic_sq_share!
              end
              DeletionRequest.create_move doc, copy_task.user
              LogWorker.program copy_task.from_library, 'soft_delete', subject: copy_task.user, _object: doc
            end
          end
        end
      end

      Elastic::DocumentIndexer.run_indexing_for_all_unindexed_document_and_document_versions

      if COMMIT
        copy_task.finished_at = Time.zone.now
        copy_task.save
      end
    end

    def copy_one_document(copy_document_task, source_library, target_library, user)
      return true if copy_document_task.finished_at

      copy_document_task.started_at =  Time.zone.now
      copy_document_task.save

      doc = copy_document_task.document

      if doc.nil?
        mark_copy_document_task_as_finished copy_document_task
        return true
      end

      # attributes

      category = get_or_create_category_in_target_library doc.category, source_library, target_library, user

      projects = doc.projects_added_by_user.map do |project|
        get_or_create_project_in_target_library(project, source_library, target_library, user)
      end

      senders = doc.senders.map do |contact|
        get_or_create_contact_in_target_library(contact, source_library, target_library, user)
      end

      recipients = doc.recipients.map do |contact|
        get_or_create_contact_in_target_library(contact, source_library, target_library, user)
      end

      # copying document

      target_doc = doc.class.new.tap do |d|
        d.library                          = target_library
        d.author                           = user

        d.name                             = doc.name
        d.size                             = doc.size
        d.content_type                     = doc.content_type
        d.imported_at                      = doc.imported_at
        d.document_date                    = doc.document_date
        d.version                          = doc.version
        d.public                           = true # doc.public
        d.currency                         = doc.currency
        d.public_name                      = doc.public_name
        d.uploaded_to_remote_storage_at    = doc.uploaded_to_remote_storage_at
        d.thumbnail_status                 = doc.thumbnail_status
        d.time_hours                       = doc.time_hours
        d.time_minutes                     = doc.time_minutes
        d.delivery_date                    = doc.delivery_date
        d.reference                        = doc.reference
        d.booking_reference                = doc.booking_reference
        d.local_thumbnails                 = doc.local_thumbnails
        d.local_secure_path_prefix         = doc.local_secure_path_prefix
        d.imported_at                      = doc.imported_at
        d.booked                           = doc.booked

        d.dropbox_link                     = doc.dropbox_link
        d.total_payment_date_amount        = doc.total_payment_date_amount
        d.total_amount_brutto              = doc.total_amount_brutto
        d.total_amount_netto               = doc.total_amount_netto
        d.paid                             = doc.paid
        d.filled                           = doc.filled
        d.processing_finished_at           = doc.processing_finished_at
        d.bookable                         = doc.bookable

        d.category     = category
      end

      # a new secret_access_code is generated automatically

      target_doc.save

      # assigning attributes

      target_doc.set_senders senders
      target_doc.set_recipients recipients
      target_doc.set_projects projects

      target_library.tag(target_doc, with: doc.tags.join(','), on: :tags)

      copy_versions doc, target_doc

      copy_amounts doc, target_doc, source_library, target_library

      copy_payments doc, target_doc, source_library, target_library, user

      copy_local_file_cache doc, target_doc

      copy_local_thumbnails doc, target_doc

      copy_remote_files doc, target_doc

      mark_copy_document_task_as_finished copy_document_task, target_doc.id
    end

    def mark_copy_document_task_as_finished(copy_document_task, target_doc_id = nil)
      if COMMIT
        copy_document_task.finished_at  =  Time.zone.now
        copy_document_task.target_doc_id =  target_doc_id
        copy_document_task.save
      end
    end

    def copy_versions(doc, target_doc)
      doc.document_versions.each do |version|
        document_version = DocumentVersion.new.tap do |target_version|
          target_version.document_id                    = target_doc.id

          target_version.name                           = version.name
          target_version.size                           = version.size
          target_version.content_type                   = version.content_type
          target_version.version                        = version.version
          target_version.replaced_at                    = version.replaced_at
          target_version.uploaded_to_remote_storage_at  = version.uploaded_to_remote_storage_at
          target_version.thumbnail_status               = version.thumbnail_status
          target_version.local_thumbnails               = version.local_thumbnails
          target_version.local_secure_path_prefix       = version.local_secure_path_prefix
          target_version.public_name                    = version.public_name
          target_version.imported_at                    = version.imported_at
          target_version.booked                         = version.booked
          target_version.dropbox_link                   = version.dropbox_link
        end

        document_version.save
      end
    end

    def copy_amounts(doc, target_doc, source_library, target_library)
      projects_added_by_document_amount = Hash[*(doc.projects_added_by_document_amount.flat_map do |project|
        [project.id, get_or_create_project_in_target_library(project, source_library, target_library)]
      end)]

      doc.document_amounts.each do |document_amount|
        target_document_amount = DocumentAmount.new(
          document:     target_doc,
          amount:       document_amount.amount,
          vat:          document_amount.vat,
          netto:        document_amount.netto,
          note:         document_amount.note,
          description:  document_amount.description
        )

        same_project_in_target_library = nil
        if document_amount.project
          same_project_in_target_library = projects_added_by_document_amount[document_amount.project.id]
          target_document_amount.project = same_project_in_target_library
        end

        target_document_amount.save

        if document_amount.project
          DocumentsProject.create(
            project:         same_project_in_target_library,
            document:        target_doc,
            document_amount: target_document_amount
          )
        end
      end
    end

    def copy_payments(doc, target_doc, source_library, target_library, user)
      doc.payments.each do |payment|
        target_payment = Payment.new.tap do |tp|
          tp.document =  target_doc
          tp.amount   =  payment.amount
          tp.paid_on  =  payment.paid_on
          tp.note     =  payment.note
        end

        if payment.contact
          target_payment.contact = get_or_create_contact_in_target_library(payment.contact, source_library, target_library, user)
        end

        if payment.payment_type
          target_payment.payment_type = get_or_create_payment_type_in_target_library(payment.payment_type, source_library, target_library)
        end

        target_payment.save
      end
    end

    def copy_local_file_cache(doc, target_doc)
      local_file_cache_source = doc
        .file_paths_for_master_file_in_local_file_cache
        .absolute_path_root_for_all_files_of_one_document

      local_file_cache_target = target_doc
        .file_paths_for_master_file_in_local_file_cache
        .absolute_path_root_for_all_files_of_one_document

      if File.exist?(local_file_cache_source)
        Rails.logger.info "File copying: #{local_file_cache_source} => #{local_file_cache_target}"
        # puts "File copying: #{local_file_cache_source} => #{local_file_cache_target}"
        FileUtils.cp_r(local_file_cache_source, local_file_cache_target)
      else
        # puts "Error copying local cache files for document #{doc.id}: directory does not exist: #{local_file_cache_source}"
        Rails.logger.error "Error copying local cache files for document #{doc.id}: directory does not exist: #{local_file_cache_source}"
      end
    end

    def copy_local_thumbnails(doc, target_doc)
      # copying local thumbnails

      local_thumbnail_storage_root = FileHandling::LocalThumbnailStorage.root_directory

      thumbnail_source =  doc.file_paths_for_master_file_in_local_file_cache
        .with_different_relative_application_local_root(local_thumbnail_storage_root)
        .absolute_path_root_for_all_files_of_one_document

      thumbnail_target =  target_doc.file_paths_for_master_file_in_local_file_cache
        .with_different_relative_application_local_root(local_thumbnail_storage_root)
        .absolute_path_root_for_all_files_of_one_document

      if File.exist?(thumbnail_target)
        FileUtils.rm_r(thumbnail_target)
      end

      if File.exist?(thumbnail_source)
        Rails.logger.info "File copying: #{thumbnail_source} => #{thumbnail_target}"
        FileUtils.cp_r(thumbnail_source, thumbnail_target)
      else
        Rails.logger.error "Error copying thumbnail files for document #{doc.id}: directory does not exist: #{thumbnail_source}"
      end
    end

    def copy_remote_files(doc, target_doc)
      remote_paths_from = doc.all_paths_stored_remotely_of_all_versions_as_strings

      remote_paths_to = target_doc.all_paths_stored_remotely_of_all_versions_as_strings

      file_storage = remote_file_storage(false)

      remote_paths_from.zip(remote_paths_to).each do |from, to|
        Rails.logger.info "Document copying, remote files: #{from} => #{to}"
        # puts "Document copying, remote files: #{from} => #{to}"
        file_storage.copy_by_paths(from, to)
      end
    end

    def remote_file_storage(async)
      async ? FileHandling::RemoteFileStorage.new : FileHandling::RemoteFileStorageSingletonInProcess.instance
    end

    # can be global
    def get_or_create_contact_in_target_library(contact, source_library, target_library, user)
      if contact

        if contact.global? && target_library.global_attribute_scope
          contact
        else

          if found = find_contact(target_library, contact.first_name, contact.last_name, contact.company_name)
            found
          else

            with_the_same_lastname = contact.last_name.blank? ? nil : find_contact(target_library, nil, contact.last_name, nil)

            first_name, last_name, company_name = if with_the_same_lastname
              [
                "#{contact.first_name}-#{source_library.name}",
                "#{contact.last_name}-#{source_library.name}",
                "#{contact.company_name}-#{source_library.name}"
              ]
            else
              [contact.first_name, contact.last_name, contact.company_name]
            end

            newly_created_contact = nil

            if with_the_same_lastname
              newly_created_contact = find_contact target_library, first_name, last_name, company_name
            end

            if newly_created_contact.nil?
              newly_created_contact = target_library.contacts.create!(
                first_name:    first_name,
                last_name:     last_name,
                company_name:  company_name,

                middle_name:   contact.middle_name,
                title:         contact.title,
                legacy_id:     contact.legacy_id
              )
              LogWorker.program target_library, 'create_by_copy', _object: newly_created_contact, subject: user
            end

            if newly_created_contact && contact.thumbnail_present?
              newly_created_contact.copy_thumbnail_from_another_thumbnailable(contact)
              newly_created_contact.save
            end

            newly_created_contact
          end

        end
      end
    end

    # can be global
    def get_or_create_project_in_target_library(project, source_library, target_library, user)
      if project
        if project.global? && target_library.global_attribute_scope
          project
        else
          if found = find_project(target_library, project.code, project.name)
            found = ressurrect_deleted_object found
          else

            with_the_same_code = find_project(target_library, project.code, nil)
            with_the_same_name = find_project(target_library, nil, project.name)

            project_with_either_the_same_code_or_the_same_name_exists, code, name = if with_the_same_code || with_the_same_name
              [true, "#{project.code}-#{source_library.name}", "#{project.name}-#{source_library.name}"]
            else
              [false, project.code, project.name]
            end

            newly_created_project = nil

            if project_with_either_the_same_code_or_the_same_name_exists
              newly_created_project = find_project target_library, code, name
            end

            if newly_created_project.nil?
              newly_created_project = target_library.projects.create!(
                code:        code,
                name:        name,
                description: project.description,
                note:        project.note
              )
              LogWorker.program target_library, 'create_by_copy', _object: newly_created_project, subject: user
            end
            newly_created_project
          end
        end
      end
    end

    # can be global
    def get_or_create_category_in_target_library(cat, source_library, target_library, user)
      if cat
        if cat.global? && target_library.global_attribute_scope
          cat
        else

          if found = find_category(target_library, cat.code, cat.name)
            found = ressurrect_deleted_object found
          else

            with_the_same_code = find_category(target_library, cat.code, nil)
            with_the_same_name = find_category(target_library, nil,      cat.name)

            category_with_either_the_same_code_or_the_same_name_exists, code, name = if with_the_same_code || with_the_same_name
              [true, "#{cat.code}-#{source_library.name}", "#{cat.name}-#{source_library.name}"]
            else
              [false, cat.code, cat.name]
            end

            newly_created_category = nil

            if category_with_either_the_same_code_or_the_same_name_exists
              newly_created_category = find_category target_library, code, name
            end

            if newly_created_category.nil?
              newly_created_category = target_library.categories.create!(
                code:        code,
                name:        name,
                description: cat.description,
                note:        cat.note
              )
              LogWorker.program target_library, 'create_by_copy', _object: newly_created_category, subject: user
            end
            newly_created_category
          end

        end
      end
    end

    def get_or_create_payment_type_in_target_library(payment_type, _source_library, target_library)
      find_payment_type(target_library, payment_type.name) || target_library.payment_types.create!(name:  payment_type.name)
    end

    def find_contact(target_library, first_name, last_name, company_name)
      find_object target_library, :contacts, false, first_name: first_name, last_name: last_name, company_name: company_name
    end

    def find_project(target_library, code, name)
      find_object target_library, :projects, true, code: code, name: name
    end

    def find_payment_type(target_library, name)
      find_object target_library, :payment_types, false, name: name
    end

    def find_category(target_library, code, name)
      find_object target_library, :categories, true, code: code, name: name
    end

    def find_object(target_library, assoc, paranoid, conditions)
      relation = target_library.send assoc

      if paranoid
        relation = relation.with_deleted
      end

      conditions.each do |field, value|
        if value
          relation = relation.where(field => value)
        end
      end

      relation.first
    end

    def ressurrect_deleted_object(obj)
      if obj.deleted_at
        Rails.logger.debug '[COPYING] found a category among deleted categories'
        obj.deleted_at = nil
        obj.save
      end
      obj
    end
  end
end
