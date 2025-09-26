#################################################
### COMMON CODE FOR MODALS AND POSTPONED DIVS ###
#################################################

# launch an AJAX call to get HTML, focus an element
loadPosponedDiv = (div)->
  url = $(div).data('url')

  jqXHR = $.ajax
    url: url
    processData: false

  jqXHR.done (data, textStatus, jqXHR)->
    fillInPostponedDivAndEmitSignal(div, data)
    if elementToFocus = $(div).data('focus')
      $(elementToFocus).focus()

# insert HTML and trigger event sophia:postponed-div-loaded
fillInPostponedDivAndEmitSignal = (div, content)->
  $(div).html(content).trigger('sophia:postponed-div-loaded')

# if the postponed div is found reset it by inserting the content (spinner)
resetPostponedDiv = (context)->
  if $('.postponed-loading', context).length
    postponedLoading = $('.postponed-loading', context)
    postponedLoading.html postponedLoading.data('empty-content')

# trigger closing a modal window by any element inside
closeModalWindowWithAnyInternalElement = (anyInternalElement)->
  modalContainer = $(anyInternalElement).parents('.modal-container')
  closeModalWindowInternal(anyInternalElement, modalContainer)

# close a modal window, trigger event sophia:modal-closing
closeModalWindowInternal = (someInternalElement, modalContainer)->
  if modalContainer.is(':visible')
    modalContainer.hide()
    $(someInternalElement).trigger('sophia:modal-closing')
    resetPostponedDiv(modalContainer)
  event.preventDefault()

# intelligent processing of the form in the postoned div: inject HTML if HTML (perhaps a validation error),
# or call a callback to process a successful JSON
processResponseFromRemoteFormInAPostponedDiv = (self, event, data, status, xhr, successCallback)->
  contentType = xhr.getResponseHeader('Content-Type')

  postponedDiv = $(self).parents('.postponed-loading')

  if contentType.indexOf('text/html') > -1
    fillInPostponedDivAndEmitSignal(postponedDiv, data)
  else
    if successCallback
      successCallback(data, postponedDiv)


jQuery ->

  # close all  modal windows on ESCAPE
  $(window).on 'sophia:esc-pressed', ()->
    $('a.close-modal-window').each (_idx, closeButton)->
      closeModalWindowWithAnyInternalElement closeButton

  # close all modal windows on a click on its close button
  $('a.close-modal-window').click (event)->
    closeModalWindowWithAnyInternalElement this

  # inject default content into postponed divs
  resetPostponedDiv()


####################################################
### </COMMON CODE FOR MODALS AND POSTPONED DIVS> ###
####################################################


####################################
###          CLIENT CODE         ###
####################################


### PROJECTS/CATEGORIES/CONTACTS ###

processResponseOnSuccessfullObjectCreation = (data, postponedDiv, tagsInputSelector, formToSubmitSelector)->
  tagsInput = $(tagsInputSelector)
  tagsInput.addTags(data)
  tagsInput.focusFakeInput()
  closeModalWindowWithAnyInternalElement(postponedDiv)
  $.rails.handleRemote($(formToSubmitSelector))


processResponseOnSuccessfullProjectCreation = (data, postponedDiv)->
  processResponseOnSuccessfullObjectCreation(data, postponedDiv, '#projects-as-tags', 'form#project-form')


processResponseOnSuccessfullCategoryCreation = (data, postponedDiv)->
  processResponseOnSuccessfullObjectCreation(data, postponedDiv, '#categories-as-tags', 'form#category-form')


processResponseOnSuccessfullContactCreation = (data, postponedDiv)->

  if postponedDiv.data('target') == 'recipients'
    tagsInputSelector    = '#recipients-as-tags'
    formToSubmitSelector = 'form#recipient-form'
  else
    tagsInputSelector    = '#senders-as-tags'
    formToSubmitSelector = 'form#sender-form'

  processResponseOnSuccessfullObjectCreation(data, postponedDiv, tagsInputSelector, formToSubmitSelector)


setupProcessLaunching = (modContainerId, name)->
  postponedDiv = $("##{modContainerId}.modal-container .postponed-loading")
  source = $(postponedDiv).data('url-source')
  url = source + '?name=' + encodeURIComponent(name)
  $(postponedDiv).data('url', url)
  loadPosponedDiv(postponedDiv)
  $("##{modContainerId}.modal-container").show()


