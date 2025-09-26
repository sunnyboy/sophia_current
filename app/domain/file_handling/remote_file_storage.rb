# This class doesn't know anything about paths or object documents
# It takes FileHandling::Fp::FilePaths as arguments as the main abstraction over file paths

# /etc/hosts  needed for S3 emulation:
# 127.0.0.1       sophia.localhost

# store(file_paths)
# store_to(source_file_path, remote_file_path)
# number_of_files
# clear!
# clear_async!
# delete_by_path(filename)
# url_for(file_paths)
# url_for_path(path_as_a_string)
# all_zips
# all_zips_without_database_record
# delete_all_zips_without_database_record

EXPIRE_IN = 600000

class FileHandling::RemoteFileStorage
  class RemoteFileStorageNonExistantFile < Exception
  end

  cattr_accessor :use_s3_emulation, :bucket_name

  @@use_s3_emulation = ! Rails.env.production?
  @@bucket_name = @@use_s3_emulation ? 'sophia' : 'sophia.air.' + Rails.env

  USE_CACHE = true

  def initialize
    env = @@use_s3_emulation ? 'emulation' : Rails.env
    config = YAML.load(File.read(Rails.root.to_s + '/config/aws.yml'))[env]

    log "initializing S3 RemoteFileStorage with bucket #{@@bucket_name}"

    config = config.symbolize_keys.merge(provider: :aws, path_style: true)

    @connection = Fog::Storage.new config

    @directory = if @@use_s3_emulation
      @connection.directories.detect{|dir| dir.key == @@bucket_name}
    else
      @connection.directories.get(@@bucket_name)
    end

    unless @directory
      log "creating bucket #{@@bucket_name}"
      @directory = create_bucket
    end
  rescue Excon::Errors::SocketError
    raise 'No connection to S3!'
  end

  def store(file_paths)
    store_to file_paths.full_absolute_path, file_paths.file_specific_path_fragment
  end

  def store_to(source_file_path, remote_file_path)
    log "uploading #{source_file_path} to S3"
    io = File.open source_file_path
    store_io_to(io, remote_file_path)
  end

  def number_of_files
    directory_files.size
  end

  def each_filename
    directory_files.all.each do |f|
      yield f.key unless f.key =~ /\/&/
    end
  end

  def clear!
    each_filename do |filename|
      delete_by_path filename
    end
  end

  def clear_async!
    each_filename do |filename|
      S3FileCleanupWorker.perform_async filename
    end
  end

  # filename is a string
  def delete_by_path(filename)
    log "deleting #{filename} from S3"
    remote_file_header = directory_files.head(filename)
    if remote_file_header
      remote_file_header.destroy
    else
      error "ERROR: S3 does not have file #{filename}"
    end
  end

  def delete_multiple(to_delete)
    to_delete.each do |one_to_delete|
      delete_by_path one_to_delete
    end
  end

  def copy_by_paths(from, to)
    remote_file_header = get_file_header(from)
    if @@use_s3_emulation
      copy_by_paths_by_downloading_and_uploading(remote_file_header, to)
    else
      copy_by_paths_on_server_size(remote_file_header, to)
    end
  rescue FileHandling::RemoteFileStorage::RemoteFileStorageNonExistantFile
  end

  def copy_by_paths_on_server_size(remote_file_header, to)
    remote_file_header.copy(@@bucket_name, to)
  end

  # Fake S3 does not support PUT Object - Copy
  # (http://docs.aws.amazon.com/AmazonS3/latest/API/RESTObjectCOPY.html)
  def copy_by_paths_by_downloading_and_uploading(remote_file_header, to)
    filebody = remote_file_header.body
    io = StringIO.new(filebody)
    store_io_to(io, to)
  end

  def copy(from_paths, to_paths)
    from = from_paths.file_specific_path_fragment
    to   = to_paths.file_specific_path_fragment
    copy_by_paths(from, to)
  end

  def url_for(file_paths, opts = {})
    fp = file_paths.file_specific_path_fragment

    cache_key = key_for_cache(fp, opts)

    u = if USE_CACHE && url = cache.get(cache_key)
      log("got url from cache for #{cache_key}")
      url
    else
      url_for_path fp, opts
    end
  end

  def expiry_time
    Time.zone.now + EXPIRE_IN
  end

  def url_for_path(path, opts = {})
    remote_file_header = get_file_header(path)

    query_opts = {}
    query_opts[:query] = {'response-content-disposition' => 'attachment'} if opts[:force_download]

    expires = expiry_time

    url = remote_file_header.url(expires, query_opts)

    cache_key = key_for_cache(path, opts)

    cache.store(cache_key, url, expires) if USE_CACHE

    url
  end

  def all_zips
    [].tap do |res|
      each_filename do |f|
        res << f if f =~ /^zips\//
      end
    end
  end

  def all_zips_without_database_record
    [].tap do |res|
      all_zips.each do |z|
        if z =~ /documents_(\d+).zip/
          res << z  unless ZipRequest.where(id: Regexp.last_match(1)).first
        end
      end
    end
  end

  def delete_all_zips_without_database_record
    all_zips_without_database_record.each do |z|
      delete_by_path(z)
    end
  end

  protected

  def store_io_to(io, remote_file_path)
    directory_files.create(
      key:  remote_file_path,
      body: io
    )
  end

  def get_file_header(path)
    remote_file_header = directory_files.head(path)

    if remote_file_header.nil?
      raise RemoteFileStorageNonExistantFile.new("error trying form an S3 url for non existant file '#{remote_file_header}'!")
    end
    remote_file_header
  end

  # DO NOT REMOVE UNTIL path_style PROVEN 100% WORKING
  # http://sophia.air.production.s3.amazonaws.com/37/1/corporis.pdf => http://s3.amazonaws.com/sophia.air.production/37/1/corporis.pdf
  # def self.transfrom_url_to_ssl_friendly_scheme url
  #   if ! @@use_s3_emulation && url =~ /^https:/
  #     url.sub(%r!(https://)([\w\.]+)\.(s3.amazonaws.com)(.+)$!){$1 + $3 + '/' + $2 + $4}
  #   else
  #     url
  #   end
  # end

  def key_for_cache(fp, opts = {})
    opts[:force_download] ? "#{fp},download" : fp
  end

  def cache
    @cache ||= FileHandling::FileUrlCache.new
  end

  def directory_files
    @directory.files
  end

  def create_bucket
    @connection.directories.create(key: @@bucket_name)
  end

  def error(msg)
    Rails.logger.error "S3: #{msg}"
  end

  def log(msg)
    Rails.logger.info "S3: #{msg}"
  end
end
