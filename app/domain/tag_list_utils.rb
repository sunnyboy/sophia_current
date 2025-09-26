module TagListUtils
  # Just for comparison
  class TagList < Struct.new(:struct)
    def eql?(other)
      TagListUtils.equal?(self.struct, other.struct)
    end

    def ==(other)
      self.eql?(other)
    end
  end

  class << self
    # JSON STRING => LISTS

    def parse_filter_tag_list(string)
      return nil if string.blank?
      result = JSON.parse(string)
      if result.is_a?(Array) && result.size > 0 && result.all?{|tuple| tuple.is_a?(Array) && tuple.size == 2}
        result
      end
    rescue JSON::ParserError
      nil
    end

    def take_simple_terms_from_tag_list(list)
      list.select{|id, _term| id.nil?}.map{|_, term| term}
    end

    def take_ids_from_tag_list(list)
      list.reject{|id, _term| id.nil? || id == -1 }.map{|id, _| id}
    end

    def null_condition_present_in_tag_list?(list)
      list.find{|id, _| id == -1 }
    end

    # returns (1) terms (2) ids (3) NONE flag
    def extract_all(list)
      list.inject([[], [], false]) do |memo, obj|
        id, term = obj
        if id.nil?
          memo[0] << term
        elsif id == -1
          memo[2] = true
        else
          memo[1] << id
        end
        memo
      end
    end

    # LISTS => JSON STRING

    def simple_terms_to_json_tag_list(terms)
      simple_terms_to_tag_list(terms).to_json
    end

    def ids_to_json_tag_list(objects, label_method)
      ids_to_tag_list(objects, label_method).to_json
    end

    def all_to_json_tag_list(terms, objects, label_method, none)
      all_to_tag_list(terms, objects, label_method, none).to_json
    end

    def all_to_tag_list(terms, objects, label_method, none)
      (none ? [[-1, 'filters.none'._]] : []) +
      simple_terms_to_tag_list(terms) +
      ids_to_tag_list(objects, label_method)
    end

    def equal?(str1, str2)
      list1 = parse_filter_tag_list str1
      list2 = parse_filter_tag_list str2

      if list1 && list2

        (take_ids_from_tag_list(list1).sort == take_ids_from_tag_list(list2).sort) &&
          (take_simple_terms_from_tag_list(list1).sort == take_simple_terms_from_tag_list(list2).sort) &&
          (! null_condition_present_in_tag_list?(list1) ^ null_condition_present_in_tag_list?(list2))
      else
        list1 == list2
      end
    end

    private

    def simple_terms_to_tag_list(terms)
      terms.map{|term| [nil, term]}
    end

    def ids_to_tag_list(objects, label_method)
      objects.map{|obj| [obj.id, obj.send(label_method) || '']}
    end
  end
end
