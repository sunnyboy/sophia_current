# encoding: utf-8
module CheckAccessForAjaxActionMixin
  def check_access_for_ajax_action(ability)
    if can?(ability, @doc) && @doc.library == @current_library
      yield
    else
      render json: false, status: :unauthorized
      false
    end
  end
end
