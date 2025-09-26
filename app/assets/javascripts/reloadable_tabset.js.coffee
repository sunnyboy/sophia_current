activateTab = (hash)->
  $('ul.nav.nav-tabs a[href="'  + hash + '"]').tab('show')
  updateNavigationLinks(hash)


tabNameIsValid = (tabName)->
  tabName.match(/^#tab-[a-zA-Z0-9-]+$/)


updateNavigationLinks = (hash)->
  $('.navigation-link').each (idx, navigationLink) ->

    currentLink = $(navigationLink).attr('href')

    re = new RegExp('#.*$')
    newLink = currentLink.replace re, ''
    newLink += hash

    $(navigationLink).attr('href', newLink)

scrollToTop = ()->
  setTimeout(
    ()-> window.scrollTo(0, 0)
    1
  )

jQuery ->

  $(".nav.nav-tabs li a").click ->
    updateNavigationLinks $(this).attr("href")

  if window.location.hash && tabNameIsValid(window.location.hash)
    activateTab window.location.hash
    scrollToTop()

  else if (activeTabAccordingToParameter = getURLParameter('activate_tab'))  && tabNameIsValid(activeTabAccordingToParameter)
    activateTab activeTabAccordingToParameter
    scrollToTop()

  $('a[data-toggle="tab"]').on 'shown', (e)->
    newHash = $(e.target).attr('href')
    if history.pushState
      history.pushState(null, null, newHash)
    else # old browsers
      window.location.hash = newHash


