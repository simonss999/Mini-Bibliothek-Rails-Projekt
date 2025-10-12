class AddReservedByIdToBookInstances < ActiveRecord::Migration[8.0]
  def change
    add_column :book_instances, :reserved_by_id, :integer
  end
end
