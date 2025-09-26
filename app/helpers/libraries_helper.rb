# encoding: utf-8
module LibrariesHelper
  def library_menu_item(library)
    klass = library == @library ? 'active' : nil
    content_tag(:li,
                link_to(library_name_and_role(library, current_user).html_safe, library_path(library)),
                class: klass)
  end

  def delete_library(library, tabindex = nil)
    link_to(
      content_tag(:i, '', class: 'icon-trash icon-white') + ' ' + 'libraries.delete'._,
      library_path(library),
      class: 'btn btn-danger delete-button',
      method: :delete,
      tabindex: tabindex,
      confirm: 'libraries.delete_confirm'._
    )
  end

  def active_class_for_setup_tab(tab_name)
    if @active_tab
      tab_name == @active_tab ? 'active' : nil
    else
      if @first_tab_for_setup_tabset
        if @first_tab_for_setup_tabset == tab_name # active_class_for_setup_tab is triggered 2 times:
                        # for the tab and for the tab pane, so by this we are making sure active_class_for_setup_tab
                        # returns 'active' correctly for the second time when it is called for the tab pane
          'active'
        end
      else
        @first_tab_for_setup_tabset = tab_name
        'active'
      end
    end
  end
end
