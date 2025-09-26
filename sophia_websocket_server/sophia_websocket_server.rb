#!/usr/bin/env ruby

require 'bundler/setup'

require 'em-websocket'
require 'em-http-server'
require 'json'
require 'uri'

PORT = 8080
HOST = '0.0.0.0'

HTTP_PORT = 8081
HTTP_HOST = 'localhost' # to do: change


def log(message)
  puts message if ENV['VERBOSE']
end

class DropboxManualImportHandler

  attr_reader :failed_parsing, :import_id

  def initialize(websocket, handshake)
    @websocket = websocket

    log "handshake: #{handshake.path} #{handshake.query_string} from #{handshake.origin}"

    failed_parsing = if handshake.query_string && handshake.query_string =~ /id=(\d+)/
      @import_id = $1.to_i
      log "import id #{@import_id}"
      false
    else
      log "cannot parse query_string #{handshake.query_string}"
      true
    end

    @progress = 0

    @progress_one_file = 0

    @last_state_sent = false
  end


  def foo
    @timer = EM.add_periodic_timer(1) {
      if @progress < 101
        @progress += 5
        send_state
      else
        @timer.cancel
      end
    }
  end

  def set_state state
    new_progress = state['percentage_complete'].to_i
    new_progress_one_file = state['percentage_file'].to_i

    if state['action'] != 'chunk' ||
        ((@progress < new_progress) || (@progress == new_progress && @progress_one_file < new_progress_one_file))
      @state = state
      @progress = new_progress
      @progress_one_file = new_progress_one_file
      @last_state_sent = false
    end
  end

  def send_state
    unless @last_state_sent
      @websocket.send(@state.to_json)
      @last_state_sent = true
    end
  end

end

class HandlerTable
  attr_reader :request_path

  def initialize(request_path, klass)
    @request_path, @klass = request_path, klass
    @table = Hash.new
    @table_by_import_ids = Hash.new
  end

  def new_handler(websocket, handshake)
    handler = @klass.new(websocket, handshake)
    if handler.failed_parsing
      nil
    else
      @table[websocket.object_id] = handler
      @table_by_import_ids[handler.import_id] ||= []
      @table_by_import_ids[handler.import_id] << websocket.object_id
      count_log
      handler
    end
  end

  def handler_for(websocket_or_integer)
    id = websocket_or_integer.is_a?(Numeric) ? websocket_or_integer : websocket.object_id
    @table[id]
  end


  def handlers_for_import_id(import_id)
    return [] unless @table_by_import_ids.has_key?(import_id)

    dead_and_alive_handlers = @table_by_import_ids[import_id].map{|websocket_object_id|
      [websocket_object_id, handler_for(websocket_object_id)]
    }

    websocket_object_ids_of_dead_handlers = dead_and_alive_handlers.select{|websocket_object_id, handler|
      handler.nil?
    }.map{|websocket_object_id, handler|
      websocket_object_id
    }

    @table_by_import_ids[import_id] -= websocket_object_ids_of_dead_handlers

    dead_and_alive_handlers.map{|websocket_object_id, handler|
      handler
    }.compact

  end


  def remove_handler_for(websocket)
    log "Connection closed"
    @table.delete websocket.object_id
    count_log
  end

  private

  def count_log
    log "#{request_path} handlers: #{@table.size}"
  end

end

$dropbox_import_handler_table = HandlerTable.new('/dropbox_progress', DropboxManualImportHandler)


class HTTPNotificationHandler < EventMachine::HttpServer::Server

  def process_http_request

    if @http_request_uri =~ /\/dropbox_progress\/(\d+)/

      id = $1.to_i

      params = Hash[URI.decode_www_form(@http_query_string)]

      $dropbox_import_handler_table.handlers_for_import_id(id).each do |handler|
        handler.set_state params
        handler.send_state
      end

    end


    response = EM::DelegatedHttpResponse.new(self)
    response.status = 200

    response.send_response
  end

  def http_request_errback error
  end

end

EM.run do

  EM::start_server(HTTP_HOST, HTTP_PORT, HTTPNotificationHandler)

  EM::WebSocket.run(host: HOST, port: PORT) do |websocket|

    websocket.onopen do |handshake|

      case handshake.path
      when $dropbox_import_handler_table.request_path
        handler = $dropbox_import_handler_table.new_handler(websocket, handshake)

        if handler.nil?
          log "failed to initialize handler for #{handshake.inspect}"
          websocket.close
        end

      else
        log "handshake not understood #{handshake.inspect}"
        websocket.close
      end
    end

    websocket.onclose do
      $dropbox_import_handler_table.remove_handler_for(websocket)
    end

    # websocket.onmessage do |msg|

  end
end

