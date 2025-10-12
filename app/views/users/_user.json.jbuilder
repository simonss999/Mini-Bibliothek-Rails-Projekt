json.extract! user, :id, :name, :email, :blocked, :admin, :created_at, :updated_at
json.url user_url(user, format: :json)
