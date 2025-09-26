module ApplicationHelper

  def global_scope_checkbox(obj, library)
    if library.global_attribute_scope && can?(:control_global_attribute_scope, Library)

      global = obj.new_record? || obj.library_id.blank?

      content_tag(:div,
        content_tag(:label,
          'attribute.field.global_scope'._,
          for: :global_scope,
          class: 'control-label'
        ) +
        content_tag(:div,
          check_box_tag(:global_scope, 1, global),
          class: 'controls'
        ),
        class: 'control-group'
      )
    end
  end


  def showing_public_document_in_a_library_different_from_the_document_library?(doc)
    @page_public_mode && doc && @current_library != doc.library
  end

  def libraries_to_which_moving_is_allowed
    CopyTask.libraries_to_which_moving_is_allowed(@current_user, @current_library)
  end

  def name_or_id_and_name(object)
    name = if can?(:view_attribute_ids, Library)
      '[' + object.id.to_s + '] ' + object.name
    else
      object.name
    end
  end

  def inline_helper(value, _id, url, label)
    content_tag(:div,

      tag(:input,
        :class => 'span2 editable-input',
        :value => value,
        :type  => 'text',
        'data-url' => url
      ) +

      content_tag(:button,
        label,
        class: 'btn btn-primary editable-submit',
        type: 'button'
      ),
      style: 'display: none',
      class: 'input-append control-group'
    ) +

    content_tag(:span,
      content_tag(:span,
        value,
        class: 'value-view'
      ) + ' ' +
      content_tag(:i, '', class: 'icon-pencil'),
      class: 'editable'
    )
  end

  def sq_share_quick_access_checkbox(sq_share)
    check_box_tag(
      :quick_access,
      1,
      sq_share.quick_access?,
      :class => 'quick-access-checkbox',
      'data-share-id' => sq_share.id,
      :id => sq_share.to_dom_id)
  end

  def render_readonly_tags(tags)
    tags.map{|t| content_tag(:span, t, class: 'tag free') }.join().html_safe
  end

  def render_money(val, render_nil_as_zero = false)
    Utilities.as_money val, render_nil_as_zero
  end

  def navigation_previous_doc_link(tab: nil)
    self.send(@next_previous_doc_link_method, @previous_doc,
      grid_state_id: @grid_state_id,
      gl: params[:gl],
      activate_tab:  tab
    )
  end

  def navigation_next_doc_link(tab: nil)
    self.send(@next_previous_doc_link_method,  @next_doc,
      grid_state_id: @grid_state_id,
      gl: params[:gl],
      activate_tab:  tab
    )
  end

  def gallery_or_grid_link
    if params[:gl]
      opts = @doc ? {page: @grid_state.page_of_doc(@doc, items_per_page = DOCS_PER_PAGE)} : {}
      gallery_path(@grid_state.id, opts)
    else
      if @doc
        @grid_state.fullpath_with_page_param_for_doc(@doc)
      else
        @grid_state.fullpath
      end
    end
  end

  def new_library_menu_item
    if @administered_libraries.size == 0 &&
        @non_administered_libraries.size == 0 &&
        can?(:create_library, Library) &&
        ! (controller_name == 'libraries' && action_name == 'index')
      content_tag(:li,
        link_to('libraries.create_your_library'._, libraries_path)
      )
    end
  end

  def library_categories(library)
    if library.global_attribute_scope
      library.categories_with_global
    else
      library.categories
    end.map{|pr| [pr.code_and_name, pr.id]}
  end

  def library_projects(library)
    library.projects_with_global.ordered_by_name.map{|pr| [pr.code_and_name, pr.id]}
  end

  def text_with_tooltip(text, tooltip, placement =  'top', other_classes = '')
    content_tag(:span,
      text,
      'data-toggle'=> 'tooltip',
      'data-placement'=> placement,
      'data-trigger' => 'hover',
      'title'=> tooltip,
      :class => "stooltip #{other_classes}"
    )
  end

  def current_user_or_adhoc
    @current_user_or_adhoc
  end

  def only_ad_hoc_user
    yield if @ah_user
  end

  def only_real_user
    yield if @current_user
  end

  def yes_no(val)
    if val
      '__yes'._ + (block_given? ?  yield.to_s : '')
    else
      '__no'._
    end
  end

  def ad_hoc_session?
    @ah_user
  end

  def original_image_file(doc, code = nil)
    content = content_tag(:div,
        link_to_file_on_s3(doc, image_tag(doc.url), code),
        class: 'file-thumb')

    content_tag(:div, content, class: 'thumbnail-or-dummy-icon')
  end

  def spinner_icon(_spinner)
    image_tag('fileupload/' + _spinner, class: 'spinner')
  end

  def spinner_icon400
    spinner_icon 'spinner-big.gif'
  end

  def spinner_icon256
    spinner_icon 'spinner_256.gif'
  end

  def spinner_icon128
    spinner_icon 'spinner_128.gif'
  end

  def reload_page
    content_tag(:span, nil, class: 'reload-page')
  end

  def thumbnail_or_dummy_icon(doc, format, opts = {})
    options = {
      show_popover: true,
      link_to: :remote_file,
      popover_format: :f4
    }.merge(opts) # or :view

    options[:from_gallery] = 1 if options[:from_gallery]

    content = if doc.has_thumbnail?(format)
      link_content = image_tag(doc.url_to_thumbnail(format))

      view_or_else = ->{
        link_opts = {class: 'add-grid-state-arg view-doc-link'}

        link_opts[:target] = '_new' if @doc

        link_to link_content,
          doc_path(doc,
            gl:            options[:from_gallery],
            grid_state_id: options[:grid_state_id]
          ),
          link_opts
      }

      link = case options[:link_to]
      when :remote_file
        link_to_file_on_s3(doc, link_content, options[:code])
      when :force_library_switch
        link_to link_content, open_doc_path(doc)
      when :view
        view_or_else.()
      else
        view_or_else.()
      end

      content_tag(:div, link, class: 'file-thumb')
    elsif doc.thumbnail_being_uploaded?(format)
      spinner = format == :f2 ? 'spinner_128.gif' : 'spinner_256.gif'

      content_tag(:div,
        # image_tag('fileupload/loading.gif'),
        image_tag('fileupload/' + spinner, class: 'spinner'),
        :class => 'file-thumb-loading',
        'data-doc-id' => doc.id,
        'data-format' => format
      )
    else

      link_content = image_tag(FiletypeResolver.icon_for_file(doc.name, format))

      link = case options[:link_to]
      when :remote_file
        link_to_file_on_s3(doc, link_content, options[:code])
      else
        link_to link_content, doc_path(doc, gl: options[:from_gallery], grid_state_id: options[:grid_state_id]), class: 'add-grid-state-arg view-doc-link'
      end

      content_tag(:div, link, class: 'file-icon')
    end

    html_opts = {'class' => 'thumbnail-or-dummy-icon'}

    if can?(:delete_doc_for_real, doc) && (doc.move_deletion_request_present? || doc.explicit_deletion_request_present?)
      html_opts['class'] += ' deletion_request_present'
    end

    if options[:show_popover] && format == :f2
      html_opts['class']         += ' doc-popover-trigger'
      html_opts['data-toggle']    = 'popover'

      if doc.has_thumbnail?(options[:popover_format])
        popover_content = doc.url_to_thumbnail(options[:popover_format])

        spinner = spinner_image_tag(options[:popover_format])

        html_opts['data-content'] = "<img data-init-done=\"0\" data-url=\"#{popover_content}\" src=\"#{spinner}\" />"

      else
        popover_content = FiletypeResolver.icon_for_file(doc.name, options[:popover_format])

        html_opts['data-content'] = "<img src=\"#{popover_content}\" />"
      end

    end

    content_tag(:div, content, html_opts)
  end

  def spinner_image_tag(format)
    spinner = format == :f2 ? 'spinner_128.gif' : 'spinner_256.gif'
    '/assets/fileupload/' + spinner
  end

  def dom_id_without_hash(dom_id)
    dom_id.sub(/^#/, '')
  end

  def to_select_with_null(list, label = nil, name_method = :name)
    [
      label.nil? ? [nil] : [label._, 'NULL']] +
      list.map{|pr| [pr.send(name_method), pr.id]}
  end

  def breadcrumb(hierarchy, additional_css_class: nil)
    content_for :breadcrumb do
      breadcrumb_internal(hierarchy, additional_css_class: nil)
    end
  end

  def breadcrumb_internal(hierarchy, additional_css_class: nil)
    content_tag(:ul,
      hierarchy.map{|page|
        active = ! page.is_a?(Array)
        content_tag(:li,
          if active
            h(page)
          else
            link_to(page[0], page[1]) + content_tag(:span, '/', class: 'divider')
          end,
          class: active ? 'active' : nil
        )
      }.join.html_safe,
      class: ['breadcrumb', additional_css_class].compact.join(' ')
    )
  end

  def view_button(link)
    link_to(
      content_tag(:i, '', class: 'icon-eye-open icon-black') + ' ' + 'view'._,
      link,
      class: 'btn btn-small delete-button add-grid-state-arg'
    )
  end

  def edit_button(link, additional_css_class = 'add-grid-state-arg')
    link_to(
      content_tag(:i, '', class: 'icon-pencil icon-black') + ' ' + 'edit'._,
      link,
      class: ['btn btn-small edit-doc-link', additional_css_class].compact.join(' ')
    )
  end

  def document_kind(doc)
    "document.kinds.#{doc.class}"._
  end

  def link_to_file_on_s3(doc, label = nil, code = nil)
    link_to(
      label || doc.public_name,
      doc_download_path(doc, code: code),
      target: '_blank'
    )
  end

  def link_to_version_of_file_on_s3(opts)
    options = opts.merge(version_object: nil, link_label: nil, version: nil, doc: nil)

    if opts[:version_object]
      link_to_version_of_file_on_s3 link_label: opts[:version_object].name,
                                    version: opts[:version_object].version,
                                    doc: opts[:version_object].document_base

    elsif opts[:link_label] && opts[:version] && opts[:doc]
      link_to(
          opts[:link_label],
          version_doc_download_path(
            opts[:doc],
            version: opts[:version]
          ),
          target: '_blank'
      )
    end
  end

  def change_library_context_link_ad_hoc(library)
    content_tag(
      :li,
      link_to(
        library.name,
        ah_context_switch_path(library.id),
        method: :put
      )
    )
  end

  def change_library_context_link(library)
    content_tag(
      :li,
      link_to(
        render_library_name_and_role(library, @current_user),
        context_path(library_id: library.id),
        method: :put
      )
    )
  end

  def delete_icon
    image_tag('ic_delete.png')
  end

  def resend_invitation_icon
    image_tag('email_go.png')
  end

  def render_date(date)
    return date if date.blank?
    format = date.is_a?(ActiveSupport::TimeWithZone) ? '%d-%m-%Y %H:%M' : '%d-%m-%Y'
    date.strftime(format)
    # l(date, :format => :long)
  end

  def prefill_user_if_ad_hoc(user)
    if @ah_user && resource.email.blank?
      user.email = @ah_user.email
    end
  end

  def prefill_user_if_invited(user)
    if session[:invitation] && (invitation = Invitation.find_by_code(session[:invitation]))
      user.name       = invitation.name
      user.email      = invitation.email
      user.invitation = invitation.code
    end
  end

  def error_class_for_field(form_buidler, field)
    if (object = form_buidler.object) &&
          object.errors &&
          (errors = object.errors[field]) &&
          ! errors.empty?
      @cached_error = if errors[0][0..0] == '^'
        errors[0][1..-1]
      else
        object.errors.full_message(field, errors[0])
      end
      'error'
    end
  end

  def error_message_for_field
    if @cached_error
      message = content_tag :span, @cached_error, class: 'help-inline auto-error'
      @cached_error = nil
      message
    end
  end

  def menu_item(item, url, controllers, access, context_required, access_restriction, start_tabindex_with)
    item = if (access == :private && ! user_signed_in?) || # not showing private pages for not logged in people
          (context_required == :context_required && ! @current_library) || # not showing pages depending on library context
          (access_restriction && ! access_restriction.())
      ''
    else
      klass = controllers.index(controller_name) ? 'active' :  nil
      link  = url.is_a?(String) ? url : send(url)
      start_tabindex_with += 1
      content_tag :li, link_to("navigation.#{item}"._, link, tabindex: start_tabindex_with), class: klass
    end

    [item, start_tabindex_with]
  end

  def attributes_submenu
    start_tabindex_with = 210
    [
      [:contacts, :contacts_path,     ['contacts'],   :private, :context_required, ->{can?(:manage, Contact)}],
      [:projects, :projects_path,     ['projects'],   :private, :context_required, ->{can?(:manage, Project)}],
      [:categories, :categories_path, ['categories'], :private, :context_required, ->{can?(:manage, Category)}]
    ].map do |item, url, controllers, access, context_required, access_restriction|
      item, start_tabindex_with = menu_item(item, url, controllers, access, context_required, access_restriction, start_tabindex_with)
      item
    end.compact.join('').html_safe
  end

  def menu
    start_tabindex_with = 200
    setup_link = @current_library ? library_path(@current_library) : :libraries_path
    [
      [:docs,     :docs_path,                 %w(docs galleries),            :private, :context_required, nil],
      [:docs,     :docs_path,                 %w(docs galleries), :public,  :context_required, ->{ ad_hoc_session? && ! @current_user}],

      [:folders,  :folders_path,    ['folders'],  :private, :context_required, nil],
      [:folders,  :folders_path,    ['folders'],  :public, :context_required, ->{ ad_hoc_session? && ! @current_user}],

      [:groups,   :groups_path,               ['groups'],         :private, :context_required, ->{can? :manage, Group}],

      [:logs,     :logs_path,                 ['logs'],           :private, :context_required, ->{can? :view,   Event}],
      [:setup,    setup_link,                 ['libraries'],      :private, nil,               nil]
    ].map do |item, url, controllers, access, context_required, access_restriction|
      item, start_tabindex_with = menu_item(item, url, controllers, access, context_required, access_restriction, start_tabindex_with)

      item
    end.compact.join('').html_safe
  end
end
