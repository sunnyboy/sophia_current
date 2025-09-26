hideShowBookableDependantFields = ->
  if $('#bookable-toggle-checkbox').is(':checked')
    $('.visible-if-bookable-is-on').show()
  else
    if $('#booked-toggle-checkbox').is(':checked')
      $('#booked-toggle').trigger('toggle')

    $('.visible-if-bookable-is-on').hide()

  if $('#booked-toggle-checkbox').is(':checked') && $('#bookable-toggle-checkbox').is(':checked')
    $('.visible-if-booked-is-on').show()
  else
    $('.visible-if-booked-is-on').hide()


jQuery ->

  hideShowBookableDependantFields()

  $('#bookable-toggle-checkbox').change hideShowBookableDependantFields

  $('#booked-toggle-checkbox').change hideShowBookableDependantFields
