# encoding: utf-8
class  PhotoUploadsController < ApplicationController
  before_filter :init_parent

  skip_before_filter :verify_authenticity_token

  def index
    render nothing: true
  end

  def create
    authorize! :manage, Contact

    uploaded_file = params[:file]

    filename     = uploaded_file.original_filename
    tempfile     = uploaded_file.tempfile

    @contact.update_thumbnail tempfile.path, filename

    @contact.save

    render json: {
      url: @contact.web_path(:f2),
      key: @contact.thumbnail_key
    }
  end

  protected

  def init_parent
    @contact = if params[:contact_id] == 'new_contact'
      TemporaryThumbnailHolder.new(@current_user)
    else
      @current_library.contacts.find(params[:contact_id])
    end
  end
end
