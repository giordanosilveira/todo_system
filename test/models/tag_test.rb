require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "cria tag com nome" do
    tag = Tag.new(name: "Urgente")
    assert tag.valid?
  end

  test "responde a tasks" do
    tag = Tag.new
    assert_respond_to tag, :tasks
  end
end