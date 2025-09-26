# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://jashkenas.github.com/coffee-script/

jQuery ->




  # on fly validation
  $("input.checking-presence-on-fly").observe_field(0.3, ->
    value = $(this).val()
    inputName = $(this).attr("name")
    objectId = $(this).data("id")
    fieldContainer = $(this).parent().parent()
    objectPresentLabel = $("#object-present", fieldContainer)
    objectAbsentLabel  = $("#object-absent", fieldContainer)

    if value && value.length > 1
      jQuery.getJSON('/libraries.json', "#{inputName}=#{value}&id=#{objectId}", (data, textStatus, jqXHR) ->
        if data == 42
          objectPresentLabel.hide()
          objectAbsentLabel.hide()
          fieldContainer.removeClass('error').removeClass('success')
        else if data == true
          objectPresentLabel.show()
          objectAbsentLabel.hide()
          fieldContainer.addClass('error').removeClass('success')
        else
          objectPresentLabel.hide()
          objectAbsentLabel.show()
          fieldContainer.removeClass('error').addClass('success')
      )
    else
      objectAbsentLabel.hide()
      objectPresentLabel.hide()
      fieldContainer.removeClass('error').removeClass('success')
  )
