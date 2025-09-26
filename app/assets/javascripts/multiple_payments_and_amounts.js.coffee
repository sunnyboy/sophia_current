
amountRecalculateTotalEvent  = 'document-amounts-total-recalculation-required'
paymentRecalculateTotalEvent = 'paid-dates-total-recalculation-required'

amountAnyChangeEvent  = 'sophia:amount-any-event'
paymentAnyChangeEvent = 'sophia:payment-any-event'

paymentOrAmountRequestSuccessfullyFinished = 'sophia:payment-or-amount-request-finished'


sumValuesOfFields = (cssClass) ->
  values = $(cssClass).map -> this.value

  numbers = _.map values, (v)-> parseMoney(v)

  numbers = _.reject numbers, (v)-> isNaN(v)

  sum = _.reduce(
    numbers
    (memo, n) -> memo + n
    0
  )

  sum


# update the total of payments
updatePaymentTotal  = (jqueryEvent)->

  totalField = $('#paid-date-total')

  if totalField.length > 0

    container = totalField.parent()

    if $('.paid-date-amount').size() == 0
      container.hide()
    else
      container.show()

    sum = sumValuesOfFields('.paid-date-amount').toFixed(2)

    totalField.val(sum)

    sum


# update the total of amounts
updateAmountTotal  = (jqueryEvent)->

  totalField = $('#amount-total')

  if totalField.length > 0

    amountClass = '.document-amount-amount'
    nettoClass =  '.document-amount-netto'

    container = totalField.parent()

    if $(amountClass).size() + $(nettoClass).size() == 0
      container.hide()
    else
      container.show()

    amountSum = sumValuesOfFields(amountClass).toFixed(2)

    nettoSum  = sumValuesOfFields(nettoClass).toFixed(2)

    totalField.val(amountSum)
    $('#amount-netto-total').val(nettoSum)


setupCallbacksOnPaymentChange = (context)->


  $('.date, .amount, .payment-type-combobox, .payment-note, .contacts', context).on 'change keyup', (event)->
    $(this).trigger(paymentAnyChangeEvent)


  $('.paid-date-amount', context).on 'change keyup', ()->
    $(this).trigger(paymentRecalculateTotalEvent)


rememberLastChangedField = (field, which)->
  field.parent().parent().data('last-changed', which)


amountChanged = (field) ->

  amountField       = $(field)
  vatFieldContainer = amountField.next()
  vatField          = $(vatFieldContainer.children()[0])
  nettoField        = vatFieldContainer.next()

  amount = parseMoney(amountField.val())
  vat    = parseMoney(vatField.val())
  netto  = parseMoney(nettoField.val())

  amount = 0 if isNaN(amount)
  vat    = 0 if isNaN(vat)
  netto  = 0 if isNaN(netto)


  rememberLastChangedField(amountField, "amount")

  recalculateNetto(amount, vat, netto, nettoField)



nettoChanged = (field) ->

  nettoField        = $(field)
  vatFieldContainer = nettoField.prev()
  vatField          = $(vatFieldContainer.children()[0])
  amountField       = vatFieldContainer.prev()

  amount = parseMoney(amountField.val())
  vat    = parseMoney(vatField.val())
  netto  = parseMoney(nettoField.val())

  amount = 0 if isNaN(amount)
  vat    = 0 if isNaN(vat)
  netto  = 0 if isNaN(netto)

  rememberLastChangedField(nettoField, "netto")

  recalculateAmount(amount, vat, netto, amountField)


vatChanged = (field) ->

  vatField          = $(field)
  vatFieldContainer = vatField.parent()
  nettoField        = vatFieldContainer.next()
  amountField       = vatFieldContainer.prev()

  amount = parseMoney(amountField.val())
  vat    = parseMoney(vatField.val())
  netto  = parseMoney(nettoField.val())

  amount = 0 if isNaN(amount)
  vat    = 0 if isNaN(vat)
  netto  = 0 if isNaN(netto)


  remembered = vatField.parent().parent().data('last-changed')

  if remembered
    if remembered == 'netto'
      recalculateAmount(amount, vat, netto, amountField)
    else if remembered == 'amount'
      recalculateNetto(amount, vat, netto, nettoField)

  else
    if (amount == 0 || amount == null) && netto > 0
      recalculateAmount(amount, vat, netto, amountField)
    else if amount > 0
      recalculateNetto(amount, vat, netto, nettoField)

recalculateNetto = (amount, vat, netto, target)->
  vat = 0 if vat == null
  if amount != null
    newNetto = amount / (100 + vat) * 100
    target.val newNetto.toFixed(2)

