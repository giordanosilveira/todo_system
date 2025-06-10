class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  helper_method :current_user, :logged_in?, :admin?

  # ✅ Torna o login obrigatório por padrão
  before_action :require_login

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def admin?
    logged_in? && current_user.admin?
  end

  def require_login
    unless logged_in?
      redirect_to new_session_path, alert: "Você precisa estar logado para acessar essa página."
    end
  end

  def require_admin
    redirect_to root_path, alert: "Not authorized" unless admin?
  end
end
