class CreateUsers < ActiveRecord::Migration[7.0] # oder deine Rails-Version
  def change
    create_table :users do |t|
      t.string :family_name
      t.string :given_name
      t.text :address
      t.string :email
      t.string :password
      t.boolean :blocked, default: false
      t.text :remarks
      t.boolean :is_admin, default: false

      t.timestamps
    end
  end
end
