prohibitEmptyFiles = (file, done) ->
  if file.size == 0
    done('Empty file!')
  else
    done()

incrementGlobalPageFileUploadCounter = ->

  counterName = 'file-uploaded-counter'
  storeIn = '#maxfilesexceeded'

  unless $(storeIn).data(counterName)
    $(storeIn).data(counterName, 0)

  $(storeIn).data(counterName, ($(storeIn).data(counterName) + 1) )


jQuery ->

  Dropzone.options.standardDropzone =
    maxFilesize: 50
    maxFiles: 50
    parallelUploads: 3
    maxfilesexceeded: () ->
      $('#maxfilesexceeded').show()

    init: () ->
      this.on("success", (file, responseData) ->

        incrementGlobalPageFileUploadCounter()

        docUrl = responseData['url']

        detailsSection = $('.dz-details', $(file.previewTemplate))

        $(detailsSection).click ()->
          window.location = docUrl
      )

    accept: prohibitEmptyFiles

  Dropzone.options.versionDropzone =
    maxFilesize: 30
    maxFiles: 1
    parallelUploads: 1

    init: () ->
      maxfilesexceeded: (file) ->
        this.removeFile(file)

      this.on("success", (file, responseData) ->
        if comebackUrl = $("#version-dropzone").data("comeback-url")
          window.location = comebackUrl
      )

    accept: prohibitEmptyFiles


  Dropzone.options.contactDropzone =
    maxFilesize: 2
    maxFiles: 1
    parallelUploads: 1
    acceptedFiles: 'image/*'
    accept: prohibitEmptyFiles
    init: () ->

      maxfilesexceeded: (file) ->
        this.removeFile(file)

      this.on("success", (file, responseData) ->

        thumbnail_url = responseData['url']
        thumbnail_key = responseData['key']

        $('.thumbnail-container').html("<image src=\"" + thumbnail_url + '"/>')

        $('#thumbnail-key').val(thumbnail_key)

        this.removeAllFiles(true)

      )


