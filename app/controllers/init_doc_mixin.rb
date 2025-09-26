# encoding: utf-8
module InitDocMixin
  def init_doc
    init_doc_or_parent :id
  end

  def init_parent
    init_doc_or_parent :doc_id
  end

  def init_doc_or_parent(key)
    @doc = DocumentBase.find(params[key])

    if @current_user_or_adhoc && !try_to_load_library_of_an_object_and_redirect_if_failed(@doc)
      return false
    end

    decorate_doc
  end

  def cleanup_empty_payments_and_amounts
    Payment.remove_empty_for @doc
    DocumentAmount.remove_empty_for @doc
  end

  def decorate_doc
    @doc = DocumentDecorator.decorate(@doc) if @doc
  end
end
