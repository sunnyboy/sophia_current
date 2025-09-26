# encoding: utf-8
module ContextSwitchMixin
  def load_administered_and_non_administered_libraries_for(user)
    if user.super_admin?
      [Library.all, []]
    else
      [user.administered_libraries.clone, user.non_administered_libraries.clone]
    end
  end

  def load_found_library_context(library, current_employment = nil)
    session[:current_library_id] = library.id
    @current_library = library
    @current_employment = current_employment
    already_matched = false
    if @administered_libraries && @non_administered_libraries
      @administered_libraries.reject! { |c| (c == @current_library) && already_matched = true }
      @non_administered_libraries.reject! { |c| c == @current_library } unless already_matched
    end
  end

  def forced_context_switch_to(library)
    logger.debug("library context: forced library context change to: #{library.name}")
    if @current_user_or_adhoc
      @administered_libraries, @non_administered_libraries = load_administered_and_non_administered_libraries_for(@current_user_or_adhoc)
    end
    load_found_library_context library
    if @current_user_or_adhoc
      @current_employment = @current_user_or_adhoc.employment_for(library)
    end
  end

  def context_switch_if_needed(library_to_switch_to)
    if session[:current_library_id]
      unless session[:current_library_id].to_i == library_to_switch_to.id
        forced_context_switch_to library_to_switch_to
        flash[:notice] = 'navigation.library_changed'._(library: library_to_switch_to.name)
      end
    else
      forced_context_switch_to library_to_switch_to
    end
  end

  def remove_library_context
    logger.debug('library context: forced removing of library context')
    session[:current_library_id] = nil
    @current_library = nil
    @current_employment = nil
    @administered_libraries, @non_administered_libraries = load_administered_and_non_administered_libraries_for(@current_user_or_adhoc)
  end
end
