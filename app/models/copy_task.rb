# encoding: utf-8
class CopyTask < ActiveRecord::Base
  belongs_to :user

  belongs_to :from_library, class_name: 'Library'
  belongs_to :to_library,   class_name: 'Library'

  has_many :copy_document_tasks, inverse_of: :copy_task

  def size
    copy_document_tasks.count
  end

  def finished?
    finished_at
  end

  def ok_to_perform_synchronously?
    size < 15
  end

  def validate_permissions!
    unless CopyTask.user_can_copy_from_library?(user, from_library)
      fail "user #{user.id} cannot copy from library #{from_library.id}"
    end

    unless CopyTask.user_can_copy_to_library?(user, from_library, to_library)
      fail "user #{user.id} cannot copy to library #{to_library.id}"
    end

    true
  end

  class << self
    def libraries_to_which_moving_is_allowed(user, library)
      if user.super_admin?
        Library.where([
          'libraries.id != ?',
          library.id
        ])
      else
        user.libraries.where([
          'employments.role <= ? and libraries.id != ?',
          Employment::ROLES[:author],
          library.id
        ])
      end.all
    end

    def user_can_copy_from_library?(user, library)
      ability(user, library).can?(:move_docs, DocumentBase)
    end

    def user_can_copy_to_library?(user, current_library, to_library)
      libs = libraries_to_which_moving_is_allowed(user, current_library)
      libs.index(to_library)
    end

    def ability(user, library)
      Ability.new(user, library)
    end
  end
end

# == Schema Information
#
# Table name: copy_tasks
#
#  id              :integer          not null, primary key
#  move            :boolean
#  user_id         :integer
#  from_library_id :integer
#  to_library_id   :integer
#  started_at      :datetime
#  finished_at     :datetime
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#
