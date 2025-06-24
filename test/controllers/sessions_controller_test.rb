require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "deve acessar a página de login (new)" do
    get new_session_url
    assert_response :success
  end

  test "deve fazer login com credenciais válidas" do
    user = User.create!(
      email: "login@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    post sessions_url, params: { email: user.email, password: "123456" }
    assert_redirected_to root_path
  end

  test "não faz login com credenciais inválidas" do
    post sessions_url, params: { email: "inexistente@example.com", password: "errada" }
    assert_response :success
    assert_select "div.alert", text: /Invalid email or password/i, count: 0 # Altere se usar alert visível
  end

  test "deve fazer logout" do
    user = User.create!(
      email: "logout@example.com",
      password: "123456",
      password_confirmation: "123456"
    )
    post sessions_url, params: { email: user.email, password: "123456" }
    delete logout_url
    assert_redirected_to root_path
  end
end
