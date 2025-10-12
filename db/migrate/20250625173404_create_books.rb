class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    create_table :books do |t|
      t.string :title, null: false
      t.string :publisher
      t.integer :pub_year, default: Time.now.year
      t.integer :edition, default: 1
      t.string :isbn, null: false

      t.timestamps
    end
  end
end
