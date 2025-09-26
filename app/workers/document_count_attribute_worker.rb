# encoding: utf-8
class DocumentCountAttributeWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :sophia_default

  # DocumentCountAttributeWorker.perform_async(:project, 42)

  TYPES = {
    'project'  =>  Project,
    'contact'  =>  Contact,
    'category' =>  Category
  }

  def perform(attribute_type, attribute_ids)
    attribute_ids.uniq.each do |attribute_id|
      if (t = TYPES[attribute_type]) && obj = t.where(id: attribute_id).first
        obj.recalculate_document_count
      end
    end
  end
end
