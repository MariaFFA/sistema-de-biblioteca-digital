require "test_helper"
require 'webmock/minitest' 

class BookTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)
    @person = Person.create!(nome: "Autor Livro", data_nascimento: Date.today - 40.years)
    @valid_attributes = { 
      title: "Livro Teste", 
      status: "publicado", 
      author: @person, 
      user: @user,
      isbn: "1234567890123",
      numero_de_paginas: 100 
    }
  end

  test "should save valid book" do
    book = Book.new(@valid_attributes)
    assert book.save
  end

  test "should inherit from Material" do
    assert_equal Material, Book.superclass
  end

  test "should not save book without isbn" do
    book = Book.new(@valid_attributes.except(:isbn))
    assert_not book.save, "Saved book without isbn"
  end

  test "should not save book with invalid isbn length" do
    book = Book.new(@valid_attributes.merge(isbn: "12345"))
    assert_not book.save, "Saved book with short isbn"
    book.isbn = "12345678901234" # 14 digits
    assert_not book.save, "Saved book with long isbn"
  end

  test "should not save book with non-numeric isbn" do
    book = Book.new(@valid_attributes.merge(isbn: "123456789012X"))
    assert_not book.save, "Saved book with non-numeric isbn"
  end

  test "should not save book without numero_de_paginas" do
    stub_request(:get, /openlibrary.org/).to_return(status: 200, body: {}.to_json)
    
    book = Book.new(@valid_attributes.except(:numero_de_paginas))
    assert_not book.save, "Saved book without numero_de_paginas"
  end

  test "should not save book with zero numero_de_paginas" do
    book = Book.new(@valid_attributes.merge(numero_de_paginas: 0))
    assert_not book.save, "Saved book with zero numero_de_paginas"
  end

  test "should not save book with non-integer numero_de_paginas" do
    book = Book.new(@valid_attributes.merge(numero_de_paginas: 10.5))
    assert_not book.save, "Saved book with non-integer numero_de_paginas"
  end

  test "should validate absence of doi and duracao_minutos" do
    book = Book.new(@valid_attributes)
    book.doi = "10.1000/xyz"
    assert_not book.valid?, "Book should not be valid with doi"
    book.doi = nil # Reset
    book.duracao_minutos = 60
    assert_not book.valid?, "Book should not be valid with duracao_minutos"
  end

  # Teste da API Externa

  test "should fetch data from OpenLibrary if title is blank" do
    stub_request(:get, /openlibrary.org/) 
      .to_return(status: 200, body: { 
        "ISBN:9876543210987": { 
          title: "Título da API", 
          number_of_pages: 250 
        } 
      }.to_json, headers: { 'Content-Type' => 'application/json' })

    book = Book.new(@valid_attributes.except(:title, :numero_de_paginas).merge(isbn: "9876543210987"))
    
    assert book.valid? 

    assert_equal "Título da API", book.title
    assert_equal 250, book.numero_de_paginas
  end

   test "should handle OpenLibrary API failure gracefully" do
     stub_request(:get, /openlibrary.org/)
       .to_return(status: 500, body: "Server Error")

     book = Book.new(@valid_attributes.except(:title).merge(isbn: "1112223334445"))

     assert_not book.save

     assert_includes book.errors[:title], "can't be blank"
     assert_nil book.title
   end
end