class TaskProcessorJob
  include Sidekiq::Job
  sidekiq_options retry: false, queue: :marketing


  def perform(args)
    if args['action'] == 'enqueue_messages'
      self.send(args['action'], args['task_id'])      
    end
    # Task.where(completed: false).find_each do |task|
    #   MessageSenderJob.perform_async(task.id)
    # end
  end

  private
  
  def enqueue_messages(id)
    @task = Task.find(id)
    file_path = @task.file_path.file.file
    CSV.foreach(file_path, headers: true).with_index(1) do |row, idx|
      phone_number, name = row['Phone'], row['Name']
      @task.messages.create!(phone_number: phone_number, name: name)
    end
  end
end
