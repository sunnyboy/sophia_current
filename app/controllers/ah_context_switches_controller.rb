# encoding: utf-8
class AhContextSwitchesController < AhBaseController
  def update
    if params[:id] && new_library = @libraries.index_by(&:id)[params[:id].to_i]
      session[:current_library_id] = new_library.id
      flash[:notice] = 'navigation.library_changed'._(library: new_library.name)
      redirect_to docs_path
    end
  end
end
