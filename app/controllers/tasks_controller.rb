class TasksController < ApplicationController
  before_action :set_task, only: %i[ show edit update destroy ]

  # GET /tasks or /tasks.json
  def index
    @tasks = Task.all
    @task = Task.new
  end

  # GET /tasks/1 or /tasks/1.json
  def show
  end

  # GET /tasks/new
  def new
    @task = Task.new
  end

  # GET /tasks/1/edit
  def edit
  end

  # POST /tasks or /tasks.json
  def create
    @task = Task.new(task_params)

    respond_to do |format|
      if @task.save
        TaskProcessorJob.perform_async({'action' => 'enqueue_messages', 'task_id' => @task.id})
        create_cron_job
        format.html { redirect_to @task, notice: "Task was successfully created." }
        format.json { render :show, status: :created, location: @task }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @task.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /tasks/1 or /tasks/1.json
  def update
    respond_to do |format|
      if @task.update(task_params)
        format.html { redirect_to @task, notice: "Task was successfully updated." }
        format.json { render :show, status: :ok, location: @task }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @task.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /tasks/1 or /tasks/1.json
  def destroy
    @task.destroy!

    respond_to do |format|
      format.html { redirect_to tasks_path, status: :see_other, notice: "Task was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  def disable_cron
    task = Task.find(params[:id])
    cron_job_name = "task_#{task.id}_processor"
    Sidekiq::Cron::Job.find(cron_job_name)&.destroy
    flash[:notice] = "Cron job for task #{task.name} has been disabled."
    redirect_to tasks_path
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_task
      @task = Task.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def task_params
      params.require(:task).permit(:name, :file_path, :daily_limit, :current_line, :completed, :content_sid)
    end    

    def create_cron_job
      cron_job_name = "task_#{@task.id}_processor"
  
      Sidekiq::Cron::Job.create(
        name: cron_job_name,
        cron: "0 9 * * *", # Run every day at 9 AM
        class: "MessageSenderJob",
        args: [@task.id],
        queue: 'marketing'
      )
    end
end
