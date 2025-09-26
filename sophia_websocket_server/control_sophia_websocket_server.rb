#!/usr/bin/env ruby

require 'bundler/setup'
require 'daemons'

Daemons.run('sophia_websocket_server.rb')
