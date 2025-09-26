jQuery ->

  $('.doc-popover-trigger').popover
    placement: (popover)->
      $(popover).addClass('doc-popover')
      img = $('img', popover)
      if ($(img).data('init-done') == 0)
        $(img).attr('src', $(img).data('url'))
        $(img).data('init-done', 1)

      'right'

    animation: true
    # container: 'body'
    container: false
    trigger: 'hover'
    html: true
    delay:
      show: 50
      # hide: 200000
