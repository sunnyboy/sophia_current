# encoding: utf-8
class ManualDropboxImportWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def perform(import_id)
    import = DropboxManualImport.find(import_id)

    library = import.library
    user    = import.user

    return unless library && user

    downloader = Downloader.new import.struct

    downloader.download do |event, state|
      case event[0]
      when :starting
        debug(event, state)
        on_progress_change(import, event, state)
      when :chunk
        debug(event, state)
        on_progress_change(import, event, state)
      when :downloaded

        _, _, filename, tempfile = event

        doc = DocumentFile.create_from_tempfile(
          filename,
          tempfile,
          'unknown',
          library,
          user
        )

        debug(event, state)
        on_progress_change(import, event, state, doc.id)

      when :failed
        debug(event, state)
        on_progress_change(import, event, state)
      end
    end
  end

  private

  def on_progress_change(import, event, state, created_doc_id = nil)
    state_as_hash = state.to_hash

    import.state = state_as_hash
    import.save

    uri = URI("http://#{WEBSOCKET_SERVER_HTTP_HOST_FOR_NOTIFICATIONS}:#{WEBSOCKET_SERVER_HTTP_PORT_FOR_NOTIFICATIONS}/dropbox_progress/#{import.id}")

    state_and_event_for_websocket_server = {
      percentage_complete: state_as_hash[:percentage_complete],
      action:              event[0],
      currently_processed: event[1],
      name:                event[2],
      percentage_file:     state[:percentage_complete_currently_processed]
    }

    state_and_event_for_websocket_server[:doc_id] = created_doc_id if created_doc_id

    uri.query = URI.encode_www_form(state_and_event_for_websocket_server)

    Thread.new do
      begin # we want the downloading to continue even if notifying the websocket server fails
        Net::HTTP.get_response(uri)
      rescue
        STDERR.puts $ERROR_INFO.inspect
      end
    end
  end

  def debug(_event, _state)
    # p event
    # puts state.to_s
    # puts
    # puts
  end
end
