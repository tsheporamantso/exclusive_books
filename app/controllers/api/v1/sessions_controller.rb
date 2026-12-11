class Api::V1::SessionsController < Devise::SessionsController
  respond_to :json

  private

  def respond_with(resource, _opts = {})
    render json: {
      status: 200,
      message: "Logged in successfully",
      user: {
        id: resource.id,
        email: resource.email
      }
    }, status: :ok
  end
  def respond_to_on_destroy(*)
    token = request.headers["Authorization"]&.split(" ")&.last
    payload = token && JWT.decode(token, ENV.fetch("DEVISE_JWT_SECRET_KEY")).first
    user = payload && User.find_by(id: payload["sub"])

    if user
      render json: { status: 200, message: "Logged out successfully." }, status: :ok
    else
      render json: { status: 401, message: "Couldn't find an active session." }, status: :unauthorized
    end
  
  rescue JWT::DecodeError
    render json: { status: 401, message: "Couldn't find an active session." }, status: :unauthorized
  end
end
