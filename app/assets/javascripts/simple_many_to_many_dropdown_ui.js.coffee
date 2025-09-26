setupShowNextLink = (context)->
  $('.show-next-one', context).click  (e)->
    e.preventDefault()
    $(this).next().show()
    $(this).hide()
    false

setupRemovalButtons = (context)->
  $('.many-to-many-item-removal', context).click ->
    _this = $(this)
    select = _this.prev()

    form = select[0].form

    select.remove()
    _this.remove()

    $.rails.handleRemote($(form))

processManyToManySelects = (elementType, _event, data, _status, _xhr) ->
  if data != 'reload'
    container = $("form##{elementType}-form ##{elementType}s-container")
    container.html(data)
    setupRemovalButtons(container)
    setupShowNextLink(container)
    $(".stooltip", container).tooltip()
    $("form##{elementType}-form select.element-triggering-form-submit-on-change").change ->
      $.rails.handleRemote($("form##{elementType}-form"))


window['processManyToManySelects'] = processManyToManySelects


jQuery ->

  $('form#payment-form').on('ajax:success', (event, data, status, xhr) ->
    processManyToManySelects('payment', event, data, status, xhr)
  )

  setupRemovalButtons()
  setupShowNextLink()
