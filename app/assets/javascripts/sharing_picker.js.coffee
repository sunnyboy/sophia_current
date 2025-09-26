analyzeComboboxValueAndChangeStatus = (self, comboboxInput, shareButton, shareMessage, userInAnotherLibraryMessage)->

  if ! $(comboboxInput).val() # not doing this if a select value is selected
    enteredValue = $(self).val()
    if isValidEmail(enteredValue)
      jQuery.getJSON('/other_library_users.json', "email=" + encodeURIComponent(enteredValue), (data, textStatus, jqXHR) ->
        if data # found in another library
          activateSharingControls(shareButton, shareMessage)
          showUserFromAnotherLibrary(userInAnotherLibraryMessage, data)
        else if can_share_hoc(comboboxInput) # ad-hoc sharing
          activateSharingControls(shareButton, shareMessage)
          hideUserFromAnotherLibrary(userInAnotherLibraryMessage)
        else # valid email but no permissions to share to ad-hoc users
          deactivateSharingControls(shareButton, shareMessage)
          hideUserFromAnotherLibrary(userInAnotherLibraryMessage)
      )
    else # ain't no email
      deactivateSharingControls(shareButton, shareMessage)
      hideUserFromAnotherLibrary(userInAnotherLibraryMessage)
  else
    hideUserFromAnotherLibrary(userInAnotherLibraryMessage)

can_share_hoc = (element)->
  $(element).data('can-share-ad-hoc')

showUserFromAnotherLibrary = (userInAnotherLibraryMessage, data) ->
  if data['email'] && data['name']
    $(userInAnotherLibraryMessage).show()
    $("#{userInAnotherLibraryMessage} .name").html(data['name'])
    $("#{userInAnotherLibraryMessage} .email").html(data['email'])

hideUserFromAnotherLibrary = (userInAnotherLibraryMessage) ->
  $(userInAnotherLibraryMessage).hide()
  $("#{userInAnotherLibraryMessage} .name").html('')
  $("#{userInAnotherLibraryMessage} .email").html('')

deactivateSharingControls = (shareButton, shareMessage)->
  $(shareButton).addClass('disabled').removeClass('btn-primary')
  $(shareMessage).hide()

activateSharingControls = (shareButton, shareMessage)->
  $(shareButton).removeClass('disabled').addClass('btn-primary')
  $(shareMessage).show()


initUserPicker = (initialSelectorForComboboxInput, combobox, comboboxInput, comboboxFreeInputNoBang, comboboxFreeInput, shareButton, shareMessage, userInAnotherLibraryMessage)->

  $(initialSelectorForComboboxInput).
    attr("name", "share[share_to]").
    attr("id", comboboxFreeInputNoBang).
    attr("autocomplete", "off")

  # picking the value from the dropdown list
  $(combobox).bind 'change', ->
    if $(comboboxInput).val()
      activateSharingControls(shareButton, shareMessage)
    else
      deactivateSharingControls(shareButton, shareMessage)

  $(comboboxFreeInput).observe_field(0.3, ()->
    analyzeComboboxValueAndChangeStatus(this, comboboxInput, shareButton, shareMessage, userInAnotherLibraryMessage)
  )


jQuery ->

  initialSelectorForComboboxInput = '.share-picker .combobox-container input[type=text]'
  combobox                        = '.share-combobox'
  comboboxInput                   = '#share_user_id'
  comboboxFreeInputNoBang         = 'share-to-free-input'
  comboboxFreeInput               = '#' + comboboxFreeInputNoBang
  shareButton                     = '.share-button'
  shareMessage                    = '.share-message'
  userInAnotherLibraryMessage     = '.user-in-another-library'


  initUserPicker(
    initialSelectorForComboboxInput,
    combobox,
    comboboxInput,
    comboboxFreeInputNoBang,
    comboboxFreeInput,
    shareButton,
    shareMessage,
    userInAnotherLibraryMessage
  )

  initialSelectorForComboboxInput_bs = '.share-picker-bs .combobox-container input[type=text]'
  combobox_bs                        = '.share-combobox-bs'
  comboboxInput_bs                   = '#share-user-id-bs'
  comboboxFreeInputNoBang_bs         = 'share-to-free-input-bs'
  comboboxFreeInput_bs               = '#' + comboboxFreeInputNoBang_bs
  shareButton_bs                     = '.share-button-bs'
  shareMessage_bs                    = '.share-message-bs'
  userInAnotherLibraryMessage_bs     = '.user-in-another-library-bs'


  initUserPicker(
    initialSelectorForComboboxInput_bs,
    combobox_bs,
    comboboxInput_bs,
    comboboxFreeInputNoBang_bs,
    comboboxFreeInput_bs,
    shareButton_bs,
    shareMessage_bs,
    userInAnotherLibraryMessage_bs
  )

