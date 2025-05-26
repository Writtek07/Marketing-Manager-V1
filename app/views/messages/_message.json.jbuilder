json.extract! message, :id, :task_id, :phone_number, :name, :sent, :tasks_id, :created_at, :updated_at
json.url message_url(message, format: :json)
