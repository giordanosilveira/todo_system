require "test_helper"

class TagsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @user = users(:one)
    @tag = tags(:one) # se tiver tags.yml
  end

  test "usuário autenticado deve acessar index" do
    login_as(@user)
    get tags_url
    assert_response :success
  end

  test "usuário comum NÃO pode criar tag" do
    login_as(@user)
    post tags_url, params: { tag: { name: "Nova" } }
    assert_response :forbidden
  end

  test "admin pode criar tag" do
    login_as(@admin)
    assert_difference("Tag.count") do
      post tags_url, params: { tag: { name: "Nova" } }, as: :json
    end
    assert_response :created
  end

  test "admin pode atualizar tag" do
    login_as(@admin)
    patch tag_url(@tag), params: { tag: { name: "Atualizada" } }
    assert_redirected_to tags_path
    @tag.reload
    assert_equal "Atualizada", @tag.name
  end

  test "admin pode deletar tag" do
    login_as(@admin)
    assert_difference("Tag.count", -1) do
      delete tag_url(@tag), as: :json
    end
    assert_response :no_content
  end

  private

  def login_as(user)
    post sessions_url, params: { email: user.email, password: "password" }
  end
end
