window['onDuplicateSQName'] = ->
  $('#sq-save-button').removeClass('btn-primary').addClass('disabled')
  $('#dynamic-sq-validation-error-message').show()

window['onValidSQName'] = ->
  $('#sq-save-button').addClass('btn-primary').removeClass('disabled')
  $('#dynamic-sq-validation-error-message').hide()


appendGridStateToLinks = ->

  if gsId = $('#grid-state-id').val()
    $(".add-grid-state-attr").each (_idx, element) ->
      $(element).attr('data-grid-state-id', gsId)

    $(".add-grid-state-arg").each (_idx, element) ->
      existingHref = $(element).attr("href")
      separator = if (existingHref.indexOf('?') == -1)
        '?'
      else
        '&'

      $(element).show().attr("href",  existingHref + separator + "grid_state_id=" + gsId)

    if urlPattern = $('.grid-state-stats').data('url')
      $('.grid-state-stats').data 'url', urlPattern.replace(/xxx/, gsId)

    $.ajax
      url: "/grid_states/#{gsId}.json",
      dataType: 'json',
      success: (data, textStatus, jqXHR)->
        if data
          $("#document-#{data}").addClass('last-viewed-document').trigger('sophia:document-selected')


fixTheNewSqControl = ()->
  newSqButtonInput = $('.new-sq-form .sq-name')
  if newSqButtonInput.length
    inputWidth  = parseInt newSqButtonInput.css('width')
    buttonWidth = parseInt newSqButtonInput.prev().css('width')
    newWidth = inputWidth - buttonWidth + 32
    newSqButtonInput.css('width', "#{newWidth}px")

jQuery ->


  fixTheNewSqControl()

  $('.time-field').timepicker()


  appendGridStateToLinks()

  # Public / Private toggle

  toggleCheckbox = $('#public-toggle-checkbox')

  $('#public-toggle').toggles
    clickable: true
    checkbox: toggleCheckbox
    ontext: toggleCheckbox.data('on-label')
    offtext: toggleCheckbox.data('off-label')
    on: toggleCheckbox.data('initial-status')

  toggleCheckbox.change ->
    $("#privacy-form").submit()
    if toggleCheckbox.is(":checked")
      $('#shares-present').hide()
      $('#sharing-form').show()
    else
      $('#shares-present').show()
      $('#sharing-form').hide()


  # Booked toggle

  bookedToggleCheckbox = $('#booked-toggle-checkbox')

  $('#booked-toggle').toggles
    clickable: true
    checkbox: bookedToggleCheckbox
    ontext: bookedToggleCheckbox.data('on-label')
    offtext: bookedToggleCheckbox.data('off-label')
    on: bookedToggleCheckbox.data('initial-status')

  bookedToggleCheckbox.change ->
    $("#booked-form").submit()

  # Bookable toggle

  bookableToggleCheckbox = $('#bookable-toggle-checkbox')

  $('#bookable-toggle').toggles
    clickable: true
    checkbox: bookableToggleCheckbox
    ontext: bookableToggleCheckbox.data('on-label')
    offtext: bookableToggleCheckbox.data('off-label')
    on: bookableToggleCheckbox.data('initial-status')

  bookableToggleCheckbox.change ->
    $("#bookable-form").submit()


  ### Time controls on the details tab ###

  timeHourSelect   = $('#time-hour-select')
  timeMinuteSelect = $('#time-minute-select')

  timeHourSelect.change ->
    min = timeMinuteSelect.val()
    hours = timeHourSelect.val()
    if min == "" && hours != ""
      timeMinuteSelect.val("0")
    else if min != "" && hours == ""
      timeMinuteSelect.val("")

  timeMinuteSelect.change ->
    min = timeMinuteSelect.val()
    hours = timeHourSelect.val()
    if min == "" && hours != ""
      timeHourSelect.val("")
    else if min != "" && hours == ""
      timeHourSelect.val("12")



  # free text input mode

  # Validation
  $('.amount').keyup ->
    th = $(this)
    moneyRegexp = /^[0-9,\. ]*$/
    if moneyRegexp.test(th.val())
      th.removeClass('fieldWithError')
    else
      th.addClass('fieldWithError')
