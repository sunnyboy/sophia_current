# encoding: utf-8
class Ability
  include CanCan::Ability

  # Actions:

  # create_library                            Library         OK
  # control_global_attribute_scope            Library         OK
  # access_admin_setup                        Library         OK
  #   access_invitations_screen               Library         OK
  #     manage_all_users                      Library         OK
  #     invite_users                          Library         OK
  #     resend_invitations                    Library         OK
  #     revoke_invitations                    Library         OK
  #     change_roles                          Employment      OK
  #     change_roles_or                       Integer         OK
  #     pause_or_restart_memberships          Library|User    OK
  #     delete_memberships                    Library         OK
  #   edit_library_profile                    Library         OK
  #     delete_library                        Library         OK

  #  upload_new_files                         DocumentBase    OK
  #  upload_versions                          DocumentBase    OK
  #  rename_document                          DocumentBase    OK
  #  view_public_share_link                   DocumentBase    OK
  #  link_documents                           DocumentBase    OK

  #  view_all_library_docs_even_not_shared    DocumentBase    OK

  #    delete_doc_for_real                    DocumentBase    OK
  #    soft_delete_doc                        DocumentBase    OK
  #    manage                                 DeletionRequest OK

  # view_attribute_ids

  #  batch_share_docs                         DocumentBase
  #  batch_edit_docs                          DocumentBase
  #  access_doc_view_screen                   DocumentBase    OK
  #  access_doc_edit_screen                   DocumentBase    OK
  #    download                               DocumentBase
  #    assign_contacts                        DocumentBase    OK
  #    assign_projects                        DocumentBase    OK
  #    assign_categories                  DocumentBase    OK
  #    assign_document_dates                  DocumentBase    OK
  #    assign_payments                        DocumentBase    OK
  #    assign_document_amounts                DocumentBase    OK
  #    edit_document_amount_note              DocumentBase    OK
  #    assign_delivery_dates                  DocumentBase    OK
  #    change_time                            DocumentBase    OK
  #    change_currency                        DocumentBase    OK
  #    change_reference                       DocumentBase    OK
  #    change_dropbox_link                    DocumentBase    OK
  #    change_booking_reference               DocumentBase    OK
  #    assign_tags                            DocumentBase    OK
  #    downgrade                              DocumentBase    OK
  #    change_booked                          DocumentBase    OK
  #    change_bookable                        DocumentBase    OK
  #    change_privacy                         DocumentBase    OK
  #    share                                  DocumentBase    OK
  #    share_ad_hoc                           DocumentBase    OK
  #    revoke                                 Share           OK

  #  manage                                   Group           OK
  #  manage                                   Project         OK
  #  manage                                   Category    OK

  #  view                                     Event           OK

  #  create_saved_query                       SavedQuery      OK
  #  delete_saved_query                       SavedQuery      OK
  #  modify_saved_query                       SavedQuery      OK
  #  access_saved_query                       SavedQuery

  #  share_saved_query                        SavedQuery      OK
  #  revoke_saved_query_share                 SavedQueryShare OK
  #  view_dropbox_import_progress             DropboxManualImport

  def initialize(user, library)
    return if user.nil?

    if user.super_admin?
      can :manage, :all

      can :control_global_attribute_scope, Library

      # even superadmin has some excepions, they are related to other superadmins
      cannot :change_roles_of, Integer do |role|
        role == Employment::ROLES[:super_admin]
      end

      cannot :pause_or_restart_memberships, User do |u|
        # no one can pause or restart membership of a superadmin
        u.super_admin?
      end

      cannot :delete_memberships, User do |u|
        # no one can delete the membership of a superadmin
        u.super_admin?
      end
    end

    can :create_library, Library
    can :soft_delete_doc, DocumentBase # anyone. This is a change from 0.0.1

    if library

      ##############
      ### ANYONE ###
      ##############

      # anyone can create a saved query
      can :create_saved_query, SavedQuery

      can :edit, HideColumnConfiguration do |hcc|
        hcc.belongs_to_user?(user)
      end

      # either the share owner of the share receiver can revoke the share
      can :revoke_saved_query_share, SavedQueryShare do |sq_share|
        (sq_share.user == user) || sq_share.share_owner == user
      end

      # only the share owner of the share can modify the share
      can :modify_saved_query, SavedQuery do |sq|
        sq.has_a_share_owner? user
      end

      can :access_saved_query, SavedQuery do |sq|
        sq.shared_to?(user)
      end

      # only the share owner of the share can delete the share
      can :delete_saved_query, SavedQuery do |sq|
        sq.has_a_share_owner? user
      end

      # all users irrelevant of the role can download THEIR OWN docs or docs dhared to them (user stories 3.7 and 3.8)
      can :download, DocumentBase do |doc|
        doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
      end

      # all users irrelevant of the role can access the edit screen of files shared to them
      # unless the file is private
      can :access_doc_edit_screen, DocumentBase do |doc|
        doc.shared_to_and_not_frozen?(user)
      end

      # all users irrelevant of the role can access the view screen of files shared to them
      # unless the file is private
      can :access_doc_view_screen, DocumentBase do |doc|
        doc.shared_to_and_not_frozen?(user)
      end

      # all users irrelevant of the role can assign contacts to THEIR OWN docs (user stories 7.5 and 7.8 )
      can :assign_contacts, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can assign projects to THEIR OWN docs (user story 7.14 )
      can :assign_projects, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can assign document types to THEIR OWN docs (user story 7.28 )
      can :assign_categories, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can assign document dates to THEIR OWN docs (user story 7.19 )
      can :assign_document_dates, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      can :assign_payments, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      can :assign_document_amounts, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      can :assign_delivery_dates, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can assign document dates to THEIR OWN docs (user story 7.19 )
      can :change_time, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can change amount of THEIR OWN docs
      can :change_amount, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      can :change_currency, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can change amount of THEIR OWN docs
      can :reference, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can change amount of THEIR OWN docs
      can :booking_reference, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can assign tags to THEIR OWN docs (user story 7.22 )
      can :assign_tags, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can downgrade THEIR OWN docs (user story 7.17)
      can :downgrade, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # only for admin
      # can :change_privacy, DocumentBase do |doc|
      #   doc.authored_by?(user)
      # end

      can :change_booked, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      can :change_bookable, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # users can revoke their own shares
      can :revoke, Share do |share|
        share.share_owner == user
      end

      # all users irrelevant of the role can share THEIR OWN docs (user story 5.3)
      can :share, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users irrelevant of the role can share THEIR OWN docs to external users(user story 6.1)
      can :share_ad_hoc, DocumentBase do |doc|
        doc.authored_by?(user)
      end

      # all users can view their dropbox import progress
      can :view_dropbox_import_progress, DropboxManualImport do |import|
        import.user == user
      end

      ##############
      ### READER ###
      ##############

      if user.is_reader_for?(library)
        can :upload_versions, DocumentBase do |doc|
          doc.authored_by?(user)
        end

        can :rename_document, DocumentBase do |doc|
          doc.authored_by?(user)
        end

      end

      ##############
      ### EDITOR ###
      ##############

      if user.is_editor_for?(library)

        # can :batch_share_docs, DocumentBase
        can :batch_edit_docs, DocumentBase

        can :change_booked, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :change_bookable, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        # can :upload_new_files, DocumentBase

        can :downgrade, DocumentBase

        # can :upload_versions, DocumentBase do |doc|
        #   doc.shared_to?(user) || doc.authored_by?(user)
        # end

        can :rename_document, DocumentBase do |doc|
          doc.authored_by?(user)
        end

        # user stories 7.6 & 7.9
        can :assign_contacts, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.15
        can :assign_projects, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.29
        can :assign_categories, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :assign_document_dates, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :assign_payments, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :assign_document_amounts, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :assign_delivery_dates, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :change_time, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_currency, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_reference, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_dropbox_link, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_booking_reference, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.23
        can :assign_tags, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :access_admin_setup, Library

      end

      ##############
      ### AUTHOR ###
      ##############

      if user.is_author_for?(library)

        can :upload_new_files, DocumentBase
        can :upload_versions, DocumentBase

        can :control_global_attribute_scope, Library

        can :change_booked, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :change_bookable, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :link_documents, DocumentBase

        can :edit_document_amount_note, DocumentBase

        can :downgrade, DocumentBase

        can :batch_share_docs, DocumentBase
        can :batch_edit_docs, DocumentBase

        can :upload_versions, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :rename_document, DocumentBase do |doc|
          doc.authored_by?(user)
        end

        # user stories 7.6 & 7.9
        can :assign_contacts, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.15
        can :assign_projects, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        #  (user story 7.29 )
        can :assign_categories, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :assign_document_dates, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :assign_payments, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :assign_document_amounts, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :assign_delivery_dates, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :change_time, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_currency, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_reference, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_dropbox_link, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_booking_reference, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.23
        can :assign_tags, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 5.2
        can :share, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end
        can :view_public_share_link, DocumentBase

        can :access_invitations_screen, Library
        can :invite_users, Library
        can :resend_invitations, Library
        can :revoke_invitations, Library
        can :access_admin_setup, Library

        can :change_roles, Employment
        can :change_roles_of, Integer do |role|
          role != Employment::ROLES[:super_admin] &&
            role != Employment::ROLES[:admin] &&
            role != Employment::ROLES[:author]
        end

        can :manage, Project
        can :manage, Category
        can :manage, Contact
      end

      ####################
      ### COLLABORATOR ###
      ####################

      if user.is_collaborator_for?(library)

        can :upload_new_files, DocumentBase
        can :upload_versions, DocumentBase

        can :control_global_attribute_scope, Library

        can :change_booked, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :change_bookable, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :move_docs, DocumentBase

        can :link_documents, DocumentBase

        can :edit_document_amount_note, DocumentBase

        can :downgrade, DocumentBase

        can :batch_share_docs, DocumentBase
        can :batch_edit_docs, DocumentBase

        can :upload_versions, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user) || doc.authored_by?(user)
        end

        can :rename_document, DocumentBase do |doc|
          doc.authored_by?(user)
        end

        # user stories 7.6 & 7.9
        can :assign_contacts, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.15
        can :assign_projects, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        #  (user story 7.29 )
        can :assign_categories, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :assign_document_dates, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :assign_payments, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :assign_document_amounts, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :assign_delivery_dates, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.20
        can :change_time, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_currency, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_reference, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_dropbox_link, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        can :change_booking_reference, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 7.23
        can :assign_tags, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end

        # user story 5.2
        can :share, DocumentBase do |doc|
          doc.shared_to_and_not_frozen?(user)
        end
        can :view_public_share_link, DocumentBase

        can :access_invitations_screen, Library
        can :invite_users, Library
        can :resend_invitations, Library
        can :revoke_invitations, Library
        can :access_admin_setup, Library

        can :change_roles, Employment
        can :change_roles_of, Integer do |role|
          role != Employment::ROLES[:super_admin] &&
            role != Employment::ROLES[:admin] &&
            role != Employment::ROLES[:author]
        end

        can :manage, Project
        can :manage, Category
        can :manage, Contact
      end

      ##############
      ### ADMIN  ###
      ##############

      if user.is_admin_for?(library) && !user.super_admin?
        # can :manage, :all
        # only superadmin !
        # can :sign_in_as, Library

        can :control_global_attribute_scope, Library

        can :view_attribute_ids, Library

        can :batch_share_docs, DocumentBase
        can :batch_edit_docs, DocumentBase

        can :move_docs, DocumentBase

        can :link_documents, DocumentBase

        can :upload_new_files, DocumentBase
        can :upload_versions, DocumentBase
        can :rename_document, DocumentBase
        can :view_public_share_link, DocumentBase
        can :access_admin_setup, Library
        can :access_invitations_screen, Library
        can :invite_users, Library
        can :resend_invitations, Library
        can :revoke_invitations, Library
        can :pause_or_restart_memberships, Library
        can :pause_or_restart_memberships, User do |u|
          # no one can pause or restart membership of a superadmin
          !u.super_admin?
        end
        can :change_roles, Employment
        can :change_roles_of, Integer do |role|
          role != Employment::ROLES[:super_admin] && role != Employment::ROLES[:admin]
        end
        can :delete_memberships, User do |u|
          # no one can delete membership of a superadmin
          !u.super_admin?
        end
        can :delete_memberships, Library
        can :edit_library_profile, Library
        can :delete_library, Library

        can :view_all_library_docs_even_not_shared, DocumentBase

        can :delete_doc_for_real, DocumentBase
        can :manage, DeletionRequest
        can :manage, Group
        can :manage, Project
        can :manage, Category
        can :manage, Contact
        can :access_doc_edit_screen, DocumentBase # i.e. of all files
        can :access_doc_view_screen, DocumentBase # i.e. of all files

        can :assign_contacts, DocumentBase
        can :assign_projects, DocumentBase
        can :assign_categories, DocumentBase
        can :assign_document_dates, DocumentBase
        can :assign_payments, DocumentBase
        can :assign_document_amounts, DocumentBase
        can :edit_document_amount_note, DocumentBase
        can :assign_delivery_dates, DocumentBase
        can :change_time, DocumentBase
        can :change_currency, DocumentBase
        can :change_reference, DocumentBase
        can :change_dropbox_link, DocumentBase
        can :change_booking_reference, DocumentBase
        can :assign_tags, DocumentBase
        can :downgrade, DocumentBase
        can :change_privacy, DocumentBase
        can :change_booked, DocumentBase
        can :change_bookable, DocumentBase

        can :revoke, Share
        can :share, DocumentBase
        can :share_ad_hoc, DocumentBase
        can :manage_all_users, Library
        can :download, DocumentBase
        can :view, Event

        # Only admin and superadmin can share a saved query
        can :share_saved_query, SavedQuery
        can :revoke_saved_query_share, SavedQueryShare

      end
    end
  end
end
