# also see tag_like_filters.js.coffee & modal_windows.js.coffee

signal = "sophia:batch-editing-for-changed"

checkIfButtonIsSubmittable = ()->
  if $('#submit-bulk-editing').is(':visible')
    if $('.batch-edit-enabler-checkbox:checked').length == 0
      $('#submit-bulk-editing').addClass('disabled').attr("disabled", true)
    else
      $('#submit-bulk-editing').removeClass('disabled').attr("disabled", false)

jQuery ->

  $('.turn-on').on('keydown change', ()->
    target = $(this).data('turn-on')
    if $(target).is(':visible')
      $(target).prop("checked", true)
      $(this).trigger(signal)
  )


  $('.batch-edit-enabler-checkbox').change checkIfButtonIsSubmittable

  $(window).on signal, checkIfButtonIsSubmittable


