isElementInViewport = (el)->
  rect = el.getBoundingClientRect()

  rect.top >= 0 && rect.left >= 0 && rect.bottom <= (window.innerHeight || document.documentElement.clientHeight) && rect.right <= (window.innerWidth || document.documentElement.clientWidth)

navigationPresent = ()-> $('#doc-editing').length || $('#doc-viewing').length

inGrid = ()-> $('#docs.wice-grid-container').length
inGallery = ()-> $('#gallery').length

inView = ()-> $('#doc-viewing').length


# n
nextDocument = ()->
  if inGrid()
    nextOrNextDocumentInGrid('next')
  else if inGallery()
    nextOrPreviousDocumentInGallery('next')
  else if navigationPresent()
    nextOrPreviousDocumentInNavigation('a#next-doc')

# p
previousDocument = ()->
  if inGrid()
    nextOrNextDocumentInGrid('prev')
  else if inGallery()
    nextOrPreviousDocumentInGallery('prev')
  else if navigationPresent()
    nextOrPreviousDocumentInNavigation('a#previous-doc')

# v, space
viewDocument = ()->
  if (inGallery() || inGrid() ) && $('.last-viewed-document').length
    window.location = $('.last-viewed-document a.view-doc-link').attr('href')


# e, enter
editDocument = ()->
  if (inGrid() || inGallery()) && $('.last-viewed-document a.edit-doc-link').length
    window.location = $('.last-viewed-document a.edit-doc-link').attr('href')
  else if inView() && $('a.edit-doc-link').length
    window.location = $('a.edit-doc-link').attr('href')


nextOrNextDocumentInGrid = (nextOrPrevious)->
  nextOrNextDocumentSomewhere(nextOrPrevious, '#docs.wice-grid-container', 'TR', '#docs.wice-grid-container tr.add-grid-state-attr:first-child')


nextOrPreviousDocumentInGallery = (nextOrPrevious)->
  nextOrNextDocumentSomewhere(nextOrPrevious, '#gallery', 'DIV', '#boxes div.box:first-child')



nextOrNextDocumentSomewhere = (nextOrPrevious, pageSelector, tagType, selectorForNewlySelectedDoc)->
  if $(pageSelector).length
    if $('.last-viewed-document').length
      current = $('.last-viewed-document')
      neighbour = $(current)[nextOrPrevious]()
      if (tr = neighbour[0]) && tr.nodeName == tagType
        moveFromTo(current, neighbour)

    else
      firstDocElement = $(selectorForNewlySelectedDoc)
      firstDocElement.addClass('last-viewed-document')
      sendUpdateToServerOnNewSelectedDoc($('.last-viewed-document'))
      showInCenter firstDocElement



nextOrPreviousDocumentInNavigation = (linkSelector)->
  if $(linkSelector).length
    window.location = $(linkSelector).attr('href')



showInCenter = (element)->
  if ! isElementInViewport($('.thumbnail-or-dummy-icon', element)[0])
    windowHeight = window.innerHeight || document.body.clientHeight
    $("html, body").animate({scrollTop: $(element).offset().top -  (windowHeight / 2)}, 500)


moveFromTo = (from, to)->
  $(from).removeClass('last-viewed-document')
  $(to).addClass('last-viewed-document')
  sendUpdateToServerOnNewSelectedDoc(to)
  showInCenter to


sendUpdateToServerOnNewSelectedDoc = (docContainer)->
  docId = docContainer.data('doc-id')
  gridStateId = docContainer.data('grid-state-id')
  if docId && gridStateId

    $.ajax
      url: "/grid_states/#{gridStateId}.json" ,
      method: 'POST',
      dataType: 'json',
      data: {_method:'PUT', 'doc_id': docId}



formFieldFocused = ()->
  (el = document.activeElement) && (el.nodeName == 'INPUT' || el.nodeName == 'TEXTAREA')

formFieldNotFocused = ()-> ! formFieldFocused()

callUnlessFormFieldFocused = (func)->
  if formFieldNotFocused()
    func()

alertDisplayed = ()->
  $("div.alert").length > 0 &&  $("div.alert").is(':visible')

jQuery ->

  KeyboardJS.on 'right', ()->
    callUnlessFormFieldFocused ()->
      if $('#gallery').length
        nextOrPreviousDocumentInGallery('next')
      else if navigationPresent()
        nextOrPreviousDocumentInNavigation('a#next-doc')

  KeyboardJS.on 'left',  ()->
    callUnlessFormFieldFocused ()->
      if $('#gallery').length
        nextOrPreviousDocumentInGallery('prev')
      else if navigationPresent()
        nextOrPreviousDocumentInNavigation('a#previous-doc')


  KeyboardJS.on 'esc', ()->
    $('body').trigger('sophia:esc-pressed')

  KeyboardJS.on 'b', ()->
    callUnlessFormFieldFocused ()->
      if navigationPresent() && $('a#navigate-back').length
        window.location = $('a#navigate-back').attr('href')


  KeyboardJS.on 'n', ()->  callUnlessFormFieldFocused(nextDocument)
  KeyboardJS.on 'p', ()->  callUnlessFormFieldFocused(previousDocument)


  KeyboardJS.on 'e', ()->  callUnlessFormFieldFocused(editDocument)

  KeyboardJS.on 'v', ()->  callUnlessFormFieldFocused(viewDocument)

  $(window).on 'sophia:document-selected', ()->
    if ! alertDisplayed() && $(".last-viewed-document").length
      showInCenter $(".last-viewed-document")

  KeyboardJS.on 'q', ()->
    callUnlessFormFieldFocused ()->
      $(this).trigger('sophia:q-pressed')

  KeyboardJS.on 'f', ()->
    callUnlessFormFieldFocused ()->
      $(this).trigger('sophia:f-pressed')


