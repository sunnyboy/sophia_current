class AddCountsToAttributes < ActiveRecord::Migration
  def change
    add_column :projects,
      :document_count,
      :integer,
      default: 0

    add_column :categories,
      :document_count,
      :integer,
      default: 0

    add_column :contacts,
      :document_senders_count,
      :integer,
      default: 0

    add_column :contacts,
      :document_recipients_count,
      :integer,
      default: 0
  end
end
