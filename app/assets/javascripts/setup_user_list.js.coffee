
jQuery ->

  $("#gu.wice-grid-container ul.pagination li a").each (idx, e)->
    originalUrl = $(e).attr('href')
    url = originalUrl + '#tab-users'
    $(e).attr('href', url)