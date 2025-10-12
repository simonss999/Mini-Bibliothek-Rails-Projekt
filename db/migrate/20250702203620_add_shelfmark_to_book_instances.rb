class AddShelfmarkToBookInstances < ActiveRecord::Migration[8.0]
  def change
    add_column :book_instances, :shelfmark, :string
  end
end
