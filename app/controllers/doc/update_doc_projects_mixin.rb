# encoding: utf-8
module  Doc::UpdateDocProjectsMixin
  def update_projects(doc, params_projects_as_tags, library)
    if params_projects_as_tags

      project_ids_after = []

      project_ids_before = doc.projects.map(&:id)

      all_projects = if list = TagListUtils.parse_filter_tag_list(params_projects_as_tags)

        project_ids_after = ids = TagListUtils.take_ids_from_tag_list(list)

        active_relation = library.global_attribute_scope ? Project : library.projects

        active_relation.where('projects.id in (?)', ids).all
      else
        []
      end
      doc.set_projects all_projects

      DocumentCountAttributeWorker.perform_in(
        1, :project, (project_ids_after + project_ids_before))

      true
    else
      false
    end
  end

  def update_projects_retaining_old_projects(doc, _params_projects_as_tags, preprocessed_data)
    if preprocessed_data.nil?
      doc.set_projects []
    else

      ids_of_newly_requested_projects, ids_of_newly_requested_projects_to_be_deleted, projects_table = preprocessed_data

      # just in case the same id is present both for adding and deletion, deletion takes precedence
      ids_of_newly_requested_projects = ids_of_newly_requested_projects - ids_of_newly_requested_projects_to_be_deleted

      ids_of_existing_projects = doc.projects.pluck('projects.id')

      ids_to_set = ids_of_newly_requested_projects - ids_of_existing_projects

      ids_to_delete = ids_of_existing_projects & ids_of_newly_requested_projects_to_be_deleted

      projects_to_add = ids_to_set.map { |id| projects_table[id] }

      projects_to_remove = ids_to_delete.map { |id| projects_table[id] }

      projects_to_add.each do |project_to_add|
        doc.projects << project_to_add
      end

      projects_to_remove.each do |project_to_remove|
        doc.projects.delete(project_to_remove)
      end
    end
  end
end
