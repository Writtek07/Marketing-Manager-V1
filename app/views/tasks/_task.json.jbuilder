json.extract! task, :id, :name, :file_path, :daily_limit, :current_line, :completed, :created_at, :updated_at
json.url task_url(task, format: :json)
