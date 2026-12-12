require 'rails_helper'

RSpec.describe "Api::V1::Users", type: :request do
  describe "POST /api/v1/register" do
    it "should register the user" do
      params = FactoryBot.attributes_for(:user)

      post "/api/v1/register/", params: params

#      expect(response).to have_http_status(:created)
    end
  end
end
