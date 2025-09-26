class AddSecretAccessCode < ActiveRecord::Migration
  def up
    add_column :documents, :secret_access_code, :string
  end

  def down
    remove_column :documents, :secret_access_code
  end
end
