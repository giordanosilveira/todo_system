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

  def edit
    @user.build_profile if @user.profile.nil?
  end

  def update
    current_password = params.dig(:user, :current_password)

    if current_password.present? && !@user.authenticate(current_password)
      @user.errors.add(:current_password, "está incorreta")
      render :edit, status: :unprocessable_entity and return
    end

    if params[:user][:password].present?
      @user.password = params[:user][:password]
      @user.password_confirmation = params[:user][:password_confirmation]
    end

    if @user.update(user_params)
      redirect_to root_path, notice: "Perfil atualizado com sucesso!"
    else
      render :edit, status: :unprocessable_entity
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
