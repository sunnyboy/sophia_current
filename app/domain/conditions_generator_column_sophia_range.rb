class ConditionsGeneratorColumnSophiaRange < Wice::Columns::ConditionsGeneratorColumn  #:nodoc:
  def generate_conditions(table_alias, opts)   #:nodoc:
    unless opts.is_a? Hash
      Wice.log 'invalid parameters for the grid integer filter - must be a hash'
      return false
    end

    conditions = [[]]

    if opts[:fr]
      if number = MoneyParser.parse(opts[:fr])
        conditions[0] << " #{@column_wrapper.alias_or_table_name(table_alias)}.#{@column_wrapper.name} >= ? "
        conditions    << prepare_argument(number.to_s)
      else
        opts.delete(:fr)
      end
    end

    if opts[:to]
      if number = MoneyParser.parse(opts[:to])
        conditions[0] << " #{@column_wrapper.alias_or_table_name(table_alias)}.#{@column_wrapper.name} <= ? "
        conditions    << prepare_argument(number.to_s)
      else
        opts.delete(:to)
      end
    end

    if conditions.size == 1
      return false
    end

    conditions[0] = conditions[0].join(' and ')

    conditions
  end

  def prepare_argument(arg)
    arg
  end
end
