json.extract! book_instance, :id, :book_id, :status, :due_back, :user_id, :created_at, :updated_at
json.url book_instance_url(book_instance, format: :json)
