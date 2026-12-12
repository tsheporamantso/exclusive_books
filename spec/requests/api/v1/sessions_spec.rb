require 'rails_helper'

RSpec.describe "Api::V1::Sessions", type: :request do
  let(:login_url) { "/api/v1/login" }
  let(:logout_url) { "/api/v1/logout" }
  let!(:user) { FactoryBot.create(:user, email: 'test@example.com', password: "password123") }
  let(:protected_url) { "/api/v1/books" }

  describe "POST /api/v1/sessions" do
    context "with valid credentials" do
      it "authenticated the user and return a Bearer token" do
        post login_url, params: {
          user: { email: user.email, password: "password123" }
        }, as: :json

        expect(response).to have_http_status(:ok)
        expect(response.headers["Authorization"]).to start_with("Bearer ")
      end

      context "with invalid credentials" do
        it "returns unauthorize status without a token" do
          post login_url, params: {
            user: {
              email: user.email, password: "wrongpassword"
            }
          }, as: :json

          expect(response).to have_http_status(:unauthorized)
          expect(response.headers["Authorization"]).to be_nil
        end
      end
    end
  end

  describe "DELETE api/v1/logout" do
    it "revokes JWT token and logs the user out" do
      post login_url, params: {
        user: {
          email: user.email, password: "password123"
        }
      }, as: :json

      token = response.headers["Authorization"]

      delete logout_url, headers: { "Authorization" => token }, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.headers["Authorization"]).to be_nil

      get protected_url, headers: { "Authorization" => token }, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
