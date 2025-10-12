class AddLendedByIdToBookInstances < ActiveRecord::Migration[8.0]
  def change
    add_column :book_instances, :lended_by_id, :integer
  end
end
