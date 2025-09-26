processFieldsAwareOfItsOriginalValue = ->

  originalValue = $(this).data("original-value")

  methodToGetAdjacentButton = if $(this).data("button-before")
    'prev'
  else
    'next'

  elementToHideShow = if elementToHideShowId = $(this).data("element-to-hide-show")
    $('#' + elementToHideShowId)
  else
    null


  nextElement = $(this)[methodToGetAdjacentButton]();

  if nextElement[0].tagName == 'SCRIPT'
    nextElement = nextElement[methodToGetAdjacentButton]();

  if $(this).data("no-empty-value") && (!!! this.value)
    $(this).parent().parent().addClass("error")
  else if originalValue != this.value
    nextElement.removeClass("disabled").addClass("btn-primary")
    elementToHideShow.show() if elementToHideShow
  else
    nextElement.addClass("disabled").removeClass("btn-primary")
    elementToHideShow.hide() if elementToHideShow



jQuery ->

  $(".field-aware-of-its-original-value").each(processFieldsAwareOfItsOriginalValue)

  $(".field-aware-of-its-original-value").observe_field(0.1, processFieldsAwareOfItsOriginalValue)
