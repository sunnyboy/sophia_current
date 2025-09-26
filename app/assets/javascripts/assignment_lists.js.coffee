# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://jashkenas.github.com/coffee-script/

jQuery ->

  $('.move-button').click (event)->
    event.preventDefault()
    _this = $(this)
    if (listFrom = (_this.data("list-from"))) &&
        (listTo = _this.data("list-to")) &&
        (valuesContainer = _this.data("values")) &&
        (paramName = _this.data("param-name")) &&
        (takeValuesFrom = _this.data("take-values-from")) &&
        (listFrom = $("#" + listFrom)) &&
        (listTo = $("#" + listTo)) &&
        (valuesContainer = $("#" + valuesContainer))

      takeValuesFrom = if takeValuesFrom == 'source' then listFrom else listTo

      moveItemsBetweenLists(listFrom, listTo, valuesContainer, paramName, takeValuesFrom)

      if (asyncForm = (_this.data("submit-async-form"))) && (f = $('#' + asyncForm))
        $.rails.handleRemote(f)

    false


  $(".left-list-and-search-box input.search").observe_field(0.3, ->
    value = this.value

    searchField = $(this)

    searchUrl = searchField.data("search-url")
    list = $('#' + searchField.data("list"))
    targetList = $('#' + searchField.data("target-list"))

    $.ajax
      url: searchUrl,
      dataType: 'json',
      data: "s=#{value}",
      beforeSend: ->
        searchField.addClass('working')
      complete: ->
        searchField.removeClass('working')
      success: (data, textStatus, jqXHR)->
        repopulateListFromJSON(data, list, targetList)
  )

repopulateListFromJSON = (newListItems, list, targetList) ->
  list.children().remove();

  valuesInTargetList = (parseInt(opt.value) for opt in targetList[0].options)

  for tuple in newListItems
    if valuesInTargetList.indexOf(tuple[0]) < 0
      opt = new Option(tuple[1], tuple[0])
      list[0].options[list[0].options.length] = opt



cleanUpHiddenFields = (valuesContainer) ->
    valuesContainer.children('[type=hidden]').remove()

updateHiddenField = (valuesContainer, destinationList, outParamName) ->
  cleanUpHiddenFields(valuesContainer)
  destinationList = destinationList[0]
  if destinationList.options.length > 0
    for i in [0..destinationList.options.length-1]
      str = '<input type="hidden" value="' + destinationList.options[i].value + '" name="' + outParamName + '[]" />'
      valuesContainer.append(str)



moveItemsBetweenLists = (listFrom, listTo, valuesContainer, paramName, takeValuesFrom) ->
  from = listFrom[0]
  to = listTo[0]
  i = 0;
  while i < from.length
    if from.options[i].selected
      nd = to.length
      opt = new Option(from.options[i].text, from.options[i].value)
      to.options[nd] = opt
      from.options[i] = null
    else
      i++

  updateHiddenField(valuesContainer, takeValuesFrom, paramName)

