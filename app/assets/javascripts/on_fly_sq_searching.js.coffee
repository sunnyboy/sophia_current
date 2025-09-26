refreshVisibleFolders = ()->

  if val = $("#search-folder").val()
    val = val.replace(/^\s+/, '').replace(/\s+$/, '')

  if val == ""
    $('li.searchable-sq').show()
    return
  else
    val = val.toLowerCase()

  $('li.searchable-sq').each (idx, element)->

    if name = $(element).data('name')
      if "#{name}".toLowerCase().indexOf(val) == -1
        $(element).hide()
      else
        $(element).show()


jQuery ->

  $("#search-folder").observe_field 0.1, refreshVisibleFolders