
jQuery ->

  $('#db-chooser').click (e)->

    e.stopPropagation

    Dropbox.choose
      success: (files) ->

        fileData =  _.map(files, (element)->
          [element.name, element.bytes, element.link]
        )

        $('#submitted_files').val JSON.stringify(fileData)
        $('#dropbox-picker-form').submit()
      linkType: "direct"
      multiselect: true

    false
