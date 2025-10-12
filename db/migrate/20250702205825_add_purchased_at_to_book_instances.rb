class AddPurchasedAtToBookInstances < ActiveRecord::Migration[8.0]
  def change
    add_column :book_instances, :purchased_at, :datetime
  end
end
