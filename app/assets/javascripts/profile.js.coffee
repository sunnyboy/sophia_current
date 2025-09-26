disableButton = ()->
  $('#submit-profile').attr("disabled", "disabled")

enableButton = ()->
  $('#submit-profile').removeAttr("disabled", 'disabled')

addMessage = (text)-> $('#email-on-fly-validation').html(text)

jQuery ->

  # on fly validation
  $("input.on-fly-validation").observe_field 0.3, ->
    fieldContainer = $(this).parent().parent()
    email =  $(this).val()
    $.ajax
      url: "/profile/validate_email.json",
      dataType: 'json',
      data: {'email': email}
      success: (data, textStatus, jqXHR)->
        if data
          switch data[0]
            when 'error'
              fieldContainer.addClass('error').removeClass('success')
              addMessage data[1]
              disableButton()
            when 'valid'
              fieldContainer.removeClass('error').addClass('success')
              addMessage data[1]
              enableButton()
            when 'unchanged'
              fieldContainer.removeClass('error').removeClass('success')
              addMessage ''
              enableButton()


  $('#start-changing-password').click ()->
    $('#start-changing-password-block').hide()
    $('#password-block').show()
    $('#password').focus()

  $("#password").observe_field 0.1, ->
    if $('#password').val() == ""
      $('#password-confirmation-block').hide()
    else
      $('#password-confirmation-block').show()

  $("#password-confirmation").observe_field 0.1, ->
    password = $('#password').val()
    passwordConfirmation = $(this).val()
    fieldContainer = $(this).parent().parent()

    errorMessage = $('#password-confirmation-does-not-concide')
    okMessage = $('#password-confirmation-concides')

    if passwordConfirmation == ""
      fieldContainer.removeClass('error').removeClass('success')
      errorMessage.hide()
      okMessage.hide()

    else if password != passwordConfirmation
      fieldContainer.addClass('error').removeClass('success')
      errorMessage.show()
      okMessage.hide()

    else
      fieldContainer.removeClass('error').addClass('success')
      errorMessage.hide()
      okMessage.show()

