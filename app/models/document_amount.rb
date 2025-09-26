class DocumentAmount < ActiveRecord::Base
  # attr_accessible :amount, :description, :document_id, :netto, :note, :project_id, :vat

  belongs_to :document, class_name: 'DocumentBase', foreign_key: 'document_id', inverse_of: :document_amounts

  belongs_to :project, inverse_of: :document_amounts

  has_one :documents_project

  before_save :make_vat_zero_if_empty

  def update_project(_project_id)
    old_project = self.project

    new_project = if _project_id
      if document.library.global_attribute_scope
        Project
      else
        document.library.projects
      end.where(id: _project_id).first

    end

    self.project = new_project

    if old_project.nil? && new_project
      assign_new_project_to_document new_project
    elsif old_project && new_project.nil?
      remove_old_project_to_document old_project
    elsif old_project != new_project
      lambda1 = remove_old_project_to_document old_project
      lambda2 = assign_new_project_to_document new_project
      ->{
          lambda1.()
          lambda2.()
      }
    else
      Proc.new{false}
    end
  end

  def cleanup!
    if project
      remove_old_project_to_document(project).()
    else
      false
    end
  end

  def self.remove_empty_for(document)
    sql = %!
      delete from document_amounts
      where
      document_id = #{document.id}
      and (`amount` is null or `amount`  = 0)
      and (`vat` is null or `vat` = 0)
      and (`netto` is null or `netto` = 0)
      and `project_id` is null
      and trim(ifnull(`note`, '')) = ''
      and trim(ifnull(`description`, '')) = '' !

    connection.execute sql
  end

  private

  def there_are_other_amounts_with_the_same_project?
    if project
      document.document_amounts
        .where(project_id: project.id)
        .where(['document_amounts.id != ?', id]).count > 0
    end
  end

  def remove_projects_linked_to_amounts(_project)
    document.documents_projects
      .where(
        ['documents_projects.document_amount_id is not null and documents_projects.project_id = ?',
         _project.id]).delete_all
  end

  def assign_new_project_to_document(_project)
    if document.documents_projects.where(project_id: _project.id).first
      Proc.new{false} # already there
    else
      ->{
          document.documents_projects.create(project_id: _project.id, document_amount_id: id)
          true
      }
    end
  end

  def remove_old_project_to_document(_project)
    if there_are_other_amounts_with_the_same_project?
      Proc.new{false} # hold on removing it
    else
      ->{
          remove_projects_linked_to_amounts _project
          true
      }
    end
  end

  def make_vat_zero_if_empty
    self.vat = 0 if vat.blank? && (! amount.blank? || ! netto.blank?)
  end
end

# == Schema Information
#
# Table name: document_amounts
#
#  id          :integer          not null, primary key
#  amount      :decimal(10, 2)
#  vat         :integer
#  netto       :decimal(10, 2)
#  project_id  :integer
#  description :string(255)
#  note        :string(255)
#  document_id :integer
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
