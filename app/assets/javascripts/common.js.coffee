# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://jashkenas.github.com/coffee-script/

processChangeOfElementTriggeringFormSubmit = ->
  form = this.form
  if $(form).data('remote')
    $.rails.handleRemote($(this.form))
  else
    this.form.submit();


setupElementsTriggeringFormSubmitOnChange = (context) ->
  $('select.element-triggering-form-submit-on-change', context).change(processChangeOfElementTriggeringFormSubmit)
  $('input.element-triggering-form-submit-on-change', context).observe_field(0.3, processChangeOfElementTriggeringFormSubmit)



window['setupElementsTriggeringFormSubmitOnChange'] = setupElementsTriggeringFormSubmitOnChange
window['processChangeOfElementTriggeringFormSubmit'] = processChangeOfElementTriggeringFormSubmit


jQuery ->

  # CLIPBOARD

  $('.clip-button').each (_idx, clip)->
    input = $(clip).prev()

    $(input).bind "propertychange click keyup input paste", ()-> this.select()

    zc = new ZeroClipboard($(clip))
    zc.on(
      'dataRequested',
      (client, args)->
        client.setText $(this).prev().val()
    )

  $(".control-group.error").each (idx, controlGroup)->
    inLineHelp = $('.help-inline.auto-error', controlGroup)
    $('input', controlGroup).focus ->
      inLineHelp.remove()
      $(controlGroup).removeClass('error')



  setupElementsTriggeringFormSubmitOnChange()


  $('.remote-form-which-can-return-access-denied').on('ajax:error', (event, xhr)->
    if xhr.status == 401
      window.location.reload()
  )


  $('form.remote-form-which-can-reload-page-depending-on-server-response').on('ajax:success', (event, data, status, xhr)->
    if $('#doc-editing').data('document-type') == 'DocumentFile'

      docId = $('#doc-editing').data('document-id')

      $.ajax
        url: "/docs/#{docId}/doc_type.json"
        dataType: 'json'

        success: (data, textStatus, jqXHR)->
          if data && data['doc_type'] == 'Document'
            $('.specific-to-documents-not-files').show()
  )



  if $('.reload-page').is('*')
    window['interval'] = window.setInterval(
      -> location.reload()
      4000
    )

