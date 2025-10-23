require "test_helper"
require "webmock/minitest"

class Api::V1::MaterialsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user_one = users(:one)
    @user_two = users(:two)

    @author = Person.create!(nome: "Autor de Teste", data_nascimento: "1980-01-01")

    @material_one = Book.create!(
      title: "Livro do User One",
      status: "publicado",
      user: @user_one,
      author: @author,
      isbn: "1111111111111",
      numero_de_paginas: 100
    )

    @material_two = Article.create!(
      title: "Artigo do User Two",
      description: "Pesquisa sobre Rails",
      status: "rascunho",
      user: @user_two,
      author: @author,
      doi: "10.9999/test.1"
    )

    @valid_book_params = {
      material: {
        type: "Book",
        title: "Novo Livro Teste",
        status: "rascunho",
        author_id: @author.id,
        author_type: "Person",
        isbn: "3333333333333",
        numero_de_paginas: 50
      }
    }
  end

  test "index should require authentication" do
    get api_v1_materials_url
    assert_response :unauthorized
  end

  test "index should return list of materials" do
    sign_in(@user_one)
    get api_v1_materials_url
    assert_response :success

    json_response = JSON.parse(response.body)
    assert_equal 2, json_response["materials"].count
    assert_not_nil json_response["meta"]
  end

  test "index should filter materials by query param 'q'" do
    sign_in(@user_one)
    get api_v1_materials_url, params: { q: "User One" }
    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal 1, json_response["materials"].count
    assert_equal "Livro do User One", json_response["materials"][0]["title"]
  end

  test "index should filter materials by author name via 'q'" do
    sign_in(@user_one)
    get api_v1_materials_url, params: { q: "Autor de Teste" }
    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal 2, json_response["materials"].count
  end

  test "index should return empty list if query matches nothing" do
    sign_in(@user_one)
    get api_v1_materials_url, params: { q: "NadaAVer" }
    assert_response :success
    json_response = JSON.parse(response.body)
    assert_equal 0, json_response["materials"].count
    assert_equal 0, json_response["meta"]["total_count"]
  end

  test "create should require authentication" do
    post api_v1_materials_url, params: @valid_book_params
    assert_response :unauthorized
  end

  test "create should create book successfully with valid params and token" do
    stub_request(:get, /openlibrary.org/).to_return(status: 200, body: {}.to_json)
    sign_in(@user_one)

    assert_difference("Material.count", 1) do
      post api_v1_materials_url, params: @valid_book_params, as: :json
    end
    assert_response :created

    json_response = JSON.parse(response.body)
    assert_equal "Book", json_response["type"]
    assert_equal @valid_book_params[:material][:title], json_response["title"]
    assert_equal @user_one.id, json_response["user_id"]
    assert_equal @author.id, json_response["author_id"]
  end

  test "create should return validation errors for invalid params" do
     stub_request(:get, /openlibrary.org/).to_return(status: 200, body: {}.to_json)
     sign_in(@user_one)

     invalid_params = @valid_book_params.deep_merge(material: { title: "" })

     assert_no_difference("Material.count") do
       post api_v1_materials_url, params: invalid_params, as: :json
     end
     assert_response :unprocessable_entity

     json_response = JSON.parse(response.body)
     assert_includes json_response["errors"], "Title can't be blank"
  end

  test "create should return error for invalid material type" do
    sign_in(@user_one)
    invalid_params = @valid_book_params.deep_merge(material: { type: "InvalidType" })

    assert_no_difference("Material.count") do
      post api_v1_materials_url, params: invalid_params, as: :json
    end
    assert_response :unprocessable_entity
    assert_includes JSON.parse(response.body)["errors"], "Tipo de material inválido."
  end

  test "update should require authentication" do
    patch api_v1_material_url(@material_one), params: { material: { title: "Update" } }
    assert_response :unauthorized
  end

  test "update should forbid update if user is not owner" do
    sign_in(@user_two)
    patch api_v1_material_url(@material_one),
          params: { material: { title: "Update Tentativa" } },
          as: :json
    assert_response :forbidden
  end

  test "update should update successfully if user is owner" do
    sign_in(@user_one)
    patch api_v1_material_url(@material_one),
          params: { material: { title: "Título Atualizado Pelo Dono", status: "arquivado" } },
          as: :json
    assert_response :ok

    @material_one.reload
    assert_equal "Título Atualizado Pelo Dono", @material_one.title
    assert_equal "arquivado", @material_one.status
  end

  test "update should return validation errors for invalid data" do
     sign_in(@user_one)
     patch api_v1_material_url(@material_one),
           params: { material: { title: "" } },
           as: :json
     assert_response :unprocessable_entity
     assert_includes JSON.parse(response.body)["errors"], "Title can't be blank"
  end

  test "destroy should require authentication" do
    delete api_v1_material_url(@material_one)
    assert_response :unauthorized
  end

  test "destroy should forbid deletion if user is not owner" do
     sign_in(@user_two)
     assert_no_difference("Material.count") do
       delete api_v1_material_url(@material_one)
     end
     assert_response :forbidden
  end

  test "destroy should delete successfully if user is owner" do
    sign_in(@user_one)
    assert_difference("Material.count", -1) do
      delete api_v1_material_url(@material_one)
    end
    assert_response :no_content
  end
end
