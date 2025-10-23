require "test_helper"

class MaterialTest < ActiveSupport::TestCase
  def setup
    @user = users(:one) 
    @person = Person.create!(nome: "Autor Teste", data_nascimento: Date.today - 30.years)
  end

  test "should validate status inclusion" do
    material = Material.new(
      title: "Título Teste", 
      status: "status_invalido", 
      author: @person, 
      user: @user
    )
    assert_not material.valid?
    assert_includes material.errors[:status], "is not included in the list"
  end

  test "should save material with valid status" do
    material = Material.new(
      title: "Título Válido", 
      status: "rascunho", 
      author: @person, 
      user: @user
    )
    assert_nothing_raised do
       material.save! 
    end
  end

  test "should not save material without title" do
    material = Material.new(status: "rascunho", author: @person, user: @user)
    assert_not material.save, "Saved material without title"
  end

  test "should not save material with short title" do
    material = Material.new(title: "Ti", status: "rascunho", author: @person, user: @user)
    assert_not material.save, "Saved material with short title"
  end

  test "should not save material with long title" do
    material = Material.new(title: "a"*101, status: "rascunho", author: @person, user: @user)
    assert_not material.save, "Saved material with long title"
  end

  test "should not save material without author" do
     material = Material.new(title: "Título", status: "rascunho", user: @user)
     assert_not material.save, "Saved material without author"
  end

   test "should not save material without user" do
     material = Material.new(title: "Título", status: "rascunho", author: @person)
     assert_not material.save, "Saved material without user"
  end

  test "should belong to author (polymorphic)" do
    assoc = Material.reflect_on_association(:author)
    assert_equal :belongs_to, assoc.macro
    assert assoc.options[:polymorphic]
  end

  test "should belong to user" do
    assoc = Material.reflect_on_association(:user)
    assert_equal :belongs_to, assoc.macro
  end
end