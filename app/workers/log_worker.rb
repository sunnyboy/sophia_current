# encoding: utf-8
class LogWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  def self.program(library, action, opts = {}, async = true)
    opts.keys.each do |key|
      next if opts[key].nil?
      obj  = opts[key]
      opts[key] = [obj.class.name, obj.id]
    end

    library_id = library ? library.id : nil

    if async
      LogWorker.perform_async(library_id, action, opts, Time.zone.now)
    else
      LogWorker.new.perform(library_id, action, opts, Time.zone.now)
    end
  end

  def perform(library_id, action, opts, created_at)
    opts.keys.each do |key|
      classname, id  = opts[key]
      opts[key.intern] = classname.constantize.where(id: id).first
    end

    opts[:created_at] = created_at

    library = library_id ? Library.find(library_id) : nil

    Event.register(library, action, opts)
  end
end
