
jQuery ->

  if $('#redirect').length && url = $('#redirect').data('redirect-to')
    window.location = url
