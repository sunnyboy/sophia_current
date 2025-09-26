# encoding: utf-8
# Maybe it is not needed
# neither AdHocAccessCheckMixin

class AhBaseController < ApplicationController
  include AdHocAccessCheckMixin

  before_filter :prevent_normal_users

  before_filter :only_ad_hoc_session!
end
