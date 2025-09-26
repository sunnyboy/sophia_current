# encoding: utf-8
class ApplicationController < ActionController::Base
  include ContextSwitchMixin

  protect_from_forgery

  # http_basic_authenticate_with name: "sophia", password: "sophiatest"

  before_filter :init_locale
  before_filter :try_to_load_ad_hoc_session
  before_filter :init_library_context
  before_filter :set_timezone

  rescue_from CanCan::AccessDenied do |_exception|
    where_to = @current_user_or_adhoc ? root_path : new_user_session_path
    redirect_to where_to, alert: 'access_denied'._
  end

  def after_sign_out_path_for(_resource_or_scope)
    new_user_session_path
  end

  def current_ability
    # instead of Ability.new(current_user)
    @current_ability ||= Ability.new(@current_user_or_adhoc, @current_library)
  end

  protected

  def init_locale
    if current_user
      session[:lang] = current_user.language
    end

    session[:lang] ||= Rails.configuration.i18n.default_locale

    I18n.locale = session[:lang]
  end

  def init_library_context
    if current_user
      @administered_libraries, @non_administered_libraries = load_administered_and_non_administered_libraries_for(current_user)
      all_libraries = @administered_libraries + @non_administered_libraries

      @_administered_libraries_with_current_library     = @administered_libraries.clone
      @_non_administered_libraries_with_current_library = @non_administered_libraries.clone

      # Library present in the session
      if session[:current_library_id] && (library = Library.find_by_id(session[:current_library_id]))
        # User has access to the library
        if current_employment = current_user.employment_for(library)
          # User's participation in the library has been paused: throw him out
          if current_employment.paused?
            logger.debug("library context: user's participation in library #{library.name} was paused while he was in the session")
            remove_library_context
            redirect_to '/', alert: 'access_to_library_paused'._(library: library.name)
            false
          # User's participation is OK: load the library
          else
            logger.debug("library context: taking library from session: #{library.name}")
            load_found_library_context library, current_employment
          end

        # User's participation in the library has been stopped: throw him out
        else
          logger.debug("library context: user's participation in library #{library.name} was deleted while he was in the session")
          remove_library_context
          redirect_to libraries_path, alert: 'lost_access_to_library'._(library: library.name)
          false
        end

      # No library in the session, but the user belongs to just one library: we load this library
      elsif all_libraries.size == 1 && (library = all_libraries[0]) && current_employment = current_user.employment_for(library)
        logger.debug("library context: loading the only library of the user: #{library.name}")
        load_found_library_context library, current_employment
      end
    end
  end

  def try_to_load_ad_hoc_session
    if current_user
      @current_user_or_adhoc = current_user
    else
      if session[:ad_hoc_session] && @ah_user = User.find_by_id(session[:ad_hoc_session])
        @current_user_or_adhoc = @ah_user
        @current_library = Library.find_by_id(session[:current_library_id])
        @current_employment = @ah_user.employment_for(@current_library)
        @libraries = @ah_user.libraries - [@current_library]
      end
    end
  end

  def set_timezone
    if @current_user_or_adhoc && ! @current_user_or_adhoc.time_zone.blank?
      Time.zone = current_user.time_zone = @current_user_or_adhoc.time_zone
    end
  end

  def authenticate_user_or_ad_hoc!
    unless @current_user_or_adhoc
      if request.get?
        session[:failed_access_url] = request.path
      end
      fail CanCan::AccessDenied.new
    end
  end

  def authenticate_user!
    unless @current_user
      if request.get?
        session[:failed_access_url] = request.path
      end
      fail CanCan::AccessDenied.new
    end
  end

  def authenticated_or_ad_hoc
    if @current_user_or_adhoc
      yield
    end
  end

  def current_library_non_adhoc_users_without_current_user_and_the_given_users(other_users)
    exclude = other_users.map(&:id)
    exclude << @current_user_or_adhoc.id if @current_user_or_adhoc
    @current_library.users.non_ad_hoc.includes(:employments).where('users.id not in (?)', exclude)
  end

  def after_sign_in_path_for(user)
    session[Doc::LinkRedirectsController::KEY] = {}

    if session[:failed_access_url]
      goto = session[:failed_access_url]
      session[:failed_access_url] = nil

      if lib = library_after_login(user)
        forced_context_switch_to lib
      end

      return goto
    end

    unless user.setup_done?
      LogWorker.program @current_library, '1st_log_in', subject: user

      user.update_attribute :setup_done, true

      user.try_to_copy_shares_if_ad_hoc_user_exists_with_the_same_email!
    end

    if lib = library_after_login(user)
      forced_context_switch_to lib
      docs_path
    else
      '/'
    end

    # if user.last_page_before_sign_out?
    #   url = user.last_page_before_sign_out.clone
    #   user.update_attribute :last_page_before_sign_out, nil
    #   url
    # else
    #   libraries_path
    # end
  end

  private

  def load_library_of_an_object(object)
    if @current_user_or_adhoc && (lib = object.library) && @current_user_or_adhoc.is_employed_at?(lib)

      logger.debug("library context: load_library_of_an_object for #{lib.name}")
      forced_context_switch_to lib

    end
  end

  def try_to_load_library_of_an_object_and_redirect_if_failed(object)
    load_library_of_an_object object

    if @current_library == object.library
      true
    else
      redirect_to '/', alert: 'cannot_access_library'._(library: object.library.name)
      false
    end
  end

  def library_after_login(user)
    if user.last_library
      user.last_library
    elsif ! @administered_libraries.blank?
      @administered_libraries[0]
    elsif ! @non_administered_libraries.blank?
      @non_administered_libraries[0]
    end
  end
end
