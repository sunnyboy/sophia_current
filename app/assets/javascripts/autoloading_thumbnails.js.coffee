setUpFileThumbLoading = ()->

  $('.file-thumb-loading').each (idx, thumbSpinner)->

    thumbSpinner = $(thumbSpinner)

    format = thumbSpinner.data('format')
    docId = thumbSpinner.data('doc-id')

    check = ->

      path = '/docs/' + docId + '/thumbnail_statuses/' + format

      jQuery.getJSON(path + '.json', '', (data, textStatus, jqXHR) ->
        if data
          window.clearInterval interval
          jQuery.get(path + '.html', '', (data, textStatus, jqXHR) ->
            thumbSpinner.parent().html(data)
          )
      )
    thumbSpinner.removeClass('file-thumb-loading')
    interval = window.setInterval(check, 1000)

window.setUpFileThumbLoading =  setUpFileThumbLoading

jQuery ->

  setUpFileThumbLoading()