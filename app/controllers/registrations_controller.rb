class RegistrationsController < Devise::RegistrationsController
  respond_to :json

  def create
    build_resource(sign_up_params)

    resource.save
    if resource.persisted?
      render json: {
        status: { code: 200, message: 'Cadastro com sucesso.' },
        data: { user: UserSerializer.new(resource).serializable_hash[:data][:attributes] }
      }, status: :ok
    else 
      render json: {
        status: { message: "Não foi possível criar o usuário.",
                  errors: resource.errors.full_messages },
        status: :unprocessable_entity
      }, status: :unprocessable_entity
    end
  end

  private

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end
end