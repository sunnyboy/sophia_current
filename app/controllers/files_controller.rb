# encoding: utf-8
class FilesController < ApplicationController
  before_filter :authenticate_user!

  def index
  end
end
