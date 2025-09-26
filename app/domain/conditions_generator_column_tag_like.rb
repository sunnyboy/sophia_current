class ConditionsGeneratorColumnTagLike < Wice::Columns::ConditionsGeneratorColumn
  class << self
    def generate_conditions(opts, table_name, column_name, string_matching_operators)
      begin
        opts = JSON.parse(opts)
      rescue JSON::ParserError
        return false
      end

      return false if ! opts.is_a?(Array) || opts.empty?

      generate_conditions_from_list(opts, table_name, column_name, string_matching_operators)
    end

    # a little bit of hardcoding
    FIELDS_FOR_WHICH_ID_MATCHING_SHOULD_HAPPEN_ON_THESE_FIELDS_NOT_ON_IDS = %w(paid filled)
    BOOLEAN_FIELDS = []

    def generate_conditions_from_list(opts, table_name, column_name, string_matching_operators)
      res = opts.inject([[]]) do |memo, element|
        element_id, string_fragment = element
        if element_id

          db_field = if FIELDS_FOR_WHICH_ID_MATCHING_SHOULD_HAPPEN_ON_THESE_FIELDS_NOT_ON_IDS.index(column_name)
            column_name
          else
            'id'
          end

          memo[0] << "#{table_name}.#{db_field} "

          if element_id == -1
            memo[0][-1] << 'IS NULL'
          else
            if BOOLEAN_FIELDS.index(column_name)
              if element_id.to_i == 1
                memo[0][-1] << 'is true'
              else
                memo[0][-1] << 'is not true'
              end
            else
              memo[0][-1] << '= ?'
              memo << element_id
            end
          end
        elsif ! FIELDS_FOR_WHICH_ID_MATCHING_SHOULD_HAPPEN_ON_THESE_FIELDS_NOT_ON_IDS.index(column_name)
          memo[0] << "#{table_name}.#{column_name} #{string_matching_operators} ?"
          memo << '%' + string_fragment + '%'
        end

        memo
      end.tap{|result| result[0] = result[0].join(' or ')}
    end
  end

  def generate_conditions(table_alias, opts)
    ::ConditionsGeneratorColumnTagLike.generate_conditions(
      opts,
      @column_wrapper.alias_or_table_name(table_alias),
      @column_wrapper.name,
      ::Wice.get_string_matching_operators(@column_wrapper.model)
    )
  end
end
