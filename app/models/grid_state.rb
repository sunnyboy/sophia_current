# encoding: utf-8
class GridState < ActiveRecord::Base
  class WiceGridSqlCallParameters < Struct.new(:conditions, :order, :joins, :includes)
    def initialize(params)
      super(params[:conditions], params[:order], params[:joins], params[:include])
    end

    def order_with_id_as_second_order_by_as
      order ? order + ', `documents`.`id`' : order
    end

    def to_s
      {
        conditions: conditions,
        order:      order,
        joins:      joins,
        includes:   includes
      }.inspect
    end
  end

  serialize :sql
  serialize :ids

  attr_accessible :employment_id, :employment, :fullpath, :sql, :ids

  belongs_to :employment, inverse_of: :grid_states

  before_save :update_hashes

  belongs_to :last_viewed_document, class_name: 'DocumentBase'

  HASH_TABLE = {
    fullpath: :fullpath_hash,
    sql:      :sql_hash,
    ids:      :ids_hash
  }

  class << self
    def hit(employment, fullpath, call_params)
      fullpath = strip_fullpath_of_page_parameter fullpath

      fullpath_hash = hash_string(fullpath)

      gs = employment.grid_states.where(fullpath_hash: fullpath_hash).find(:first)

      if gs.nil?
        gs = self.new(employment: employment, fullpath: fullpath)
        gs.save
      end

      gs.hit(call_params)
      gs
    end

    def enter_navigation(id)
      if gs = self.where(id: id).find(:first)
        gs.enter_navigation
      end
    end
  end

  def hit(call_params)
    self.sql = call_params
    self.save
  end

  def enter_navigation
    params = self.sql

    self.ids = DocumentBase
      .joins(params.joins)
      .includes(params.includes)
      .where(params.conditions)
      .order(params.order_with_id_as_second_order_by_as).pluck(:id).uniq

    self.save

    self
  end

  def count
    self.ids.count
  end

  def position_of(doc)
    position_of_doc_id(doc.id)
  end

  def position_of_doc_id(doc_id)
    self.ids.index(doc_id)
  end

  def page_of_position(position, items_per_page)
    position.div(items_per_page) + 1
  end

  def page_of_doc(doc, items_per_page = DOCS_PER_PAGE)
    page_of_doc_id(doc.id, items_per_page)
  end

  def page_of_doc_id(doc_id, items_per_page)
    page_of_position(position_of_doc_id(doc_id), items_per_page)
  end

  def fullpath_with_page_param_for_doc(doc)
    fullpath_with_page_param_for_doc_id doc.id
  end

  def fullpath_with_page_param_for_doc_id(doc_id, items_per_page = DOCS_PER_PAGE)
    page = page_of_doc_id(doc_id, items_per_page)
    fullpath_for_page page, items_per_page
  end

  def fullpath_for_page(page, _items_per_page = DOCS_PER_PAGE)
    GridState.add_page_parameter_to_fullpath(self.fullpath, page)
  end

  def remember_last_viewed_document!(doc)
    if self.ids && position_of(doc)
      self.last_viewed_document = doc
      self.save
    end
  end

  def previous_id(doc, position_of_doc = nil)
    position_of_doc ||= position_of(doc)

    if position_of(doc) == 0
      nil
    else
      self.ids[position_of_doc - 1]
    end
  end

  def next_id(doc, position_of_doc = nil)
    position_of_doc ||= position_of(doc)

    if position_of(doc) == self.count - 1
      nil
    else
      self.ids[position_of_doc + 1]
    end
  end

  def previous_doc(doc, position_of_doc = nil)
    if _previous_id = previous_id(doc, position_of_doc)
      DocumentBase.where(id: _previous_id).find(:first)
    end
  end

  def next_doc(doc, position_of_doc = nil)
    if _next_id = next_id(doc, position_of_doc)
      DocumentBase.where(id: _next_id).find(:first)
    end
  end

  protected

  def update_hashes
    HASH_TABLE.each do |field, hash_field|
      field_value = self.send(field)

      new_hash = field_value.blank? ? '' : GridState.hash_string(field_value)

      self.send("#{hash_field}=", new_hash)
    end
  end

  class << self
    def strip_fullpath_of_page_parameter(fullpath)
      fullpath
        .sub(/[&\?]docs%5Bpage%5D=\d*$/, '')
        .sub(/\?docs%5Bpage%5D=\d*&/, '?')
        .sub(/&docs%5Bpage%5D=\d*&/, '&')
    end

    def add_page_parameter_to_fullpath(fullpath, page_number)
      stripped = strip_fullpath_of_page_parameter(fullpath)

      page_number_fragment = "docs%5Bpage%5D=#{page_number}"
      separator = stripped.index('?') ? '&' : '?'

      "#{stripped}#{separator}#{page_number_fragment}"
    end

    def hash_string(field_value)
      field_value_string = field_value.to_s

      Digest::MD5.hexdigest(field_value_string)
    end
  end
end

# == Schema Information
#
# Table name: grid_states
#
#  id                      :integer          not null, primary key
#  employment_id           :integer
#  fullpath                :text
#  fullpath_hash           :string(255)
#  sql                     :text(2147483647)
#  sql_hash                :string(255)
#  ids                     :text(2147483647)
#  ids_hash                :string(255)
#  last_accessed_at        :datetime
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  last_viewed_document_id :integer
#
