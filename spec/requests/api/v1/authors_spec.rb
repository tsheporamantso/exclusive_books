require 'rails_helper'

RSpec.describe "Api::V1::Authors", type: :request do
  let(:user) { FactoryBot.create(:user) }
  let(:headers) { auth_headers(user) }

  describe "GET api/v1/authors" do
    it "return a success response" do
     author =  FactoryBot.create(:author, user: user)
      get "/api/v1/authors", headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(1)
      expect(response.parsed_body).to include(
        a_hash_including(
          "first_name" => "Tshepo",
          "last_name" => "Ramantso",
          "email" => author.email,
          "contact_number" => "0651443709",
          "date_of_birth" => "1983-12-19",
          "created_at" => author.created_at.as_json,
          "updated_at" => author.updated_at.as_json
        )
      )
    end
  end

  describe "GET api/v1/authors/:id" do
    it "should return single author" do
      author = FactoryBot.create(:author, user: user)

      get "/api/v1/authors/#{author.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("first_name" => "Tshepo")
    end
  end

  describe "POST api/v1/authors" do
    let(:author) { FactoryBot.create(:author, user: user) }

    let(:valid_params) {
      {
        author: FactoryBot.attributes_for(:author)
      }
    }

     it "should create author with valid params" do
       expect {
        post "/api/v1/authors", params: valid_params, headers: headers, as: :json
      }.to change(Author, :count).by(1)

       expect(response).to have_http_status(:created)
       expect(response.parsed_body).to include("first_name" => "Tshepo")
     end

     it "returns 422 with invalid params" do
      params = {
        author: {
          first_name: ""
        }
      }

      expect {
        post "/api/v1/authors", params: params, headers: headers, as: :json
      }.not_to change(Author, :count)
      expect(response).to have_http_status(:unprocessable_content)
     end
  end

  describe "PATCH api/v1/authors/:id" do
    it "should update author with valid params" do
      author = FactoryBot.create(:author, user: user, first_name: "Old Name")

      params = {
        author: {
          first_name: "New Name"
        }
      }

      patch "/api/v1/authors/#{author.id}", params: params, headers: headers, as: :json

       expect(response).to have_http_status(:ok)
       expect(author.reload.first_name).to eq("New Name")
    end

    it "should return 422 with invalid params" do
      author = FactoryBot.create(:author, user: user, last_name: "Ramantso")

      params = {
        author: {
          last_name: ""
        }
      }

      patch "/api/v1/authors/#{author.id}", params: params, headers: headers, as: :json

      expect(author.reload.last_name).to eq("Ramantso")
      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "DELETE api/v1/authors/:id" do
    it "should delete author" do
      author = FactoryBot.create(:author, user: user)

     expect {
       delete "/api/v1/authors/#{author.id}", headers: headers, as: :json
     }.to change(Author, :count).by (-1)
     expect(response).to have_http_status(:no_content)
    end

    it "should return 404 with invalid author id" do
      author = FactoryBot.create(:author, user: user)
      author.destroy!

      delete "/api/v1/authors/#{author.id}", headers: headers

      expect(response).to have_http_status(:not_found)
    end
  end
end
