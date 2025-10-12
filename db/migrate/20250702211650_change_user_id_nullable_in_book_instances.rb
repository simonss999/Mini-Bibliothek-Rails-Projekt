class ChangeUserIdNullableInBookInstances < ActiveRecord::Migration[8.0]
  def change
    change_column_null :book_instances, :user_id, true
  end
end
