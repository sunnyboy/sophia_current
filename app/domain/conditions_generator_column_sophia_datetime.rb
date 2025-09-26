class ConditionsGeneratorColumnSophiaDatetime < Wice::Columns::ConditionsGeneratorColumnDatetime
  def generate_conditions(table_alias, opts)   #:nodoc:
    conditions = [[]]
    if opts[:fr]
      conditions[0] << " cast(#{@column_wrapper.alias_or_table_name(table_alias)}.#{@column_wrapper.name} as date) >= ? "
      conditions << opts[:fr]
    end

    if opts[:to]
      conditions[0] << " cast(#{@column_wrapper.alias_or_table_name(table_alias)}.#{@column_wrapper.name} as date) <= ? "
      conditions << (opts[:to])
    end

    return false if conditions.size == 1

    conditions[0] = conditions[0].join(' and ')
    conditions
  end
end
