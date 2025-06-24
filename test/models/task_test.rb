require "test_helper"

class TaskTest < ActiveSupport::TestCase
  test "tarefa válida com user associado" do
    user = User.create!(
      email: "tarefauser@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    task = Task.new(title: "Fazer algo", user: user)
    assert task.valid?
  end

  test "inválida sem user" do
    task = Task.new(title: "Sem user")
    assert_not task.valid?
  end

  test "responde a tags" do
    task = Task.new
    assert_respond_to task, :tags
  end
end