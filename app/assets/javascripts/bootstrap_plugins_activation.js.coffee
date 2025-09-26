jQuery ->
  $(".alert-message").alert()
  $(".tabs").button()
  $(".carousel").carousel()
  $(".collapse").collapse()
  $(".dropdown-toggle").dropdown()
  # $(".modal").modal()
  # $("a[rel=popover]").popover()
  # $(".navbar").scrollspy()
  $(".tab").tab "show"
  $(".stooltip").tooltip()
  $(".typeahead").typeahead()
  # $("a[rel=tooltip]").tooltip()

  $(".close").click ->
    $(this).parent().hide()


  $('.popover-trigger').popover
    placement: 'right'
    container: 'body'
    trigger: 'hover'
    html: true
    delay:
      show: 200

  $('.popover-trigger-sq').popover
    placement: 'bottom'
    container: 'body'
    trigger: 'hover'
    html: true
    delay:
      show: 200
