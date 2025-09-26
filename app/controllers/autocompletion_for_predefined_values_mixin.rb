# encoding: utf-8
module AutocompletionForPredefinedValuesMixin
  def filter_predefined_values(list)
    term = params[:term]

    list.select do |struct|
      struct[:name].downcase.index term
    end
  end
end
