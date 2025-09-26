jQuery ->

  #################################
  ### <0. SAVED QUERY TAGS> ###
  #################################

  submitCategoryTags = ()->
    $(this).parent().submit()

  $('.sq-tags').each (idx, input)->

    $(input).tagsInput
      'sophiaMode'      : false
      'height'          : 'auto'
      'width'           : 'auto'
      'defaultText'     : ''
      'onAddTag'        : submitCategoryTags
      'onRemoveTag'     : submitCategoryTags
      'autocomplete_url': $(input).data('autocomplete-url'),
      'onBlur'          : ()-> $(this).closest("div.tagsinput").removeClass('focused')
      'onFocus'         : ()-> $(this).closest("div.tagsinput").addClass('focused')


  #################################
  ### <1. SIMPLE DOCUMENT TAGS> ###
  #################################

  submitTags = ->
    $("#document-tag-form").submit()

  $('#simple-tags').tagsInput
    'sophiaMode'      : false
    'height'          : 'auto'
    'width'           : 'auto'
    'defaultText'     : ''
    'onAddTag'        : submitTags
    'onRemoveTag'     : submitTags
    'autocomplete_url': $('#simple-tags').data('autocomplete-url')
    'onBlur'          : ()-> $(this).closest("div.tagsinput").removeClass('focused')
    'onFocus'         : ()-> $(this).closest("div.tagsinput").addClass('focused')

  ###############################
  ### </SIMPLE DOCUMENT TAGS> ###
  ###############################



  ########################################
  ###   <2. FILTERS ON THE INDEX PAGE> ###
  ########################################


  # setting up autocompletion URLs
  autocompletionUrls = [
    ['#docs_f_senders_documents_name', '/autocomplete_contacts']
    ['#docs_f_contacts_name',          '/autocomplete_contacts']
    ['#docs_f_projects_code',          '/autocomplete_projects']
    ['#docs_f_categories_code',        '/autocomplete_categories']
    ['#docs_f_filled',                 '/autocomplete_filled_options']
    ['#docs_f_paid',                   '/autocomplete_paid_options']
    ['#docs_f_tags_name',              '/tags']
  ]


  _.each autocompletionUrls, (tuple)->
    $(tuple[0]).attr('data-autocomplete-url', tuple[1])


  $('#docs_f_contacts_name').attr('data-extra-param-for-autocompletion', '#docs_f_senders_documents_name')

  # setting up tooltip prefixes
  tooltipPrefixes = [['#docs_f_projects_code', 'projects'], ['#docs_f_categories_code', 'categories']]

  _.each tooltipPrefixes, (tuple)->
    $(tuple[0]).attr('data-tooltip-prefix', tuple[1])


  # forbidding free input
  freeInputForbidden = ['#docs_f_filled', '#docs_f_booked', '#docs_f_paid']


  _.each freeInputForbidden, (id)->
    $(id).attr('data-no-free-input', 1)



  reloadGrid = (elementToFocus)->
    getGridProcessorForElement('#docs').process(elementToFocus)

  # initialize all tag-like filter
  $('.tag-like-filter').each (_idx, element)->

    reloadGridWithFocusElement = ()->
      reloadGrid($(element).attr('id') + '_tag')

    $(element).tagsInput
      'sophiaMode'                  : true,
      'autocomplete_url'            : $(element).data('autocomplete-url')
      'extraParamForAutocompletion' : $(element).data('extra-param-for-autocompletion')
      'tooltipPrefix'               : $(element).data('tooltip-prefix')
      'height'                      : 'auto'
      'width'                       : 'auto'
      'defaultText'                 : ''
      'onBlur'                      : ()-> $(this).closest("div.tagsinput").removeClass('focused')
      'onFocus'                     : ()-> $(this).closest("div.tagsinput").addClass('focused')
      'onAddTag'                    : reloadGridWithFocusElement
      'onRemoveTag'                 : reloadGridWithFocusElement


  ########################################
  ###    </ FILTERS ON THE INDEX PAGE> ###
  ########################################



  ##############################
  ###  <3. DOCUMENT EDITING> ###
  ##############################

  # Common

  tagLikeFieldChanged = (formId)->
    $.rails.handleRemote($(formId))

  $('form#project-form, form#sender-form, form#recipient-form, form#category-form').on 'ajax:success', (event, data, status, xhr) ->
    fieldId = $(this).data('tag-field-name')
    inputFieldId = "#{fieldId}_tag"
    if data
      $(fieldId).importTags(data)
      $(inputFieldId).focus()



  allTagLikeDocumentEditFields = [
    ['#projects-as-tags',   'form#project-form'],
    ['#senders-as-tags',    'form#sender-form'],
    ['#recipients-as-tags', 'form#recipient-form'],
    ['#categories-as-tags', 'form#category-form']
  ]

  # initialize all tag-like document edit fields
  _.each allTagLikeDocumentEditFields , (tuple)->
    fieldId = tuple[0]
    formId  = tuple[1]

    $(fieldId).attr('data-no-free-input', 1)

    $(fieldId).tagsInput
      'sophiaMode'         : true,
      'autocomplete_url'   : $(fieldId).data('autocomplete-url')
      'height'             : 'auto'
      'width'              : 'auto'
      'defaultText'        : ''
      'onBlur'             : ()-> $(this).closest("div.tagsinput").removeClass('focused')
      'onFocus'            : ()-> $(this).closest("div.tagsinput").addClass('focused')
      'onAddTag'           : ()-> tagLikeFieldChanged(formId)
      'onRemoveTag'        : ()-> tagLikeFieldChanged(formId)

  # Project specific
  $('form#project-form').on 'ajax:success', (event, data, status, xhr) ->
    dataId = $('#projects-added-by-document-amount').data('doc-id')
    $.ajax
      url: "/docs/#{dataId}/readonly_projects",
      success: (data, textStatus, jqXHR)->
        $("#projects-added-by-document-amount").html(data)


  ##############################
  ###  </ DOCUMENT EDITING> ###
  ##############################


  ##############################
  ###    <4. BATCH EDITING>  ###
  ##############################

  removeAllTagsButLast = (fieldId)->

    currentValue = $(fieldId).val()

    struct = if (currentValue == "" || currentValue == undefined)
      new Array()
    else
      JSON.parse(currentValue)

    if struct.length > 1
      lastTag = struct[struct.length-1]
      newValue = JSON.stringify [lastTag]
      $(fieldId).importTags newValue
      $("#{fieldId}_tag").focus()


  allTagLikeDocumentBatchEditFields = [
    ['#simple-tags-batch',        '/tags?n=1&d=1',                    false, '#tag_list-on',           null]
    ['#projects-as-tags-batch',   '/autocomplete_projects?n=1&d=1',   true,  '#projects_as_tags-on',   null]
    ['#senders-as-tags-batch',    '/autocomplete_contacts?n=1&d=1',   true,  '#senders_as_tags-on',    null]
    ['#recipients-as-tags-batch', '/autocomplete_contacts?n=1&d=1',   true,  '#recipients_as_tags-on', null]
    ['#categories-as-tags-batch', '/autocomplete_categories?n=1&d=1', true,  '#categories_as_tags-on', removeAllTagsButLast]
  ]

  # initialize all tag-like document edit fields
  _.each allTagLikeDocumentBatchEditFields , (tuple)->
    fieldId            = tuple[0]
    autocomplete       = tuple[1]
    sophiaMode         = tuple[2]
    onCheckox          = tuple[3]
    callbackOnTagAdded = tuple[4]

    if sophiaMode
      $(fieldId).attr('data-no-free-input', 1)

    $(fieldId).attr('data-mark-for-deletion', 1)

    turnOn = ()->
      $(onCheckox).prop("checked", true)
      $(this).trigger("sophia:batch-editing-for-changed")
      if callbackOnTagAdded
        callbackOnTagAdded.apply(this, [fieldId])

    opts = {
      'sophiaMode'         : sophiaMode
      'autocomplete_url'   : autocomplete
      'height'             : 'auto'
      'width'              : 'auto'
      'defaultText'        : ''
      'onBlur'             : ()-> $(this).closest("div.tagsinput").removeClass('focused')
      'onFocus'            : ()-> $(this).closest("div.tagsinput").addClass('focused')
      'onAddTag'           : turnOn
      'onRemoveTag'        : turnOn
    }


    $(fieldId).tagsInput opts



  ##############################
  ###   </ 4. BATCH EDITING> ###
  ##############################
