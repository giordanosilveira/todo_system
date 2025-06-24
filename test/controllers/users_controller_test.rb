require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @admin = users(:admin)
    @other_user = users(:two)
  end

  test "should get new" do
    get new_user_url
    assert_response :success
  end

  test "should create user" do
    assert_difference("User.count") do
      post users_url, params: { user: {
        first_name: "Novo", last_name: "Usuário", city: "Cidade",
        email: "novo@example.com", password: "password", password_confirmation: "password"
      } }
    end
    assert_redirected_to tasks_path
  end

  test "should show adm-list if admin" do
    sign_in_as(@admin)
    get adm_list_users_url
    assert_response :success
  end

  test "should not show adm-list if not admin" do
    sign_in_as(@user)
    get adm_list_users_url
    assert_response :forbidden
  end

  test "should get edit as self" do
    sign_in_as(@user)
    get edit_user_url(@user)
    assert_response :success
  end

  test "should not get edit as other user" do
    sign_in_as(@user)
    get edit_user_url(@other_user)
    assert_redirected_to root_path
  end

  test "should update user with correct password" do
    sign_in_as(@user)
    patch user_url(@user), params: { user: { first_name: "Atualizado", current_password: "password" } }
    assert_response :success
  end

  test "should not update user with wrong password" do
    sign_in_as(@user)
    patch user_url(@user), params: { user: { first_name: "Atualizado", current_password: "errada" } }
    assert_response :unprocessable_entity
  end

  test "should delete self (delete_me)" do
    sign_in_as(@user)
    assert_difference("User.count", -1) do
      delete users_delete_me_url
    end
    assert_response :success
  end

  test "admin should destroy other user" do
    sign_in_as(@admin)
    assert_difference("User.count", -1) do
      delete user_url(@user)
    end
    assert_response :success
  end

  test "user should not destroy other user" do
    sign_in_as(@user)
    delete user_url(@other_user)
    assert_response :forbidden
  end

  private

  def sign_in_as(user)
    post sessions_url, params: { email: user.email, password: "password" }
  end
end
