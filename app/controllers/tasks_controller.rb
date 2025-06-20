class TasksController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: [ :create, :update, :destroy ]
  before_action :set_task, only: %i[ show edit update destroy ]

  def index
    @tasks = Task.includes(:tags).where(user: current_user)
    respond_to do |format|
      format.html
      format.json {
        render json: @tasks.as_json(include: { tags: { only: [ :id, :name ] } })
      }
    end
  end

  def show
  end

  def new
    @task = Task.new(task_params)
    @task.user = current_user # ou algo equivalente

    if @task.save
      respond_to do |format|
        format.html { redirect_to tasks_path }
        format.json { render json: @task, status: :created }
      end
    else
      render :new
    end
  end

  def create
    @task = current_user.tasks.build(task_params)
    respond_to do |format|
      if @task.save
        format.html { redirect_to tasks_path, notice: "Tarefa criada com sucesso." }
        format.json { render json: @task.as_json(include: { tags: { only: [ :id, :name ] } }), status: :created }
      else
        format.html { render :new }
        format.json { render json: @task.errors, status: :unprocessable_entity }
      end
    end
  end

  def edit
  end

  def update
    @task = current_user.tasks.find(params[:id])

    respond_to do |format|
      if @task.update(task_params)
        format.html { redirect_to task_path(@task), notice: "Atualizado" }
        format.json {
          render json: @task.as_json(include: { tags: { only: [ :id, :name ] } })
        }
      else
        format.html { render :edit }
        format.json { render json: @task.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    task = current_user.tasks.find(params[:id])
    task.destroy

    respond_to do |format|
      format.html { redirect_to tasks_path, notice: "Tarefa excluída." }
      format.json { head :no_content }
    end
  end

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :done, tag_ids: [])
  end
end
