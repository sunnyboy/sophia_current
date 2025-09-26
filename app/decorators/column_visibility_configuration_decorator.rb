# encoding: utf-8
class ColumnVisibilityConfigurationDecorator < Draper::Decorator
  FIELDS_WITH_FILTERS = {
    hide_sender:                             'senders_documents.name',
    hide_recipient:                          'contacts.name',
    hide_public_name:                        'public_name',
    hide_document_date:                      'document_date',
    hide_project:                            'projects.code',
    hide_category:                           'categories.code',
    hide_imported_at:                        'imported_at',
    hide_filled:                             'filled',
    hide_bookable:                           'bookable',
    hide_booked:                             'booked',
    hide_paid:                               'paid',
    hide_tag:                                'tags.name',
    hide_reference:                          'reference',
    hide_size:                               'size',
    hide_total_amount_brutto:                'total_amount_brutto',
    hide_total_amount_netto:                 'total_amount_netto',
    hide_total_payment_date_amount:          'total_payment_date_amount',
    hide_explicit_deletion_request_present:  'explicit_deletion_request_present',
    hide_move_deletion_request_present:      'move_deletion_request_present'
  }

  FIELDS_WITHOUT_FILTERS = {
    hide_secret_access_code:  nil,
    hide_uploader:            'users.name'
  }

  ALL_FILTERS_REVERSED = FIELDS_WITH_FILTERS.merge(FIELDS_WITHOUT_FILTERS).reverse
  ALL_FILTERS_REVERSED.delete(nil)

  ALL_KEYS = FIELDS_WITH_FILTERS.keys + FIELDS_WITHOUT_FILTERS.keys

  def initialize(params, hcc)
    @column_usage = {}
    @hcc = hcc
    analyze params
    precalculate_visibility_for_all_columns
  end

  def title_for_configuration_window
    saved_query = if @hcc.column_configurable.is_a?(SavedQuery)
      @hcc.column_configurable
    elsif @hcc.column_configurable.is_a?(SavedQueryShare)
      @hcc.column_configurable.saved_query
    end

    if saved_query.nil?
      'docs.settings.settings'._
    else
      'docs.settings.settings_for_saved_query'._(sq: saved_query.name)
    end
  end

  def visible?(f)
    @styles_to_hide_if_required[f].nil?
  end

  def column_hidden_but_used?(f)
    self.column_used?(f) && !self.visible?(f)
  end

  def styles_to_hide_if_required(f)
    @styles_to_hide_if_required[f]
  end

  def column_used?(k)
    fail "no such column #{k}" unless @column_usage.key?(k)

    @column_usage[k]
  end

  def all_filter_columns_are_hidden?
    FIELDS_WITH_FILTERS.keys.all? { |f| !visible?(f) }
  end

  def column_shown_according_to_configuration?(f)
    ! (@hcc && @hcc.send(f))
  end

  def link_to_show_hidden_icon(f)
    if self.column_hidden_but_used?(f)
      h.link_to(
        h.text_with_tooltip(
          h.content_tag(:i, '', class: 'icon-eye-open'),
          'docs.settings.show_this_column'._,
          'right'
        ),
        '#',
        'data-filter-name' => f
      )
    end
  end

  private

  def precalculate_visibility_for_all_columns
    @styles_to_hide_if_required = {}
    (FIELDS_WITH_FILTERS.keys + FIELDS_WITHOUT_FILTERS.keys).each do |f|
      is_column_shown_according_to_configuration = column_shown_according_to_configuration?(f)

      @styles_to_hide_if_required[f] = if is_column_shown_according_to_configuration
        nil
      else
        { style: 'display: none' }
      end
    end
  end

  def analyze(params)
    if params[:docs] && filter_params = params[:docs][:f]
      FIELDS_WITH_FILTERS.each do |key, param_address|
        @column_usage[key] = filter_params[param_address]
        @column_usage[key] = nil if @column_usage[key] == '[]'
      end

      FIELDS_WITHOUT_FILTERS.each do |key, _param_address|
        @column_usage[key] = false
      end
    else
      @column_usage = Hash[* (ALL_KEYS).zip([nil] * ALL_KEYS.size).flatten]
    end

    if params[:docs] && (order_by = params[:docs][:order]) && ALL_FILTERS_REVERSED.key?(order_by)
      @column_usage[ALL_FILTERS_REVERSED[order_by]] = true
    end
  end
end
