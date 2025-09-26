# Common date picker stuff

setFilled = (active)->
  $('.all-filled').hide()
  $("##{active}-badge").show()

setPaid = (active)->
  $('.all-paid').hide()
  $("##{active}-badge").show()


updateFilled = ()->
  updatePaidOrFilled('filled', setFilled)

updatePaid = ->
  updatePaidOrFilled('paid', setPaid)

updatePaidOrFilled = (urlPart, callback)->
  docId = $('#doc-editing').data('document-id')

  $.ajax
    url: "/docs/#{docId}/#{urlPart}_flag.json",
    dataType: 'json',
    success: (data, textStatus, jqXHR)->
      if data
        callback(data)


jQuery ->

  $('#booked-form').on 'ajax:success', (event, data, status, xhr) ->
    if $('#booked-toggle-checkbox').is(':checked')
      $('#not-booked-badge').hide()
      $('#booked-badge').show()
    else
      $('#booked-badge').hide()
      $('#not-booked-badge').show()

  $('#category-form, #sender-form, #recipient-form, #document-date-form').on 'ajax:success', updateFilled

  $(window).on 'sophia:payment-or-amount-request-finished', updatePaid

