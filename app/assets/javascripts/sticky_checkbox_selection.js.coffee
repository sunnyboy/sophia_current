
allCheckboxesSelector = '.action-cell.sel input[type=checkbox]'

rememberSelectedDocs = (docs)->

  $.ajax
    url: "/remember_selected_docs.json",
    dataType: 'json'
    type: 'POST'
    data: {ids: docs}


forgetSelectedDocs = (docs)->

  $.ajax
    url: "/remember_selected_docs.json",
    dataType: 'json'
    type: 'DELETE'
    data: {ids: docs}


actionCheckboxClicked = ->
  tr = $(this).parent().parent()
  id = $(this).val()
  if this.checked
    rememberSelectedDocs([id])
    tr.addClass('selected-line')
  else
    tr.removeClass('selected-line')
    forgetSelectedDocs([id])

  hideShowBulkDeleteButton()



getAllDocIds = ->
  _.map(
    $(allCheckboxesSelector)
    (e)-> $(e).val()
  )

highlightLineForCheckbox = (checkboxes)->
  checkboxes.parent().parent().addClass('selected-line')

highlightAllLines = ->

  rememberSelectedDocs getAllDocIds()

  $('.sel input').prop('checked', true)

  highlightLineForCheckbox($(allCheckboxesSelector))

  hideShowBulkDeleteButton()

removeHighlightingFromAllLines = ->

  forgetSelectedDocs getAllDocIds()

  $('.sel input').prop('checked', false)

  $(allCheckboxesSelector).parent().parent().removeClass('selected-line')

  hideShowBulkDeleteButton()

hideShowBulkDeleteButton = ()->

  if $(allCheckboxesSelector + ':checked').length == 0
    $('.bulk-action-button').hide()
  else
    selectedNumber = $('.sel input:checked').length
    $(".selected-counter").html "#{selectedNumber})"
    $('.bulk-action-button').show()


selectRememberedDocs = ()->

  if ids = $('#selected_docs').data('selected-docs')

    _.each(
      ids,
      (e)->
        checkbox = $(allCheckboxesSelector + "[value=#{e}]")
        highlightLineForCheckbox checkbox
        checkbox[0].checked = true
    )


jQuery ->

  # Bulk Actions
  $('.bulk-action-link').click (event)->
    if confirm($(this).data('my-confirm'))
      event.preventDefault()
      form = $('#bulk-form').attr('action', $(this).data('my-action')).submit()
    else
      false

  selectRememberedDocs()

  hideShowBulkDeleteButton()

  $(allCheckboxesSelector).click actionCheckboxClicked

  $('#docs .select-all').click   highlightAllLines
  $('#docs .deselect-all').click removeHighlightingFromAllLines


