class SessionsController < Devise::SessionsController
  respond_to :json
  private

  def respond_with(resource, _opts = {})
    render json: {
      status: { code: 200, message: 'Login com sucesso.' },
      data: { user: UserSerializer.new(resource).serializable_hash[:data][:attributes] }
    }, status: :ok
  end

  def respond_to_on_destroy
    jwt_payload = JWT.decode(request.headers['Authorization'].split(' ')[1], 
                             Rails.application.credentials.devise_jwt_secret_key)
                             .first
                             
    current_user = User.find(jwt_payload['sub'])
    
    if current_user
      render json: {
        status: 200,
        message: "Logout com sucesso."
      }, status: :ok
    else
      render json: {
        status: 401,
        message: "Não foi possível encontrar uma sessão ativa."
      }, status: :unauthorized
    end
  end
end