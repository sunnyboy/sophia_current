# encoding: utf-8
class  Doc::ReadonlyProjectsController < ApplicationController
  include InitDocMixin

  before_filter :init_parent

  def index
    render partial: 'docs/edit/readonly_projects'
  end
end
