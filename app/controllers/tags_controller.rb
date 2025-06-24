class TagsController < ApplicationController
  before_action :require_login
  before_action :require_admin, only: [ :create, :update, :destroy ]
  before_action :set_tag, only: [ :edit, :update, :show, :destroy ]

  def index
    render json: Tag.all
  end

  def show
  end

  def new
    @tag = Tag.new
    @from_task_id = params[:from_task_id]
  end

  def create
    tag = Tag.new(tag_params)
    if tag.save
      render json: tag, status: :created
    else
      render json: tag.errors, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @tag.update(tag_params)
      redirect_to tags_path, notice: "Tag atualizada com sucesso."
    else
      render :edit
    end
  end

  def destroy
    tag = Tag.find(params[:id])
    if tag.destroy
      respond_to do |format|
        format.html { redirect_to tags_path, notice: "Tag removida com sucesso." }
        format.json { head :no_content }
      end
    else
      respond_to do |format|
        format.html { redirect_to tags_path, alert: "Erro ao remover a tag." }
        format.json { render json: tag.errors, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_tag
    @tag = Tag.find(params[:id])
  end

  def tag_params
    params.require(:tag).permit(:name)
  end

  def require_admin
    unless current_user&.admin?
      respond_to do |format|
        format.html { head :forbidden }
        format.json { render json: { error: "Acesso não autorizado." }, status: :forbidden }
      end
    end
  end
end
