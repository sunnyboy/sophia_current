storeQuickAccessChange = (queryId, value)->

  jQuery.ajax
    url: "/saved_queries/#{queryId}/quick_access_changes?v=#{encodeURIComponent(value)}"
    data: { _method: 'PUT'}
    async: true
    type: 'POST'

jQuery ->

  $('.quick-access-checkbox').change ->
    storeQuickAccessChange($(this).data('share-id'), $(this).is(':checked'))
