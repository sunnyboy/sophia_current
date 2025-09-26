
setupComboboxes = (context)->

  $(".combobox", context).combobox()

  $(".combobox", context).each (idx, element) ->
    $(element).prev().prev().attr('placeholder', $(element).attr('placeholder'))

  $(".combobox-container input[type=text]", context).attr("autocomplete", "off")


window['setupComboboxes'] = setupComboboxes

setupPaymentTypeComboboxes = (context)->
  $(".one-payment .combobox-container input[type=text]", context).attr("name", "payment[payment_type]")
  $(".one-payment .combobox", context).each (idx, element) ->
    $(element).prev().prev().val($(element).data('value'))

  $(".one-payment .combobox-container input[type=text]", context).observe_field 0.5, processChangeOfElementTriggeringFormSubmit


window['setupPaymentTypeComboboxes'] = setupPaymentTypeComboboxes

jQuery ->

  setupComboboxes()

  $(".share-picker .combobox-container input[type=text]").
    attr("name", "share[share_to]").
    attr("id", "share-to-free-input")

  setupPaymentTypeComboboxes()