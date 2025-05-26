module TasksHelper
  def tasks_status_badge_color(status)
    case status
    when true
      'bg-green-100 text-green-800 text-xs font-medium me-2 px-2.5 py-0.5 rounded-full dark:bg-green-900 dark:text-green-300'    
    else
      'bg-indigo-200 text-indigo-800 text-xs font-medium me-2 px-2.5 py-0.5 rounded-full dark:bg-indigo-900 dark:text-indigo-300'      
    end
  end

  def cron_status_badge(task_id)
    cron_job_name = "task_#{task_id}_processor"
    job = Sidekiq::Cron::Job.find(cron_job_name) rescue nil
    if job.present?
      'bg-yellow-200 text-yellow-800 text-xs font-medium me-2 px-2.5 py-0.5 rounded-full dark:bg-yellow-900 dark:text-yellow-300'  
    else
      'bg-red-200 text-red-800 text-xs font-medium me-2 px-2.5 py-0.5 rounded-full dark:bg-red-900 dark:text-red-300'  
    end
  end

  def cron_status_check(task_id)
    cron_job_name = "task_#{task_id}_processor"
    job = Sidekiq::Cron::Job.find(cron_job_name) rescue nil
    if job.present?
      "Cron Enabled"
    else
      "Cron Disabled"
    end
  end
end
