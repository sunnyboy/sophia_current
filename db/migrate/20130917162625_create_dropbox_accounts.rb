class CreateDropboxAccounts < ActiveRecord::Migration
  def change
    create_table :dropbox_accounts do |t|
      t.integer :user_id
      t.string :access_token
      t.string :dropbox_user_id
      t.boolean :access_token_invalid

      t.timestamps
    end
  end
end
