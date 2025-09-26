class AddGlobalScopeToLibraries < ActiveRecord::Migration
  def change
    add_column :libraries, :global_attribute_scope, :boolean
  end
end
