# encoding: utf-8
class DocumentDecorator < Draper::Decorator
  delegate_all

  class << self
    def filled_custom_filter
      @filled_custom_filter ||= DocumentFile::FILLED.keys.map { |code| [filled_code_to_label(code), code] }
    end

    def paid_custom_filter
      @paid_custom_filter ||= DocumentFile::PAID.keys.map { |code| [paid_code_to_label(code), code] }
    end

    def bookable_custom_filter
      @bookable_custom_filter ||= DocumentFile::BOOKABLE.keys.map { |code| [bookable_code_to_label(code), code] }
    end

    def booked_custom_filter
      @booked_custom_filter ||= DocumentFile::BOOKED.keys.map { |code| [booked_code_to_label(code), code] }
    end

    def filter_to_autocompletion(list)
      list.map do|label, id|
        localized = label._
        { id: id, name: localized, value: localized }
      end
    end

    def localized_filled_custom_autocompletion
      filter_to_autocompletion filled_custom_filter
    end

    def localized_bookable_custom_autocompletion
      filter_to_autocompletion bookable_custom_filter
    end

    def localized_booked_custom_autocompletion
      filter_to_autocompletion booked_custom_filter
    end

    def localized_paid_custom_autocompletion
      filter_to_autocompletion paid_custom_filter
    end

    def normalize_code(int_code)
      int_code = int_code.to_i if int_code.is_a?(String)

      unless int_code.is_a?(Integer)
        int_code = int_code ? 1 : 0
      end
      int_code
    end

    def code_to_label(int_code, source, prefix)
      int_code = normalize_code(int_code)
      fail "no such booked code: #{int_code}" unless source.key?(int_code)

      "documents.badges.#{prefix}.#{source[int_code]}"
    end

    def filled_code_to_label(int_code)
      code_to_label(int_code, DocumentFile::FILLED, 'filled')
    end

    def bookable_code_to_label(int_code)
      code_to_label(int_code, DocumentFile::BOOKABLE, 'bookable')
    end

    def booked_code_to_label(int_code)
      code_to_label(int_code, DocumentFile::BOOKED, 'booked')
    end

    def paid_code_to_label(int_code)
      code_to_label(int_code, DocumentFile::PAID, 'paid')
    end

    def some_code_to_label(int_code, which)
      case which
      when :filled
        filled_code_to_label(int_code)
      when :booked
        booked_code_to_label(int_code)
      when :bookable
        bookable_code_to_label(int_code)
      when :paid
        paid_code_to_label(int_code)
      else
        fail "invalid argument to #some_code_to_label: #{which}"
      end
    end
  end

  PAID_STYLES = {
    no_amounts:     '',
    overpaid:       'badge-info',
    paid:           'badge-success',
    not_paid:       'badge-important',
    partially_paid: 'badge-warning'
  }

  def tags(force = nil)
    source.tags(force).map { |t| h.content_tag(:span, t, class: 'tag free') }.join(' ').html_safe
  end

  def tag_for_input_field
    source.tags.join(',')
  end

  def explicit_deletion_request_present
    request_originators(:explicit_deletion_request_present) { |r| !r.caused_by_move }
  end

  def move_deletion_request_present
    request_originators(:move_deletion_request_present) { |r| r.caused_by_move }
  end

  def request_originators(condition, &f)
    if source.send(condition)
      requests = source.deletion_requests.select { |r| f.(r) }

      h.content_tag(:span,
                    requests.size.to_s + ': ' + 'by'._ + ' ' +
                      requests.map(&:user).compact.uniq.map(&:name).to_sentence,
                    'data-id' => source.id,
                    class:       'deletion-request'
      )
    else
      'none'._
    end
  end

  def paid_not_paid_badge(tooltip_placement = 'top')
    paid_symbol = DocumentFile::PAID[source.paid]

    klass = PAID_STYLES[paid_symbol]

    tooltip = "documents.badges.paid.#{paid_symbol}"

    badge 'P', klass, tooltip, tooltip_placement
  end

  def paid_not_paid_badge_with_hidden
    tooltip_placement = 'bottom'

    DocumentFile::PAID.values.map do |key|
      styles = key != DocumentFile::PAID[source.paid] ? 'display: none' : nil
      klass = PAID_STYLES[key]
      tooltip = "documents.badges.paid.#{key}"
      id = "#{key}-badge"
      badge 'P', "#{klass} all-paid", tooltip, tooltip_placement, id, styles
    end.join.html_safe
  end

  def paid_not_paid_badge_big
    paid_symbol = DocumentFile::PAID[source.paid]

    klass = PAID_STYLES[paid_symbol]

    big_badge "documents.badges.paid.#{paid_symbol}", klass
  end

  def booked_not_booked_badge(tooltip_placement = 'top')
    klass, tooltip = if source.booked?
      ['badge-success', 'documents.badges.booked.booked']
    else
      ['badge-important', 'documents.badges.booked.not_booked']
    end
    badge 'B', klass, tooltip, tooltip_placement
  end

  def booked_not_booked_badge_with_hidden
    tooltip_placement = 'bottom'
    booked     =  ['badge-success',   'documents.badges.booked.booked',     'booked-badge']
    not_booked =  ['badge-important', 'documents.badges.booked.not_booked', 'not-booked-badge']

    first, second = source.booked? ? [booked, not_booked] : [not_booked, booked]

    badge('B', first[0],  first[1],  tooltip_placement, first[2]) +
      badge('B', second[0], second[1], tooltip_placement, second[2], 'display: none')
  end

  def bookable_not_bookable_badge_big
    klass, text = if source.bookable?
      ['badge-success', 'documents.badges.bookable.bookable']
    else
      ['badge-important', 'documents.badges.bookable.not_bookable']
    end
    big_badge text, klass
  end

  def booked_not_booked_badge_big
    klass, text = if source.booked?
      ['badge-success', 'documents.badges.booked.booked']
    else
      ['badge-important', 'documents.badges.booked.not_booked']
    end
    big_badge text, klass
  end

  FILLED_STYLES = {
    filled:           'badge-success',
    not_filled:       'badge-important',
    partially_filled: 'badge-warning'
  }

  def filled_not_filled_badge(tooltip_placement = 'top')
    filled_symbol = DocumentFile::FILLED[source.filled]
    klass = FILLED_STYLES[filled_symbol]
    tooltip = "documents.badges.filled.#{filled_symbol}"

    badge 'F', klass, tooltip, tooltip_placement
  end

  def filled_not_filled_badge_with_hidden
    tooltip_placement = 'bottom'

    DocumentFile::FILLED.values.map do |key|
      styles = key != DocumentFile::FILLED[source.filled] ? 'display: none' : nil
      klass = FILLED_STYLES[key]
      tooltip = "documents.badges.filled.#{key}"
      id = "#{key}-badge"
      badge 'F', "#{klass} all-filled", tooltip, tooltip_placement, id, styles
    end.join.html_safe
  end

  def filled_not_filled_badge_big
    filled_symbol = DocumentFile::FILLED[source.filled]
    klass = FILLED_STYLES[filled_symbol]

    big_badge "documents.badges.filled.#{filled_symbol}", klass
  end

  def big_badge(text, klass)
    h.content_tag :span, text._, class: "badge #{klass}"
  end

  def badge(letter, klass, tooltip, tooltip_placement = 'top', id = nil, styles = nil)
    h.content_tag :span, letter,
                  :class          => "stooltip badge #{klass}",
                  :title          => tooltip._,
                  'data-toggle'   => 'tooltip',
                  'data-placement' => tooltip_placement,
                  'data-trigger'  => 'hover',
                  :style          => styles,
                  :id             => id
  end

  def all_badges(tooltip_placement = 'top')
    h.content_tag :div,
                  filled_not_filled_badge(tooltip_placement) + ' ' +
                    paid_not_paid_badge(tooltip_placement) + ' ' +
                    booked_not_booked_badge(tooltip_placement),
                  class: 'badges'
  end

  def all_badges_with_hidden
    h.content_tag :div,
                  filled_not_filled_badge_with_hidden + ' ' +
                    paid_not_paid_badge_with_hidden + ' ' +
                    booked_not_booked_badge_with_hidden,
                  class: 'badges'
  end

  # Tag editing stuff

  def document_projects_as_json_tag_list
    projects = source.documents_projects_with_projects_loaded.added_by_user.map(&:project)
    TagListUtils.ids_to_json_tag_list(projects, :code_and_name)
  end

  def document_senders_as_json_tag_list
    TagListUtils.ids_to_json_tag_list(source.senders, :name)
  end

  def document_recipients_as_json_tag_list
    TagListUtils.ids_to_json_tag_list(source.recipients, :name)
  end

  def document_category_as_json_tag_list
    TagListUtils.ids_to_json_tag_list([source.category].compact, :code_and_name)
  end
end
