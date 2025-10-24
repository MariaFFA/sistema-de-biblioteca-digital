require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should save valid user" do
    user = User.new(email: "valid@example.com", password: "password123")
    assert user.save
  end

  test "should not save user without email" do
    user = User.new(password: "password123")
    assert_not user.save, "Saved user without email"
  end

  test "should not save user with invalid email format" do
    user = User.new(email: "invalid-email", password: "password123")
    assert_not user.save, "Saved user with invalid email format"
  end

  test "should not save user with duplicate email" do
    existing_user = users(:one)
    user = User.new(email: existing_user.email, password: "password123")
    assert_not user.save, "Saved user with duplicate email"
  end

  test "should not save user without password" do
    user = User.new(email: "valid@example.com")
    assert_not user.save, "Saved user without password"
  end

  test "should not save user with short password" do
    user = User.new(email: "valid@example.com", password: "123")
    assert_not user.save, "Saved user with short password"
  end

  test "should have many materials" do
    assoc = User.reflect_on_association(:materials)
    assert_equal :has_many, assoc.macro
    assert_equal :restrict_with_error, assoc.options[:dependent]
  end
end
