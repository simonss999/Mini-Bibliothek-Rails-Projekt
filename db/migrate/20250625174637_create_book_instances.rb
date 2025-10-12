class CreateBookInstances < ActiveRecord::Migration[8.0]
  def change
    create_table :book_instances do |t|
      t.references :book, null: false, foreign_key: true
      t.string :shelfmark
      t.date :purchased_at

      t.integer :lended_by_id
      t.integer :reserved_by_id
      t.datetime :checkout_at
      t.date :due_at
      t.datetime :returned_at
      t.references :user, foreign_key: true
      t.timestamps
    end

    add_foreign_key :book_instances, :users, column: :lended_by_id
    add_foreign_key :book_instances, :users, column: :reserved_by_id
  end
end
