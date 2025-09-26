module TagBatchEditingTools
  class << self
    MATCH_DELETION = /^\s*-\s*/

    def process_tags_from_form(tags_from_form_raw)
      return nil if tags_from_form_raw.nil?
      canonized = tags_from_form_raw.split(',').map(&:strip).reject{|t| t ==  ''}

      tags_to_delete, tags_to_add = canonized.partition{|tag| tag =~ MATCH_DELETION}

      tags_to_delete = tags_to_delete.map{|tag| tag.gsub(MATCH_DELETION, '').downcase}

      if tags_to_delete.empty? && tags_to_add.empty?
        nil
      else
        [tags_to_delete, tags_to_add]
      end
    end

    def calculate_new_tags_for_document(existing_tag_set_as_objects, tags_to_delete, tags_requested_for_addition)
      existing_tag_set = existing_tag_set_as_objects.map(&:to_s)

      existing_tag_set_downcased = existing_tag_set.map(&:downcase)

      tags_requested_for_addition_downcased = tags_requested_for_addition.map(&:downcase)

      tags_to_add = []
      tags_requested_for_addition.each_with_index do |tag_to_add, idx|
        unless existing_tag_set_downcased.index(tags_requested_for_addition_downcased[idx])
          tags_to_add << tag_to_add
        end
      end

      new_tag_set = existing_tag_set +  tags_to_add

      new_tag_set = new_tag_set.reject do |candidate_tag|
        tags_to_delete.index(candidate_tag.downcase.strip)
      end

      new_tag_set
    end
  end
end
