
speed = 200

flag = 'open'

heightWhenHidden = '30px'

hide = "-380px"

topDefault = '270px'
topOpened =  '170px'


rememberStateServerSide = (state)->
  $.ajax
    url: "/qa_visible_change.json",
    dataType: 'json'
    type: 'POST'
    data: {_method: 'PUT', 'state': state}


processSliderToggle = (sliderControl)->
  slider = $(sliderControl).parent()

  if slider.data(flag) == 1
    slider.data(flag, 0)
    rememberStateServerSide(0)

    slider.animate
        height: heightWhenHidden
        left: hide
        top: topDefault
      speed

    $('.icon-arrow-left', slider).hide()
    $('.icon-arrow-right', slider).show()

  else
    slider.css('height', 'auto')
    rememberStateServerSide(1)

    heightToGrowTo = slider.css('height')

    slider.css('height', heightWhenHidden)

    slider.animate
        left: "0px"
        height: heightToGrowTo
        top: topOpened
      speed

    slider.data(flag, 1)

    $("#search-folder").focus()

    $('.icon-arrow-right', slider).hide()

    $('.icon-arrow-left', slider).show()



jQuery ->

  $('.slide-controls').click (event)->
    event.preventDefault()
    processSliderToggle(this)

  if $('.slide-controls').length
    $(window).on 'sophia:q-pressed', ()->
      processSliderToggle($('.slide-controls'))






