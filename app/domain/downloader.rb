class Downloader
  attr_reader :downloaded
  attr_reader :failed
  attr_reader :to_download
  attr_reader :total_bytes

  State = Struct.new(:all_files_number, :percentage_complete, :downloaded,
    :failed,  :to_download, :currently_processed,  :percentage_complete_currently_processed) do
    def to_s
      "#{downloaded.size}/#{all_files_number}" +

      if failed.blank?
        ''
      else
        "failed:#{failed.size}"
      end + ") #{percentage_complete}%"
    end

    def to_hash
      {
        all_files_number:    all_files_number,
        percentage_complete: percentage_complete,
        downloaded:          downloaded,
        failed:              failed,
        to_download:         to_download,
        currently_processed: currently_processed,
        percentage_complete_currently_processed: percentage_complete_currently_processed
      }
    end
  end

  def State.from_hash(h)
    State.new h[:all_files_number],
              h[:percentage_complete],
              h[:downloaded],
              h[:failed],
              h[:to_download],
              h[:currently_processed],
              h[:percentage_complete_currently_processed]
  end

  def initialize(struct)
    @struct = struct

    @downloaded  = []
    @failed      = []
    @to_download = @struct.map{|e| e[0]}

    @total_bytes = @struct.map{|e| e[1]}.sum

    @left_bytes_to_download = @total_bytes
  end

  def percentage_complete
    if @left_bytes_to_download == 0
      100
    else
      (100 - (@left_bytes_to_download.to_f / @total_bytes  * 100)).round
    end
  end

  def state(currently_processed, percentage_complete_currently_processed)
    State.new(@struct.size,
      percentage_complete,
      downloaded,
      failed,
      to_download,
      currently_processed,
      percentage_complete_currently_processed
      )
  end

  def download
    @struct.each_with_index do |struct, i|
      name, bytes, url = struct

      downloaded_bytes_of_currently_processed_file = 0

      yield [:starting, i, name], state(i, 0)

      result = http_download(url, name) do |_, bytesize|
        @left_bytes_to_download -= bytesize
        downloaded_bytes_of_currently_processed_file += bytesize
        yield [:chunk, i, name], state(i, (downloaded_bytes_of_currently_processed_file.to_f / bytes * 100).to_i)
      end

      @to_download -= [name]

      event = if result[0] == :ok

        @downloaded << name
        [:downloaded, i, name, result[1]] # give me my tuples :-(

      else

        @left_bytes_to_download -= bytes
        @failed << name
        [:failed, i, result[1]]

      end

      yield event, state(i, 100)
    end
  end

  protected

  def http_download(url, filename)
    uri = URI.parse(url)

    http = Net::HTTP.new(uri.host, uri.port)

    if uri.scheme.downcase == 'https'
      http.use_ssl = true
    end

    tempfile = nil

    http.request_get(uri.path) do |response|
      case response
      when Net::HTTPNotFound
        return [:failed, '404 - Not Found']

      when Net::HTTPClientError
        return [:failed, "Error: Client Error: #{response.inspect}"]

      when Net::HTTPOK
        tempfile = Tempfile.new("download-#{filename}")
        tempfile.binmode

        response.read_body do |chunk|
          tempfile << chunk
          if block_given?
            yield [:chunk, chunk.size]
          end
        end

      else
        raise "response not caught: #{response}"
      end
    end

    [:ok, tempfile]

  rescue SocketError => e
    [:failed, e.message]
  end
end
