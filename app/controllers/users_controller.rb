class UsersController < ApplicationController
  # ✅ Torna públicas as actions `new` (form) e `create` (envio do form)
  skip_before_action :require_login, only: [ :new, :create ]

  def new
    @user = User.new
    @user.build_profile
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

  def user_params
    params.require(:user).permit(:first_name, :last_name, :city, :email, :password, :password_confirmation, :admin, profile_attributes: [ :bio ])
  end
end
