# encoding: utf-8
module DocBulkDeletionsMixin
  def process_docs_for_deletion(notification = 'docs.deleted_many')
    if params[:docs] && params[:docs][:selected] && params[:docs][:selected].is_a?(Array)
      counter = 0
      counter_closure = -> { counter += 1 }

      DocumentBase.where('id in (?)', params[:docs][:selected]).find(:all).each do |doc|
        yield doc, counter_closure
      end

      flash[:notice] = notification._(n: counter) unless notification == :ignore
      counter
    else
      false
    end
  end
end
