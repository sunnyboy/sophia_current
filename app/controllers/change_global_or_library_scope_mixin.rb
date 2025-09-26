# encoding: utf-8
module ChangeGlobalOrLibraryScopeMixin

  def change_global_or_library_scope(object)
    if @current_library.global_attribute_scope && can?(:control_global_attribute_scope, Library)
      object.library = params[:global_scope] ? nil : @current_library
    end
  end

end
