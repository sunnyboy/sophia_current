# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://jashkenas.github.com/coffee-script/


showButtons = (form)->
  $('.actions', $(form)).fadeIn()

hideButtons = (form)->
  $('.actions', $(form)).hide()

showError = (form)->
  $('.alert-error', $(form)).fadeIn()

hideError = (form)->
  $('.alert-error', $(form)).hide()

showSuccess = (form)->
  $('.alert-success', $(form)).fadeIn()

hideSuccess = (form)->
  $('.alert-success', $(form)).hide()


currentRole = (form)->
  $(form).data("current-role-id")

setCurrentRoleBack = (form)->
  $('select', $(form)).val currentRole(form)

# processSuperadminChange = (form)->
#   $('.role-select', $(form)).hide()
#   $('.superadmin-label', $(form)).show()
#   tr = $(form).parent().parent()
#   $('.pause-button', tr).hide()
#   $('.reactivate-button', tr).hide()
#   $('.delete-button', tr).hide()

cancel = (form)->
  hideButtons form
  setCurrentRoleBack form

jQuery ->
  $('.role-picker select').change (event)->

    form = $(this).parent()

    if $(this).val() == (currentRole(form) + "")
      cancel form
    else
      showButtons form
      hideError form
      hideSuccess form

  $('.role-picker .cancel').click (event)->
    form = $(this).parent().parent()
    cancel form
    event.preventDefault()
    false


  $('form.role-picker').on('ajax:success', (event, data, status, xhr)->
    hideButtons this
    showSuccess this
    roleId = $('select', $(this)).val()
    # if roleId == '1' # superadmin
    #   processSuperadminChange this
    $(this).data('current-role-id', roleId)
  )

  $('form.role-picker').on('ajax:error', (event, data, status, xhr)->
    hideButtons this
    showError this
    setCurrentRoleBack this
  )