jQuery ->

  # starting the whole process when the user tries to enter a non-existant project
  $('#projects-as-tags').on 'sophia:prohibited-free-tag-term-input', (even, name)->
    setupProcessLaunching('modal-new-project', name)

  $('#categories-as-tags').on 'sophia:prohibited-free-tag-term-input', (even, name)->
    setupProcessLaunching('modal-new-category', name)

  $('#recipients-as-tags').on 'sophia:prohibited-free-tag-term-input', (even, name)->
    postponedLoading = $("#modal-new-contact.modal-container .postponed-loading")
    postponedLoading.data('target', 'recipients')
    setupProcessLaunching('modal-new-contact', name)

  $('#senders-as-tags').on 'sophia:prohibited-free-tag-term-input', (even, name)->
    postponedLoading = $("#modal-new-contact.modal-container .postponed-loading")
    postponedLoading.data('target', 'senders')
    setupProcessLaunching('modal-new-contact', name)



  # set up processing a success response: a JSON with a tag data

  formsAndCallbacks = [
    ['form#new-project-remote-form',  processResponseOnSuccessfullProjectCreation]
    ['form#new-category-remote-form', processResponseOnSuccessfullCategoryCreation]
    ['form#new-contact-remote-form',  processResponseOnSuccessfullContactCreation]
  ]

  $(window).on 'sophia:postponed-div-loaded', ()->

    _.each formsAndCallbacks, (tuple)->
      selector = tuple[0]
      callback = tuple[1]
      $(selector).on 'ajax:success', (event, data, status, xhr)->
        processResponseFromRemoteFormInAPostponedDiv(this, event, data, status, xhr, callback)


#######################################
### </PROJECTS/CATEGORIES/CONTACTS> ###
#######################################


jQuery ->

  ###    BULK SHARING/EDITING/COPYING/MOVING    ###

  $('.submit-bulk-something').click ()->
    $('#waiting-layer').show()


  $('.bulk-button').click (event)->

    selectedIds = _.map(
      $(".action-cell.sel input[type=checkbox]:checked")
      (e) ->  $(e).val()
    )

    selectedIdsAsJson = JSON.stringify(selectedIds)


    if selectedIds.length > 0

      $(".bulk-edit-number").html(selectedIds.length)

      $(".selected-ids-input").val(selectedIdsAsJson)

      modalWindow = $(this).data('modal-window')

      $(modalWindow).show().trigger("sophia:batch-editing-for-changed")

      event.preventDefault()


  $('form.bulk-edit').on('ajax:success', (event, data, status, xhr)->
    if data.reload
      location.reload()
    else
      $('#waiting-layer').hide()
  )

  # maybe provide more feedback?
  $('form.bulk-edit').on('ajax:error', (event, data, status, xhr)->
    $('#waiting-layer').hide()
  )


  # COPYING/MOVING
  $('#copy-docs.bulk-button').click (event)->
    $('.copying-or-moving').val("copy")
    $('.copy-related').show()
    $('.move-related').hide()

  $('#move-docs.bulk-button').click (event)->
    $('.copying-or-moving').val("move")
    $('.move-related').show()
    $('.copy-related').hide()


  ### COLUMN VISIBILITY SETTINGS ###

  $('#open-stats').click ()->
    $('#stats.modal-container').show()
    $('#stats.modal-container .postponed-loading').each (idx, e)->
      loadPosponedDiv(e)
    event.preventDefault()


  ### COLUMN VISIBILITY SETTINGS ###

  $('#open-grid-settings').click ()->
    $('#grid-settings.modal-container').show()
    event.preventDefault()

  # open file upload
  $('.new-file-link').click ()->
    $('#upload.modal-container').show()
    event.preventDefault()

  # reload page if at least one file has been uploaded
  $('#upload.modal-container').on 'sophia:modal-closing', ()->
    if $('#maxfilesexceeded').data('file-uploaded-counter')
      location.reload()


  # IGNORING REQUESTS
  $('#ignore-docs.bulk-button').click (event)->
    console.log 123
    event.preventDefault()
    # $('.copying-or-moving').val("copy")
    # $('.copy-related').show()
    # $('.move-related').hide()
