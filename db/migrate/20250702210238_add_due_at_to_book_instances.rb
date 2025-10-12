class AddDueAtToBookInstances < ActiveRecord::Migration[8.0]
  def change
    add_column :book_instances, :due_at, :date
  end
end
