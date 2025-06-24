require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "usuário válido com atributos obrigatórios" do
    user = User.new(
      first_name: "Giordano",
      last_name: "Silveira",
      city: "Pelotas",
      email: "giordano@example.com",
      password: "123456",
      password_confirmation: "123456"
    )
    assert user.valid?
  end

  test "inválido sem email" do
    user = User.new(password: "123456", password_confirmation: "123456")
    assert_not user.valid?
  end

  test "inválido com email duplicado" do
    User.create!(
      email: "teste@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    duplicate_user = User.new(
      email: "teste@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    assert_not duplicate_user.valid?
  end

  test "responde a associações" do
    user = User.new
    assert_respond_to user, :profile
    assert_respond_to user, :tasks
  end
end
