class AddCheckoutAtToBookInstances < ActiveRecord::Migration[8.0]
  def change
    add_column :book_instances, :checkout_at, :datetime
  end
end
