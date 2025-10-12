class AddMissingFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :family_name, :string
    add_column :users, :given_name, :string
    add_column :users, :address, :text
    add_column :users, :remarks, :text
    add_column :users, :is_admin, :boolean
  end
end
