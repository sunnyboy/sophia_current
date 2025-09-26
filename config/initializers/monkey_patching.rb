# https://github.com/rails/rails/issues/5990
# https://github.com/ahawkins/rails/commit/b882a61a744d0ab1be1b2cb1fb27183267b2c8ce
# https://github.com/ahawkins/rails/blob/b882a61a744d0ab1be1b2cb1fb27183267b2c8ce/activerecord/lib/active_record/relation/calculations.rb

module ActiveRecord
  module Calculations

    def pluck(column_name)

      if column_name.is_a?(Symbol) && column_names.include?(column_name.to_s)
        column_name = "#{table_name}.#{column_name}"
      end

      if eager_loading? || (includes_values.present? && references_eager_loaded_tables?)
        return construct_relation_for_association_calculations.pluck(column_name)
      else
        klass.connection.select_all(select(column_name).arel).map! do |attributes|
          klass.type_cast_attribute(attributes.keys.first, klass.initialize_attributes(attributes))
        end
      end
    end

  end
end