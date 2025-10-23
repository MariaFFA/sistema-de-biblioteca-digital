require "test_helper"

class InstitutionTest < ActiveSupport::TestCase

  test "should save valid institution" do
    institution = Institution.new(nome: "Instituição Válida", cidade: "Recife")
    assert institution.save
  end

  test "should not save institution without nome" do
    institution = Institution.new(cidade: "Recife")
    assert_not institution.save, "Saved the institution without a nome"
  end

  test "should not save institution with short nome" do
    institution = Institution.new(nome: "In", cidade: "Recife")
    assert_not institution.save, "Saved the institution with a short nome"
  end

  test "should not save institution with long nome" do
    long_name = "a" * 121 
    institution = Institution.new(nome: long_name, cidade: "Recife")
    assert_not institution.save, "Saved the institution with a long nome"
  end

  test "should not save institution without cidade" do
    institution = Institution.new(nome: "Instituição Válida")
    assert_not institution.save, "Saved the institution without cidade"
  end

  test "should not save institution with short cidade" do
    institution = Institution.new(nome: "Instituição Válida", cidade: "R")
    assert_not institution.save, "Saved the institution with a short cidade"
  end

  test "should not save institution with long cidade" do
    long_city = "a" * 81 
    institution = Institution.new(nome: "Instituição Válida", cidade: long_city)
    assert_not institution.save, "Saved the institution with a long cidade"
  end

  test "should have many materials" do
    assoc = Institution.reflect_on_association(:materials)
    assert_equal :has_many, assoc.macro
    assert_equal :author, assoc.options[:as]
  end
end