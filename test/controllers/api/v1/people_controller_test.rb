require "test_helper"

class Api::V1::PeopleControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  def setup
    @user = users(:one)
    @valid_person_params = { person: { nome: "Nova Pessoa", data_nascimento: "1995-03-15" } }
  end

  test "index should require authentication" do
    get api_v1_people_url
    assert_response :unauthorized
  end

  test "index should return list of people" do
    sign_in(@user)
    get api_v1_people_url
    assert_response :success
    assert_instance_of Array, JSON.parse(response.body)
  end

  test "create should require authentication" do
    post api_v1_people_url, params: @valid_person_params
    assert_response :unauthorized
  end

  test "create should create person with valid params" do
    sign_in(@user)

    assert_difference("Person.count", 1) do
      post api_v1_people_url, params: @valid_person_params, as: :json
    end
    assert_response :created

    json_response = JSON.parse(response.body)
    assert_equal @valid_person_params[:person][:nome], json_response["nome"]
  end

  test "create should return errors with invalid params" do
    sign_in(@user)
    invalid_params = { person: { nome: "", data_nascimento: "2100-01-01" } }

    assert_no_difference("Person.count") do
      post api_v1_people_url, params: invalid_params, as: :json
    end
    assert_response :unprocessable_entity

    json_response = JSON.parse(response.body)
    assert_not_nil json_response["errors"]
    assert_includes json_response["errors"].to_s, "Nome can't be blank"
    assert_includes json_response["errors"].to_s, "Data nascimento não pode ser uma data futura"
  end
end
