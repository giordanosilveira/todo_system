require "test_helper"

class ProfileTest < ActiveSupport::TestCase
  test "válido com user associado" do
    user = User.create!(
      email: "profileuser@example.com",
      password: "123456",
      password_confirmation: "123456"
    )

    profile = Profile.new(bio: "Desenvolvedor", user: user)
    assert profile.valid?
  end

  test "inválido sem user" do
    profile = Profile.new(bio: "Sem user")
    assert_not profile.valid?
  end

  test "responde a user" do
    profile = Profile.new
    assert_respond_to profile, :user
  end
end