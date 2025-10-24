require "test_helper"

class Api::V1::InstitutionsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user = users(:one)
    @valid_institution_params = { institution: { nome: "Nova Instituição", cidade: "São Paulo" } }
  end

  test "index should require authentication" do
    get api_v1_institutions_url
    assert_response :unauthorized
  end

  test "index should return list of institutions" do
    sign_in(@user)
    get api_v1_institutions_url
    assert_response :success
    assert_instance_of Array, JSON.parse(response.body)
  end

  test "create should require authentication" do
    post api_v1_institutions_url, params: @valid_institution_params
    assert_response :unauthorized
  end

  test "create should create institution with valid params" do
    sign_in(@user)

    assert_difference("Institution.count", 1) do
      post api_v1_institutions_url, params: @valid_institution_params, as: :json
    end
    assert_response :created

    json_response = JSON.parse(response.body)
    assert_equal @valid_institution_params[:institution][:nome], json_response["nome"]
  end

  test "create should return errors with invalid params" do
    sign_in(@user)
    invalid_params = { institution: { nome: "", cidade: "" } }

    assert_no_difference("Institution.count") do
      post api_v1_institutions_url, params: invalid_params, as: :json
    end
    assert_response :unprocessable_entity

    json_response = JSON.parse(response.body)
    assert_not_nil json_response["errors"]
    assert_includes json_response["errors"].to_s, "Nome can't be blank"
    assert_includes json_response["errors"].to_s, "Cidade can't be blank"
  end
end
