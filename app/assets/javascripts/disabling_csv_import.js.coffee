
LIMIT = 1000

jQuery ->
  if $('.wice-grid .pagination_status').length && $('.wg-external-csv-export-button').length
    if info = $('.wice-grid .pagination_status').html()
      captured = info.match(/^\s*\d+-\d+\s+\/\s+(\d+)\s/)
      if captured && captured[1] && total = Number(captured[1])
        if total > LIMIT
          $('.wg-external-csv-export-button').removeClass('btn-info').removeClass('btn-primary').addClass('disabled').off('click')
          $('.wg-external-csv-export-button i').removeClass('icon-white').addClass('icon-black')
          $('.wg-external-csv-export-button').removeClass('wg-external-csv-export-button')
