# Common date picker stuff

reloadGrid = (elementToFocus)->
  $(elementToFocus).trigger('sophia:date-filter-selected')
  if $('#docs').length && (processor = getGridProcessorForElement('#docs'))
    processor.process $(elementToFocus).attr('id')


setupDates = (context) ->

  datepickerOptionsWithoutGridReload = {
    dateFormat     : "dd-mm-yy"
    constrainInput : false
  }

  datepickerOptionsWithGridReload = {}

  # onClose : ()-> reloadGrid(this)
  jQuery.extend(
    datepickerOptionsWithGridReload
    datepickerOptionsWithoutGridReload
    {onSelect: ()-> reloadGrid(this)}
  )

  $('.date-control', context).each (_idx, element)->

    options = if $(element).data('do-not-reload-grid')
      datepickerOptionsWithoutGridReload
    else
      datepickerOptionsWithGridReload


    $(element).datepicker(options)

  $(".date-control", context).keyup ->
    newDateString = $(this).val().
      replace(/[\/\\\. :]/g, "-").
      replace(/--/g, '-').
      replace(/[a-zA-Z]/g, '')

    $(this).val(newDateString)


  $(".date-control-submitting-its-form", context).observe_field(0.1, ->
    if (foundInput = $(this)[0]) && (foundForm = foundInput.form)
      $(foundForm).submit()
  )

getGridProcessorForElement = (element) ->
  globalVarForAllGrids = 'wiceGrids'
  gridName = $(element).data('grid-name')
  if gridName && window[globalVarForAllGrids]
    window[globalVarForAllGrids][gridName]
  else
    null


setupGridReloadOnManualDateChange = () ->
  $(".sophia-date-filter").each (idx, dateField)->

    $(dateField).focus ->
      val = $(this).val()
      $(this).data('value-on-focus', val)

    $(dateField).blur ->

      valueOnFocus = $(this).data('value-on-focus')
      val = $(this).val()

      if val == valueOnFocus
        # console.log "NO change!"
      else
        # console.log "change!"
        gridProcessor = getGridProcessorForElement($(this).parent().parent())
        gridProcessor.process()

window['setupDates'] = setupDates


jQuery ->
  setupDates()
  $(".date-control").datepicker("hide")
  setupGridReloadOnManualDateChange()


###############
# Date period validation for date filters

runDateValidation = (changedDatepicker, dependentDatepicker, predicate)->
  changedDatepickerDate   = $(changedDatepicker).datepicker('getDate');
  dependentDatepickerDate = $(dependentDatepicker).datepicker('getDate');

  if changedDatepickerDate && dependentDatepickerDate && predicate(changedDatepickerDate, dependentDatepickerDate)
    $(dependentDatepicker).datepicker('setDate', changedDatepickerDate)

jQuery ->
  $(".date-control").datepicker("hide");

  $("#docs_f_document_date_fr").on 'sophia:date-filter-selected change', ->
    runDateValidation(this, "#docs_f_document_date_to", (theOther, selected)-> theOther > selected)

  $("#docs_f_document_date_to").on 'sophia:date-filter-selected change', ->
    runDateValidation(this, "#docs_f_document_date_fr", (theOther, selected)-> theOther < selected)


  $("#docs_f_imported_at_fr").on 'sophia:date-filter-selected change', ->
    runDateValidation(this, "#docs_f_imported_at_to", (theOther, selected)-> theOther > selected)

  $("#docs_f_imported_at_to").on 'sophia:date-filter-selected change', ->
    runDateValidation(this, "#docs_f_imported_at_fr", (theOther, selected)-> theOther < selected)

