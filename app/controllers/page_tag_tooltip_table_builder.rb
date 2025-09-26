# encoding: utf-8
module PageTagTooltipTableBuilder
  class << self
    def build(params, library)
      if params[:docs] && params[:docs][:f]

        {}.tap do |table|
          if params[:docs][:f]['projects.code'] &&
             (res = build_for(params[:docs][:f]['projects.code'], library, :projects)) &&
             !res.empty?
            table[:projects] = res
          end

          if params[:docs][:f]['categories.code'] &&
             (res = build_for(params[:docs][:f]['categories.code'], library, :categories)) &&
             !res.empty?
            table[:categories] = res
          end
        end.to_json
      end
    end

    def build_for(params, library, assoc)
      if (list = TagListUtils.parse_filter_tag_list(params)) &&
         (ids = TagListUtils.take_ids_from_tag_list(list)) &&
         !ids.empty?

        {}.tap do |res|
          library
            .send(assoc)
            .where(["#{assoc}.id in (?) ", ids])
            .select("#{assoc}.name, #{assoc}.code, #{assoc}.id").each do |found_object|
            res[found_object.id] = found_object.name
          end
        end
      end
    end
  end
end
