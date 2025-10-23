require "test_helper"

class ArticleTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)
    @institution = Institution.create!(nome: "Inst Publicadora", cidade: "Recife")
    @valid_attributes = { 
      title: "Artigo Científico", 
      status: "publicado", 
      author: @institution, 
      user: @user,
      doi: "10.1234/exemplo.5678"
    }
  end

  test "should save valid article" do
    article = Article.new(@valid_attributes)
    assert article.save
  end

  test "should inherit from Material" do
    assert_equal Material, Article.superclass
  end

  test "should not save article without doi" do
    article = Article.new(@valid_attributes.except(:doi))
    assert_not article.save, "Saved article without doi"
  end

  test "should not save article with invalid doi format" do
    article = Article.new(@valid_attributes.merge(doi: "doi_invalido"))
    assert_not article.save, "Saved article with invalid doi format"
  end

  test "should validate absence of book/video fields" do
    article = Article.new(@valid_attributes)
    article.isbn = "1234567890123"
    assert_not article.valid?
    article.isbn = nil
    article.numero_de_paginas = 10
    assert_not article.valid?
    article.numero_de_paginas = nil
    article.duracao_minutos = 10
    assert_not article.valid?
  end
end