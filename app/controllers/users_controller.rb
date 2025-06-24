class UsersController < ApplicationController
  # ✅ Torna públicas as actions `new` (form) e `create` (envio do form)
  before_action :require_login
  skip_before_action :require_login, only: [ :new, :create ]
  before_action :set_user, only: [ :edit, :update ]
  before_action :authorize_user_edit, only: [ :edit, :update ]

  def new
    @user = User.new
    @user.build_profile
  end

  # GET /users/me
  def me
    render json: current_user.as_json(include: { profile: { only: [ :bio ] } }, except: [ :password_digest ])
  end

  # DELETE /users/delete_me
  # Delete current user account
  def delete_me
    if current_user.destroy
      session[:user_id] = nil # Limpa a sessão
      render json: { message: "Conta excluída com sucesso." }, status: :ok
    else
      render json: { error: "Erro ao excluir conta." }, status: :unprocessable_entity
    end
  end

  # DELETE /users/:id
  def destroy
    user = User.find(params[:id])
    if user == current_user || current_user.admin?
      user.destroy
      render json: { message: "Usuário excluído com sucesso." }, status: :ok
    else
      render json: { error: "Acesso não autorizado." }, status: :forbidden
    end
  end


  # GET /users/adm-list
  # List all users if current user is admin excluding himself
  def adm_list
    if current_user.admin?
      @users = User.where.not(id: current_user.id).includes(:profile)
      render json: @users.as_json(include: { profile: { only: [ :bio ] } }, except: [ :password_digest ])
    else
      render json: { error: "Acesso não autorizado." }, status: :forbidden
    end
  end

  # GET /users/:id/edit
  # Edit user profile (only for the user itself or admin)

  def edit
    @user.build_profile if @user.profile.nil?
  end

  def update
    user = current_user

    # Valida senha atual se enviada
    if params[:user][:current_password].present? &&
       !user.authenticate(params[:user][:current_password])
      return render json: { error: "Senha atual incorreta" }, status: :unprocessable_entity
    end

    # Atualiza senha se enviada
    if params[:user][:password].present?
      user.password = params[:user][:password]
      user.password_confirmation = params[:user][:password_confirmation]
    end

    if user.update(user_params)
      render json: user, status: :ok
    else
      render json: user.errors, status: :unprocessable_entity
    end
  end


  def create
    @user = User.new(user_params)
    if @user.save
      session[:user_id] = @user.id # login automático após cadastro (opcional)
      redirect_to tasks_path, notice: "Usuário criado com sucesso!"
    else
      render :new
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def authorize_user_edit
    unless current_user == @user || current_user.admin?
      redirect_to root_path, alert: "Acesso não autorizado."
    end
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :city, :email, :password, :password_confirmation, :admin, profile_attributes: [ :id, :bio ])
  end
end
