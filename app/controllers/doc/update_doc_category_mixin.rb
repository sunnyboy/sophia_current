module Doc::UpdateDocCategoryMixin
  def update_doc_category(categories_as_tags, doc, library)
    if categories_as_tags

      recalculate_filled_not_filled = ->(){
        doc.calculate_filled_not_filled
        doc.save
      }

      if (list = TagListUtils.parse_filter_tag_list(categories_as_tags)) && last_term = list[-1]

        category_id, deletion_mode = if last_term[0] < 0
          [last_term[0].abs, true]
        else
          [last_term[0],     false]
        end

        active_relation = library.global_attribute_scope ? Category : library.categories

        if last_term[0] && category = active_relation.where(id: category_id).first
          do_update_category(doc, category, deletion_mode)
          recalculate_filled_not_filled.()
        end

      else
        if doc.category
          DocumentCountAttributeWorker.perform_in(1, :category, [doc.category.id])
        end
        doc.category = nil
        recalculate_filled_not_filled.()
      end
      true
    else
      false
    end
  end

  def do_update_category(doc, new_category, deletion_mode)
    if deletion_mode
      if doc.category == new_category
        DocumentCountAttributeWorker.perform_in(1, :category, [doc.category.id])
        doc.category = nil
      end
    else
      DocumentCountAttributeWorker.perform_in(1, :category, [new_category.id])
      doc.category = new_category
    end
  end
end
