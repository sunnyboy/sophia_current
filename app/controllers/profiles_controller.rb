# encoding: utf-8
class ProfilesController < ApplicationController
  before_filter :authenticate_user!

  def search_available_users
    respond_to do |format|
      format.json do
        if @current_library

          @all_employments_of_current_library = @current_library.find_matching_employments(params[:s]).reject { |empl| empl == @current_employment }
          render json: @all_employments_of_current_library.map { |u| [u.id, u.name] }
        else
          render json: []
        end
      end
    end
  end

  def search_available_groups
    respond_to do |format|
      format.json do
        if @current_library
          all_groups_of_current_library = @current_library.find_matching_groups(params[:s])
          render json: all_groups_of_current_library.map { |u| [u.id, u.name] }
        else
          render json: []
        end
      end
    end
  end

  def edit
    @user = current_user
  end

  def validate_email
    respond_to do |format|
      format.json do
        response = case EmailValidation.validate(params[:email], current_user)
        when :invalid
          ['error', 'emails.invalid'._]
        when :unchanged
          ['unchanged']
        when :taken
          ['error', 'emails.taken'._]
        when :valid
          ['valid', 'emails.we_will_send_confirmation'._]
        end

        render json: response
      end
    end
  end

  def revert_email
    current_user.unconfirmed_email = nil
    current_user.confirmation_sent_at = nil
    current_user.save
    redirect_to :back, notice: 'emails.reverted'._
  end

  def update
    @user = current_user

    if params[:user]
      @user.name = params[:user][:name]
      @user.email = params[:user][:email]
      @user.telephones_attributes = params[:user][:telephones_attributes] || []
      @user.addresses_attributes = params[:user][:addresses_attributes] || []

      no_unconfirmed_email_present_before_saving = @user.unconfirmed_email.blank?

      password_changed = false

      unless params[:user][:password].blank?
        @user.password = params[:user][:password]
        @user.password_confirmation = params[:user][:password_confirmation]
        password_changed = true
      end

      if @user.save

        if no_unconfirmed_email_present_before_saving && @user.unconfirmed_email
          flash[:info] = 'emails.updated_with_email_modification'._
        elsif password_changed
          flash[:notice] = 'profiles.updated_with_password'._
        else
          flash[:notice] = 'profiles.updated'._
        end

        if password_changed
          sign_in @user, bypass: true
        end

      else
        flash.now[:alert] = 'fix_errors'._
        render 'edit'
        return
      end

    end

    redirect_to edit_profile_path
  end

  private

  def init_autoshare_assignment_lists_for_employments
    if @current_library

      @share_to_employments = @current_employment.share_to_employments.no_ad_hoc

      @all_employments_of_current_library = @current_library.employments.no_ad_hoc.reject { |empl| empl == @current_employment }

      @all_employments_of_current_library -= @share_to_employments

      @select_size = [[@all_employments_of_current_library.size, @share_to_employments.size].max, 11].min

    else
      @all_employments_of_current_library = @share_to_employments = []
    end
  end

  def init_autoshare_assignment_lists_for_groups
    if @current_library

      @share_to_groups = @current_employment.share_to_groups

      @all_groups_of_current_library = @current_library.groups - @share_to_groups

      @select_size_groups = [[@all_groups_of_current_library.size, @all_groups_of_current_library.size].max, 11].min

    else
      @all_groups_of_current_library = @all_groups_of_current_library = []
    end
  end
end
