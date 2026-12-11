
class Api::V1::RegistrationsController < Devise::RegistrationsController
  respond_to :json

  private

  def respond_with(resource, _opts = {})
    if resource.persisted?
      render json: {
        status: 200,
        message: "Signed up successfuly.",
        user: {
          id: resource.id,
          email: resource.email
        }
      }, status: :created
    else
      render json: {
        status: 422,
        message: "User couldn't be created successfully.",
        errors: resource.errors.full_messages
      }, status: :unprocessable_content
    end
  end
end
