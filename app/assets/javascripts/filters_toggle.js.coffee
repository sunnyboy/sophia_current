
speed = 200

rememberStateServerSide = (state)->
  $.ajax
    url: "/filters_visible_change.json",
    dataType: 'json'
    type: 'POST'
    data: {_method: 'PUT', 'state': state}


toggleFilters = ()->
  if $('#sq-and-filters-section').is(':visible')
    rememberStateServerSide(0)
    $('#sq-and-filters-section').hide(speed)
    $(".toggle-filters").removeClass('pressed-btn')
  else
    rememberStateServerSide(1)
    $('#sq-and-filters-section').show(speed)
    $(".toggle-filters").addClass('pressed-btn')

jQuery ->

  $(".toggle-filters").click (event)->
    toggleFilters()
    event.preventDefault()

  if $('.toggle-filters').length
    $(window).on 'sophia:f-pressed', ()->
      toggleFilters()

