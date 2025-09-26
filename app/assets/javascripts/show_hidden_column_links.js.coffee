
jQuery ->

  $('.show-column a').click (event) ->

    event.preventDefault()

    filterName = $(this).data('filter-name')

    $("##{filterName}").prop "checked", true

    $('#edit_hcc').submit()