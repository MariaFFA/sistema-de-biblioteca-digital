require "test_helper"

class VideoTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)
    @person = Person.create!(nome: "Diretor Video", data_nascimento: Date.today - 50.years)
    @valid_attributes = { 
      title: "Vídeo Educacional", 
      status: "publicado", 
      author: @person, 
      user: @user,
      duracao_minutos: 15
    }
  end

  test "should save valid video" do
    video = Video.new(@valid_attributes)
    assert video.save
  end

  test "should inherit from Material" do
    assert_equal Material, Video.superclass
  end

  test "should not save video without duracao_minutos" do
    video = Video.new(@valid_attributes.except(:duracao_minutos))
    assert_not video.save, "Saved video without duracao_minutos"
  end

  test "should not save video with zero duracao_minutos" do
    video = Video.new(@valid_attributes.merge(duracao_minutos: 0))
    assert_not video.save, "Saved video with zero duracao_minutos"
  end

  test "should not save video with non-integer duracao_minutos" do
    video = Video.new(@valid_attributes.merge(duracao_minutos: 10.5))
    assert_not video.save, "Saved video with non-integer duracao_minutos"
  end

  test "should validate absence of book/article fields" do
    video = Video.new(@valid_attributes)
    video.isbn = "1234567890123"
    assert_not video.valid?
    video.isbn = nil
    video.numero_de_paginas = 10
    assert_not video.valid?
    video.numero_de_paginas = nil
    video.doi = "10.1000/xyz"
    assert_not video.valid?
  end
end