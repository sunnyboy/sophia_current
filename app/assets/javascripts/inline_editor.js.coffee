fieldFocused = ()->
  if (el = document.activeElement)
    $(document.activeElement)

revert = (input)->
  input.parent().hide()
  input.parent().next().show()

submit = (input)->

  jqXHR = $.ajax
    url: $(input).data('url'),
    type: 'POST'
    data: {'value': $(input).val()}

  jqXHR.done (data, textStatus, jqXHR)->
    if data
      if data['error']
        $(input).parent().addClass('error')
      else if data['value']
        input.val(data['value'])
        $('.value-view', input.parent().next()).html(data['value'])
        revert(input)


jQuery ->

  $('.editable').click ()->
    $(this).prev().show()
    $('input', $(this).prev()).focus()
    $(this).hide()

  # $('.editable-input').blur ()->
  #   revert($(this))

  $('.editable-submit').click ()->
    submit($(this).prev())

  $(window).on 'sophia:f-pressed', ()->
    if (el = fieldFocused()) && el.hasClass('editable-input')
      revert(el)

  KeyboardJS.on 'enter', ()->
    if (el = fieldFocused()) && el.hasClass('editable-input')
      submit(el)
