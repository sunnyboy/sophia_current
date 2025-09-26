checkingValidityOnFly = ->

  input = $(this)

  value = this.value
  objectId = input.data("validity-object-id")
  libraryId = input.data("validity-library-id")

  validityCheckUrl = input.data('validity-check-url')

  callbackOnError = input.data('validity-on-error')
  callbackOnValidity = input.data('validity-on-validity')

  if value && value.length > 1
    jQuery.getJSON(validityCheckUrl, "val=#{value}&object_id=#{objectId}&library_id=#{libraryId}", (data, textStatus, jqXHR) ->
      if data == true
        input.removeClass('error')
        window[callbackOnValidity]()
      else
        input.addClass('error')
        window[callbackOnError]()
    )
  else
    input.removeClass('error')



jQuery ->
  $("input.checking-validity-on-fly").observe_field(0.3, checkingValidityOnFly)

  $("input.checking-validity-on-fly").each(checkingValidityOnFly)
