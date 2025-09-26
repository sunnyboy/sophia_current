# encoding: utf-8
namespace 'app' do
  task count_documents_in_all_sqs: :environment do
    SavedQuery.find_each { |sq| sq.count_documents; sq.save }
  end

  task count_documents_in_all_sq_shares: :environment do
    SavedQueryShare.find_each { |sq_share| sq_share.count_documents; sq_share.save }
  end

  task analyze_readonly_projects: :environment do
    DocumentBase.find_each do |doc|
      if (project_ids = doc.find_missing_readonly_projects) && !project_ids.empty?
        puts "#{doc.id} #{doc.public_name}:"

        project_ids.each do |project_id, document_amount_id|
          project = Project.find(project_id)
          puts "    #{project_id} #{project.name} (document amount #{document_amount_id})"
        end

      end
    end
  end

  task add_missing_readonly_projects: :environment do
    DocumentBase.find_each(&:add_missing_readonly_projects)
  end

  task calculate_badges_for_all_documents: :environment do
    all = DocumentBase.count
    n = 1
    DocumentBase.find_each do |doc|
      percent_ready = sprintf('%.2f', n.to_f / all * 100)
      print "  #{n}/#{all}  #{percent_ready}%  \r"
      n += 1
      doc.calculate_filled_not_filled
      doc.calculate_total_payment_date_amount
      doc.calculate_total_amount_brutto_and_total_amount_netto
      doc.save
    end
  end

  task remove_duplicate_shares: :environment do
    dynamic_saved_query_share_id_table = {}

    Share.where('shares.dynamic_saved_query_share_id is not null').find_each do |share|
      key = "#{share.document_id} #{share.user_id} #{share.share_owner_id} #{share.dynamic_saved_query_share_id}"

      dynamic_saved_query_share_id_table[key] = [] unless dynamic_saved_query_share_id_table.key?(key)

      dynamic_saved_query_share_id_table[key] << share.id
    end

    ok = 0
    doubles = 0

    dynamic_saved_query_share_id_table.each do |_key, ids|
      if ids.size == 1
        ok += 1
      elsif ids.size > 1
        doubles += 1
      else
        fail "#{ids.size}"
      end
    end

    puts "ok: #{ok}"
    puts "doubles: #{doubles}"

    deleted = 0

    dynamic_saved_query_share_id_table.each do |_key, ids|
      if ids.size > 1
        ids[1..-1].each do |id|
          Share.where(id: id).delete_all
          deleted += 1
        end
      end
    end

    puts "deleted: #{deleted}"
  end

  task remove_old_zips: :environment do
    total_size = ZipRequest.total_size

    limit = SIZE_LIMITS[:zip]

    bytes_to_megabytes = ->(b) { b / 1024 / 1024 }

    if total_size <= limit
      puts "zip size is within its limits: #{bytes_to_megabytes.(total_size)}MB / #{bytes_to_megabytes.(limit)}MB"
    else
      bytes_to_delete = total_size - limit

      puts "to be deleted: #{bytes_to_megabytes.(bytes_to_delete)}"

      actually_to_delete = 0

      delete_necessary_number_of_zips = lambda do |zips|
        zips.take_while do|zip_request|
          (actually_to_delete < bytes_to_delete).tap do
            actually_to_delete += zip_request.size
          end
        end.each do|zip_request|
          puts "deleting id: #{zip_request.id} downloaded: #{zip_request.last_downloaded_at}, " \
            "created: #{zip_request.created_at}"
          zip_request.destroy
        end
      end

      delete_necessary_number_of_zips.(ZipRequest.never_downloaded_and_older_than_5_days)

      delete_necessary_number_of_zips.(ZipRequest.ordered_by_download_time)

    end
  end

  task trim_local_cache: :environment do
    du_raw = lambda do |what|
      `du -sbL #{what}`.split("\t")[0].to_i
    end

    du = if RUBY_PLATFORM =~ /darwin/i
      ->(what) { du_raw.(what) * 512 }
    else
      du_raw
    end

    bytes_to_megabytes = ->(b) { b / 1024 / 1024 }

    dir = File.join(Rails.root, FILE_CACHE_RELATIVE_APPLICATION_LOCAL_ROOT[:local])

    size_bytes = du.(dir)

    limit = SIZE_LIMITS[:local]

    actually_to_delete = 0

    if size_bytes < limit

      puts "local cache is within its limits: #{bytes_to_megabytes.(size_bytes)}MB / #{bytes_to_megabytes.(limit)}MB"

    else

      bytes_to_delete = size_bytes - limit

      Dir.glob("#{dir}/**/*").reject do|e|
        File.directory?(e)
      end.map do|e|
        fstat = File.stat(e)
        [e, fstat.atime, fstat.size]
      end.sort do|a, b|
        a[1] <=> b[1]
      end.take_while do|_f, _atime, size|
        (actually_to_delete < bytes_to_delete).tap do
          actually_to_delete += size
        end
      end.each do|f, atime, size|
        puts "deleting #{atime} #{size} #{File.basename(f)}"
        File.unlink f
        directory = File.dirname(f)
        if Dir.glob(File.join(directory, '*')).empty?
          puts "deleting #{directory}"
          Dir.rmdir directory
        end
      end
    end
  end
end
