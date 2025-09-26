# encoding: utf-8
# Maybe it is not needed

module AdHocAccessCheckMixin
  private

  def kill_ah_session
    session[:ad_hoc_session] = nil
  end

  def prevent_normal_users
    if current_user
      redirect_to libraries_path
      return false
    end
  end

  def only_ad_hoc_session!
    unless @ah_user
      redirect_to libraries_path
      return false
    end
  end
end
