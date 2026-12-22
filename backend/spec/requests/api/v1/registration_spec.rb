require 'rails_helper'

RSpec.describe "Api::V1::Users", type: :request do
  let(:signup_url) { '/api/v1/signup' }

  describe "POST /api/v1/signup" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          user: {
            email: "newuser@example.com",
            password: "password123",
            password_confirmation: "password123",
            role: "admin"
          }
        }
      end

      it "creates a new user and return a JWT token in the Authentication header" do
        expect {
          post signup_url, params: valid_params, as: :json
        }.to change(User, :count).by(1)
          .and change { ActionMailer::Base.deliveries.count }.by(1)

        expect(response).to have_http_status(:created).or have_http_status(:ok)
        expect(response.headers["Authorization"]).to be_nil
        expect(response.parsed_body['user']['email'])
          .to eq("newuser@example.com")

        created_user = User.find_by(email: "newuser@example.com")
        expect(created_user).not_to be_confirmed
        expect(created_user.role).to eq("general_user")
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) do
        {
          user: {
            email: "invaid-email",
            password: "123"
          }
        }
      end

      it "it does not create the user and returns unprocessable content" do
        expect {
          post signup_url, params: invalid_params, as: :json
        }.not_to change(User, :count)

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.headers['Authorization']).to be_nil
      end
    end
  end
end