recalculateAmount = (amount, vat, netto, target)->
  vat = 0 if vat == null
  if netto != null
    newAmount = netto / 100 * vat + netto
    target.val newAmount.toFixed(2)


setupCallbacksOnProjectsInAmountChange = (context)->

  $('form.one-document-amount-form', context).on('ajax:success', (event, data, status, xhr) ->
    processProjectChange(data)
  )

processProjectChange = (data)->
  $("#projects-added-by-document-amount").html(data)



setupCallbacksOnAmountChange = (context)->

  $('.document-amount-amount, .document-amount-vat, .document-amount-netto, .projects, .description, .amount-note', context).on 'change keyup', (event)->
    $(this).trigger(amountAnyChangeEvent)

  _.map [['.document-amount-amount', amountChanged], ['.document-amount-vat', vatChanged], ['.document-amount-netto', nettoChanged] ], (f)->

    $(f[0], context).on 'change keyup', (event)->
      f[1](event.currentTarget)
      $(this).trigger(amountRecalculateTotalEvent)

  # http://screencast.com/t/c9RdAnLQeIK
  # the user deletes an amount or netto and on blur we restore the value

  $('.document-amount-amount', context).each  (_idx, e)->

    $(e).on 'blur', (event)->
      unless ($(e).val())
        nettoField = $(e).next().next()
        nettoChanged(nettoField)
        $(this).trigger(amountRecalculateTotalEvent)


  $('.document-amount-netto', context).each  (_idx, e)->

    $(e).on 'blur', (event)->
      unless ($(e).val())
        amountField = $(e).prev().prev()
        amountChanged(amountField)
        $(this).trigger(amountRecalculateTotalEvent)


setupListenerOnPaymentRequests = (context)->
  $('.one-payment-form').on('ajax:success', (event, xhr)->
    $(this).trigger(paymentOrAmountRequestSuccessfullyFinished)
  )

setupListenerOnAmountRequests = (context)->
  $('.one-document-amount-form').on('ajax:success', (event, xhr)->
    $(this).trigger(paymentOrAmountRequestSuccessfullyFinished)
  )



setupRemovalButtons = (what, eventName, context, successCallback)->
  $(what, context).click ->

    self = this

    if toRemoveUrl = $(this).data('remove-url')
      jQuery.ajax
        url: toRemoveUrl
        data: { _method: 'DELETE'}
        async: true
        type: 'POST'
        success: (data)->
          $(self).trigger(paymentOrAmountRequestSuccessfullyFinished)
          if toRemove = $(self).data('remove')
            $("##{toRemove}").remove()

          successCallback(data) if successCallback

    $(window).trigger eventName



