require "test_helper"

class PersonTest < ActiveSupport::TestCase

  test "should save valid person" do
    person = Person.new(nome: "Nome Válido", data_nascimento: Date.today - 30.years)
    assert person.save 
  end

  test "should not save person without nome" do
    person = Person.new(data_nascimento: Date.today - 30.years)
    assert_not person.save, "Saved the person without a nome"
  end

  test "should not save person with short nome" do
    person = Person.new(nome: "Ab", data_nascimento: Date.today - 30.years)
    assert_not person.save, "Saved the person with a short nome"
  end

  test "should not save person with long nome" do
    long_name = "a" * 81
    person = Person.new(nome: long_name, data_nascimento: Date.today - 30.years)
    assert_not person.save, "Saved the person with a long nome"
  end

  test "should not save person without data_nascimento" do
    person = Person.new(nome: "Nome Válido")
    assert_not person.save, "Saved the person without data_nascimento"
  end

  test "should not save person with future data_nascimento" do
    person = Person.new(nome: "Nome Válido", data_nascimento: Date.today + 1.day)
    assert_not person.save, "Saved the person with future data_nascimento"
    assert_includes person.errors[:data_nascimento], "não pode ser uma data futura"
  end

  test "should have many materials" do
    assoc = Person.reflect_on_association(:materials)
    assert_equal :has_many, assoc.macro
    assert_equal :author, assoc.options[:as]
  end
end