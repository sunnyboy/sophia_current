# <payments>

isPaymentEmpty = (paymentContainer)->
  paymentContainer = $(paymentContainer)

  ! $('.date', paymentContainer).val() && ! $('.amount', paymentContainer).val() && ! $('.payment-type-combobox', paymentContainer).val() && ! $('.payment-note', paymentContainer).val() &&  ! $('.contacts', paymentContainer).val()

doesPaymentContainInfo = (paymentContainer)->
  ! isPaymentEmpty(paymentContainer)


allPaymentsContainSomeInfo = ()->
  _.every($('.one-payment'), doesPaymentContainInfo)


hideShowNewPaymentLink = ()->
  if allPaymentsContainSomeInfo()
    $("#new-payment-link").show()
  else
    $("#new-payment-link").hide()

window["hideShowNewPaymentLink"] = hideShowNewPaymentLink

# </payments>

# <document amounts>

isAmountEmpty = (amountContainer)->
  amountContainer = $(amountContainer)

  ! $('.document-amount-amount', amountContainer).val() && ! $('.document-amount-vat', amountContainer).val() && ! $('.document-amount-netto', amountContainer).val() && ! $('.projects', amountContainer).val() &&  ! $('.description', amountContainer).val() &&  ! $('.amount-note', amountContainer).val()

doesAmountContainInfo = (amountContainer)->
  ! isAmountEmpty(amountContainer)


allAmountsContainSomeInfo = ()->
  _.every($('.one-document-amount'), doesAmountContainInfo)


hideShowNewAmountLink = ()->
  if allAmountsContainSomeInfo()
    $("#new-document-amount-link").show()
  else
    $("#new-document-amount-link").hide()

window["hideShowNewAmountLink"] = hideShowNewAmountLink

# </document amounts>

jQuery ->

  $(window).on 'sophia:amount-any-event', ()->
    hideShowNewAmountLink()

  $(window).on 'sophia:payment-any-event', ()->
    hideShowNewPaymentLink()

