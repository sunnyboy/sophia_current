# encoding: utf-8
# AD-HOC USER:
# 4)  Link to a document while not in session
# 5)  Link to a document while in session in the same library
# 6)  Link to a document while in session but not in the same library

class AhSessionsController < ApplicationController
  include AdHocAccessCheckMixin

  before_filter :prevent_normal_users

  def create
    if params[:code] &&
       params[:user_id] &&
       params[:id] &&
       (doc = DocumentBase.find(params[:id])) &&
       share = Share.where(ad_hoc_code: params[:code])
               .where(document_id: doc.id)
               .where(user_id: params[:user_id]).find(:first)

      user     = share.user
      document = share.document
      library  = document.library

      user.invitations_received.pending.for_library(library).each do |inv|
        inv.arrived_to_site_at = Time.zone.now
        inv.finalize!(user)
      end

      session[:ad_hoc_session] = user.id

      LogWorker.program library, 'start_ad_hoc_session', subject: user

      context_switch_if_needed library

      redirect_to doc_path(document)
    else
      redirect_to libraries_path
    end
  end
end
