# encoding: utf-8
module BatchEditHelper
  def batch_edit_enabler_checkbox(field)
    name = "on[#{field}]"

    hidden_field_tag(name, 0) +
      check_box_tag(name,
                    1,
                    false,
                    :id             => "#{field}-on",
                    :class          => 'batch-edit-enabler-checkbox stooltip',
                    'data-toggle'   => 'tooltip',
                    'data-trigger'  => 'hover',
                    'title'         => 'batch_editing.tooltip'._
      )
  end
end
