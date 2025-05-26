class MessageSenderJob
  include Sidekiq::Job

  sidekiq_options retry: false, queue: :marketing

  def perform(task_id)
    task = Task.find(task_id)
    puts task
    return if task.completed?

    messages = task.messages.where(sent: false).limit(task.daily_limit)
    from_number = Rails.application.credentials.dig(:TWILIO_PHONE_NUMBER) || ENV['TWILIO_PHONE_NUMBER']
    content_sid = task.content_sid
    @client = Twilio::REST::Client.new  
    
    total = messages.count
    success = 0
    failure = 0
    messages.each do |message|
      begin
        response = @client
                .api
                .v2010
                .messages
                .create(
                  content_sid: content_sid,
                  to: "whatsapp:+91#{message.phone_number}",
                  from: "whatsapp:#{from_number}",
                  content_variables: {
                    '2' => message.name
                  }.to_json
                )
        puts response.body       
        message.update(sent: true, sent_at: DateTime.now)
        success += 1
      rescue Twilio::REST::RestError => e
        # Rails.logger.error "Failed to send message to #{message.phone_number}: #{e.message}"
        puts "Failed to send message to #{message.phone_number}: #{e.message}"
        failure += 1
      end
      puts "#######################"
      puts total, success, failure
    end

    # Update task progress
    task.update(
      current_line: task.current_line + total,
      success_count: task.success_count + success,
      failure_count: task.failure_count + failure,
      completed: task.messages.where(sent: false).empty?
    )

    disable_cron(task) if task.completed?
  end

  private

  def disable_cron(task)
    cron_job_name = "task_#{task.id}_processor"
    Sidekiq::Cron::Job.find(cron_job_name)&.destroy
  end
end
