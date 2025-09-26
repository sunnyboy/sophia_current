# encoding: utf-8
module CheckCurrentLibraryMixin
  def check_current_library
    unless @current_library
      redirect_to libraries_path, alert: 'please_set_library'._
      false
    end
  end
end
