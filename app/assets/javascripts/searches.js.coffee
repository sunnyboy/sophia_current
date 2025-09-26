jQuery ->

  $('#show-more').click (event)->

    event.preventDefault()
    self = $('#show-more')

    if ! $(self).data("disable") # exclude double click

      jQuery.ajax
        url: $(this).attr("href")
        async: true

        beforeSend: ()->
          $('#more-spinner').show()
          $(self).data("disable", true)

        complete: ()->
          $('#more-spinner').hide()
          $(self).data("disable", null)
        success: (data, status, xhr)->

          $(data.contents).insertAfter('table.search-results tr:last')
          if data.next_offset
            urlTemplate = $(self).data('url-template')
            newUrl = urlTemplate.replace("XYZ", data.next_offset)
            $(self).attr("href", newUrl)

          else
            $(self).hide()

        # error: (data, status, xhr)->
