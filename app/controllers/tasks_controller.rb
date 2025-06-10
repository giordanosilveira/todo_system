class TasksController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: [ :create, :update, :destroy ]

  def index
    @tasks = Task.all
  end

  def show
  end

  def new
  end

  def edit
  end
end
