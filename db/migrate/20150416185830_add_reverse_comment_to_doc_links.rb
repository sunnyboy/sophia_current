class AddReverseCommentToDocLinks < ActiveRecord::Migration
  def change
    add_column :document_links, :reverse_comment, :text
  end
end
