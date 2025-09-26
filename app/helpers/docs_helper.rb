# encoding: utf-8
module DocsHelper

  def there_are_contacts?
    @current_library.contacts.count > 0 || (@current_library.global_attribute_scope && Contact.global.count > 0 )
  end

  def there_are_categories?
    @current_library.categories.count > 0 || (@current_library.global_attribute_scope && Category.global.count > 0 )
  end

  def there_are_projects?
    @current_library.projects.count > 0 || (@current_library.global_attribute_scope && Project.global.count > 0 )
  end


  def ids_remembered_as_selected(user, grid)
    on_this_page = grid.current_page_records.map { |doc| doc.id.to_s }

    remembered_as_selected = SelectedDocs.remembered(user.id)

    (remembered_as_selected & on_this_page).to_json
  end

  # = save_sq_button f, @free_mode, @current_library
  def save_sq_button(form, free_mode, library)
    label = (free_mode ? 'saved_queries.save_as' : 'saved_queries.save_as_query')._

    button_tag(
      label,
      class: 'btn disabled',
      id:    'sq-save-button'
    ) +
      (form.text_field :name,
                       'autocomplete'              => 'off',
                       'data-validity-on-error'    => 'onDuplicateSQName',
                       'data-validity-on-validity' => 'onValidSQName',
                       'data-validity-library-id'  => (library.id),
                       'data-validity-check-url'   => '/saved_queries.json',
                       'data-original-value'       => '',
                       'data-element-to-hide-show' => 'category-picker',
                       'data-button-before'        => '1',
                       :class                      => 'field-aware-of-its-original-value sq-name checking-validity-on-fly'
      )
  end

  def toggle_filters_button_state
    @current_employment.filters_visible ? 'pressed-btn' : nil
  end

  def filters_visibility
    @current_employment.filters_visible ? nil : 'display: none'
  end

  def styles_for_qa_block
    if @current_employment.qa_visible
      'left: 0px; top: 170px; width: 400px; height: auto;'
    else
      'left: -380px; top: 270px; width: 400px;'
    end
  end

  def open_flag_for_qa_block
    @current_employment.qa_visible ? 1 : 0
  end

  def style_for_qa_block_right_arrow
    @current_employment.qa_visible ? 'display: none' : 'display: block'
  end

  def style_for_qa_block_left_arrow
    @current_employment.qa_visible ? 'display: block' : 'display: none'
  end

  def recipients(doc, allowed = 23, force_loading = true)
    contacts doc, :recipients, allowed, force_loading
  end

  def senders(doc, allowed = 23, force_loading = true)
    contacts doc, :senders, allowed, force_loading
  end

  def contacts(doc, which_contact, allowed = 23, force_loading = true)
    klasses = 'label label-info'
    doc.send(which_contact, force_loading).map do |contact|
      contact_name = contact.name
      if contact_name.size > allowed
        text_with_tooltip contact_name.truncate(allowed), contact_name, nil, klasses
      else
        content_tag(:span, contact_name, class: klasses)
      end
    end.join(' ').html_safe
  end

  def show_hide_column_setting(hcc, field)
    field_name = "hcc[#{field}]"
    content_tag(
      :label,
      (
        hidden_field_tag(field_name,  0) +
        check_box_tag(field_name, 1, !hcc.send(field),  id: field) +
        "docs.settings.#{field}"._
      ).html_safe,
      class: 'checkbox inline'
    )
  end

  def truncate_name(name, allowed = 23)
    if name.size > allowed && name.split.map(&:size).max > allowed
      text_with_tooltip name.truncate(allowed), name
    else
      name
    end
  end

  def truncate_with_tooltip(name, allowed, tooltip_placement = 'top')
    if name.size > allowed
      text_with_tooltip(name.truncate(allowed), name, tooltip_placement)
    else
      name
    end
  end

  def document_delete_button(tabindex)
    comeback = if @grid_state
      if @previous_doc
        navigation_previous_doc_link
      elsif @next_doc
        navigation_next_doc_link
      else
        gallery_or_grid_link
      end
    end

    if can?(:delete_doc_for_real, @doc) || can?(:soft_delete_doc, @doc)
      link_to(
        content_tag(
          :i,
          '',
          class: 'icon-trash icon-white'
        ) +
        ' ' +
        'delete'._,
        doc_path(@doc, cb: comeback),
        class:    'btn btn-danger delete-button',
        method:   :delete,
        confirm:  'docs.delete_confirm'._,
        tabindex: tabindex
      )
    end
  end

  def secret_access_code_field(doc, opts = {})
    text_field_tag(:secret_access_code, pub_url(doc, doc.secret_access_code), class: 'secret-access-code', tabindex: opts[:tabindex])
  end

  def clip_button(opts = {})
    button_tag(image_tag('/images/clipboard.png'), class: 'btn clip-button', tabindex: opts[:tabindex], title: 'clipboard.click_me'._)
  end

  def secret_access_code_field_with_clip_button(doc, opts = {})
    content_tag :div, secret_access_code_field(doc, opts) + clip_button(opts), class: 'input-append'
  end

  def try_to_force_utf8_of_content(doc)
    begin
      str = doc.file_content.content.clone
      str.force_encoding('UTF-8')
      # str.to_html.html_safe
    rescue ArgumentError
      str = doc.file_content.content
      # str.to_html.html_safe
    end

    str
      .gsub(/</, '&lt;')
      .gsub(/>/, '&gt;')
      .gsub(/\n/, '<br>').html_safe
  end

  def all_payment_types
    [nil] + PaymentType.for_library(@current_library).map { |payment_type| [payment_type.name, payment_type.id] }
  end

  def back_to_docs_link
    if @grid_state
      gallery_or_grid_link
    else
      docs_path
    end
  end

  def sq_name(share, name)
    klass = share.share_owner?(@current_user_or_adhoc) ? nil : 'shared-sq'

    name_with_count = "#{name} (#{share.count})"

    content_tag(:span, name_with_count.html_safe, class: klass)
  end

  def sq_name_with_counts(share, current_sq)
    sq = share.saved_query

    truncated_name = truncate(sq.name, length: 25)

    name_with_count = "#{truncated_name} (#{share.count}/#{sq.count})"

    path = if @doc # if @doc is present that means we are in the doc picker
      saved_query_path(sq, doc_id: @doc.id)
    else
      saved_query_path(sq)
    end

    name_with_link = link_to_unless(sq == current_sq, name_with_count, path)

    klass = share.share_owner?(@current_user_or_adhoc) ? nil : 'shared-sq'

    content_tag(:span, name_with_link, class: klass)
  end

  def filter_state_class(sq, filter)
    sq && sq.filter_modified?(filter) ? 'modified-filter' : nil
  end

  def visibility_for_filter_modified_label(sq, filter)
    if sq
      sq.filter_modified?(filter) ? nil : 'display: none'
    end
  end

  def modification_message(sq, filter)
    if sq
      visibility_style = visibility_for_filter_modified_label(sq, filter)

      reverted_params = sq.reset_params_for(filter, params)

      content_tag(:div,

                  content_tag(:span, 'saved_queries.modified'._,
                              class: 'help-inline',
                              style: visibility_style) +
                  link_to(
                    text_with_tooltip(
                      content_tag(:i, '', class: 'icon-refresh icon-black'),
                      'saved_queries.revert_filter'._,
                      'right'
                    ),
                    reverted_params,
                    class: 'btn btn-mini revert-button',
                    style: visibility_style),

                  class: 'modification-block')

    end
  end

  def with_deleted_ones_present_in_query(current_library, sq, meth)
    associated_objects = current_library.send(meth)

    if sq
      (associated_objects + sq.send(meth).with_deleted).uniq
    else
      associated_objects
    end
  end

  def projects_with_deleted_ones_present_in_query(current_library, sq)
    with_deleted_ones_present_in_query current_library, sq, :projects
  end

  def categories_with_deleted_ones_present_in_query(current_library, sq)
    with_deleted_ones_present_in_query current_library, sq, :categories
  end

  # !!!
  def amount(doc, meth = :amount)
    number_to_currency doc.send(meth), unit: doc.currency + ' '
  end

  def shared_to_user_name(share, current_user)
    (share.user.name +
      (share.ad_hoc? ? '' : " &lt;#{share.user.email}&gt;")
    ).html_safe +
      if share.ad_hoc?
        ' '.html_safe + content_tag(:span, 'ad_hoc_shares.ad_hoc'._, class: 'label label-inverse')
      else
        ''
      end +
      if current_user != share.share_owner
        ''
      elsif share.created_thanks_to_automatic_group_sharing?
        share_label 'groups.group'._ + ' ' + share.auto_group_sharing.group.name, 'info'
      elsif share.auto_user_sharing
        share_label 'shares.auto'._, 'success'
      else
        ''
      end.html_safe
  end

  def shared_by_user_name(share, current_user)
    if current_user == share.share_owner
      content_tag :span, 'you'._, class: 'label label-info'
    else
      share.share_owner.try(:name)
    end
  end

  def share_label(text, css_class)
    ' ' +
      link_to(
        content_tag(:span, text, class: "label label-#{css_class}"),
        edit_profile_path)
  end
end
