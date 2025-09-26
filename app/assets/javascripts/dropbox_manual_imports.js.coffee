
establishConnection = (bar, oneFileBar, port, host, importId, totalFilesNumber) ->

  $('.all-files-number').html totalFilesNumber

  uri = "ws://#{host}:#{port}/dropbox_progress?id=#{importId}"

  # why do I need to declare soap and xmpp? It works without it
  # connection = new WebSocket(uri, ['soap', 'xmpp'])

  connection = new WebSocket(uri)

  connection.onerror = (error)->
    bar.parent().addClass('progress-danger')

  connection.onmessage = (e)->

    if window['interval']
      clearInterval(window['interval'])

    window['counter'] += 1

    message = JSON.parse(e.data);

    if message['action'] == 'starting'
      oneFileBar.parent().html('<div class="bar dropbox-manual-import-progress-one-file" style="width: 0%;"> </div>')
      oneFileBar = $('.dropbox-manual-import-progress-one-file')
    else if message['action'] == 'downloaded' && message['doc_id']
      jQuery.ajax
        url: "/doc_icons/#{message['doc_id']}?link_to=view"
        async: true
        success: (data, status, xhr)->
          $(".doc-index").append(data)
          window.setUpFileThumbLoading()

    percentage = message['percentage_complete']
    bar.css('width', "#{percentage}%")

    percentageOneFile = message['percentage_file']
    oneFileBar.css('width', "#{percentageOneFile}%")


    currentlyProcessed = parseInt(message['currently_processed']) + 1

    $('h2.filename').show()
    $('.one-file-progress-container').show()

    $('.currently-processed').html currentlyProcessed

    $('.counter').html window['counter']

    $('.file-count').html "#{currentlyProcessed}/#{totalFilesNumber}"

    $('.filename').html message['name']

    $('.percentage-file').html message['percentage_file']

    # if percentage > 99
    #   location.reload()


reloadPage = ->
  location.reload()



jQuery ->
  if $('.dropbox-manual-import-progress').is('*')
    window['counter'] = 0
    window['interval'] = window.setInterval(reloadPage, 6000)
    oneFileBar = $('.dropbox-manual-import-progress-one-file')
    bar = $('.dropbox-manual-import-progress')
    wsPort   = bar.data('websocket-port')
    wsHost   = bar.data('websocket-host')
    importId = bar.data('import-id')
    totalFilesNumber = bar.data('total-files-number')
    establishConnection(bar, oneFileBar, wsPort, wsHost, importId, totalFilesNumber)