jQuery ->

  $('.amount').keyup ->
    value = $(this).val()
    if parseMoney(value) == null && value.length > 0
      $(this).addClass('error')
    else
      $(this).removeClass('error')

  ################################################
  #                MULTIPLE PAYMENTS             #
  ################################################

  setupCallbacksOnPaymentChange()

  $(window).on paymentRecalculateTotalEvent, updatePaymentTotal

  updatePaymentTotal()

  setupListenerOnPaymentRequests()

  # a call to the server on a new payment is added
  $('#new-payment-link').on('ajax:success', (event, data, status, xhr) ->
    $(this).before(data)

    justInserted = $(this).prev()

    setupRemovalButtons '.remove-payment', paymentRecalculateTotalEvent, justInserted, ()->
      updatePaymentTotal()
      $(this).trigger(paymentAnyChangeEvent)

    setupDates(justInserted)
    setupElementsTriggeringFormSubmitOnChange(justInserted)
    setupListenerOnPaymentRequests(justInserted)

    setupComboboxes(justInserted)
    setupPaymentTypeComboboxes(justInserted)

    setupCallbacksOnPaymentChange(justInserted)

    $(this).trigger(paymentAnyChangeEvent)
  )

  setupRemovalButtons '.remove-payment', paymentRecalculateTotalEvent, null, ()->
    updatePaymentTotal()
    $(this).trigger(paymentAnyChangeEvent)

  ################################################
  #                MULTIPLE AMOUNTS              #
  ################################################

  setupCallbacksOnAmountChange()
  setupCallbacksOnProjectsInAmountChange()

  $(window).on amountRecalculateTotalEvent, updateAmountTotal

  updateAmountTotal()

  setupListenerOnAmountRequests()

  # a call to the server on a new amount added
  $('#new-document-amount-link').on('ajax:success', (event, data, status, xhr) ->
    $(this).before(data)

    justInserted = $(this).prev()

    setupRemovalButtons '.remove-document-amount', amountRecalculateTotalEvent, justInserted, (data, status, xhr)->
      processProjectChange(data)
      updateAmountTotal()
      $(this).trigger(amountAnyChangeEvent)

    setupElementsTriggeringFormSubmitOnChange(justInserted)
    setupListenerOnAmountRequests(justInserted)

    setupCallbacksOnAmountChange(justInserted)
    setupCallbacksOnProjectsInAmountChange() #(justInserted)

    $(this).trigger(amountAnyChangeEvent)
  )

  setupRemovalButtons '.remove-document-amount', amountRecalculateTotalEvent, null, (data, status, xhr)->
    processProjectChange(data)
    updateAmountTotal()
    $(this).trigger(amountAnyChangeEvent)


  ################################################
  #           MULTIPLE DOCUMENT LINKS            #
  ################################################

  linkDeletedEvent = 'sophia:link-deleted'

  isBlank = (str)->
    (! str) || (typeof(str) == "string" &&  str.replace(/\s/g, "") == "")


  resetNewLinkForm = ()->
    $("#new-document-link-form").hide()
    $('#new-document-link-link').show()
    $('#link-target-document-id-button').addClass('disabled').removeClass('btn-primary')
    $('#link-target-document-id-input').val("")
    $('#new-link-note').val("")

  documentId = $('#doc-editing').data('document-id')

  setupAutocompletionForLinkComments = (context)->
    $(".link-note", context).autocomplete
      source: "/docs/#{documentId}/link_comments.json"


  setupRemovalButtons '.remove-document-link', linkDeletedEvent, null

  $(window).on linkDeletedEvent, ()->
    if window.pickerWindow && window.pickerWindow.location && window.pickerWindow.location.reload
      window.pickerWindow.location.reload()

  $('#link-target-document-id-input').observe_field 0.1, ()->
    val = $(this).val()
    if ! isBlank(val) && $.isNumeric(val)
      $('#link-target-document-id-button').removeClass('disabled').addClass('btn-primary')

    else
      $('#link-target-document-id-button').addClass('disabled').removeClass('btn-primary')


  $('#new-document-link-link').click (event)->
    event.preventDefault()
    $("#new-document-link-form").show()
    $('#new-document-link-link').hide()
    $("#link-target-document-id-input").focus()


  $('#cancel-new-document-form').click (event)->
    event.preventDefault()
    resetNewLinkForm()


  $('#new-document-link-form').on('ajax:success', (event, data, status, xhr) ->
    # console.log('---')

    if data['resp'] == 'already'
      resetNewLinkForm()
    else if data['resp'] == 'error'
      $('#link-target-document-id-input').val("")
      $("#link-target-document-id-input").focus()
    else
      $('#new-document-link-link').before(data)
      resetNewLinkForm()
      justInserted = $('#new-document-link-link').prev()
      setupRemovalButtons '.remove-document-link', linkDeletedEvent, null
      setupElementsTriggeringFormSubmitOnChange(justInserted)

      setupAutocompletionForLinkComments(justInserted)


      $('input.element-triggering-form-submit-on-change', justInserted).observe_field 0.3, ()->
        $.rails.handleRemote($(this.form))

      $('.link-note', justInserted).focus()
  )

  $('#new-document-link-form').on('ajax:error', (event, data, status, xhr)->
    # console.log('===')
  )


  minWidth = 1000
  minHeight = 600

  $('#open-doc-picker').click (event)->
    event.preventDefault()

    docId = $(this).data('document-id')

    w = window.outerWidth
    h = window.outerHeight

    w = Math.floor(w * 0.90)
    h = Math.floor(h * 0.75)

    if w < minWidth
      w = minWidth

    if h < minHeight
      h = minHeight

    top = window.screenTop - 50

    left = window.screenLeft - (w - window.outerWidth) + 250

    window.pickerWindow = window.open(
      "/docs/#{docId}/picking_docs",
      "doc-picker-#{docId}",
      "menubar=0,location=0,toolbar=0,height=#{h},width=#{w},top=#{top},left=#{left}",
      false
    )


  window.addLinkFromChildWindow = (id)->
    # console.log(id)
    $('#link-target-document-id-input').val(id)
    $('#new-document-link-form').submit()


  # works in the child window
  $('.add-doc-from-picker').click (event)->
    event.preventDefault()
    docId = $(this).data('doc-id')
    # console.log docId
    if window.opener
      window.opener.addLinkFromChildWindow docId
      window.location.reload()

  setupAutocompletionForLinkComments()

