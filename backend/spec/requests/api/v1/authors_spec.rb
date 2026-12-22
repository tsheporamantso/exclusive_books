require 'rails_helper'

RSpec.describe "Api::V1::Authors", type: :request do
  let(:user) { FactoryBot.create(:user, role: "admin") }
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

    it "return unauthorized response without token" do
      get "/api/v1/authors", headers: {
        "Accept" => "application/json",
        "Content-Type" => "application/json"
      }

      expect(response).to have_http_status(:unauthorized)
      expect(response.headers["Authorization"]).to be_nil
      expect(response.body).to include("You need to sign in or sign up before continuing.")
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
    let(:user) { FactoryBot.create(:user, role: "admin") }

    let(:valid_params) {
      {
        author: FactoryBot.attributes_for(:author)
      }
    }

     it "should create author with valid params and with admin role" do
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

  describe "cross-user authorization" do
    let(:admin_user) { FactoryBot.create(:user, role: 'admin') }
    let(:user) { FactoryBot.create(:user, role: "general_user") }
    let(:admin_headers) { auth_headers(admin_user) }
    let(:other_user) { FactoryBot.create(:user) }
    let!(:my_author) { FactoryBot.create(:author, user: user) }
    let!(:other_author) do
      FactoryBot.create(:author,
                        user: other_user,
                        first_name: "NotYours",
                        email: "other.author@example.com"
                       )
    end

    it "lists other users' authors" do
      get "/api/v1/authors", headers: headers

      expect(response).to have_http_status(:ok)

      ids = response.parsed_body.map { |author| author["id"] }

      expect(ids).to contain_exactly(
        my_author.id,
        other_author.id
      )
    end


    it "shows another user's author" do
      get "/api/v1/authors/#{other_author.id}", headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["id"]).to eq(other_author.id)
    end


    it "does not update another user's author" do
      patch "/api/v1/authors/#{other_author.id}",
        headers: headers,
        params: {
          author: { first_name: "Updated Name" }
        },
        as: :json

      expect(response).to have_http_status(:forbidden)
    end


    it "does not delete another user's author" do
      expect {
        delete "/api/v1/authors/#{other_author.id}",
          headers: headers
      }.not_to change(Author, :count)

      expect(response).to have_http_status(:forbidden)
    end

    it "allows an admin to update another user's author" do
      patch "/api/v1/authors/#{other_author.id}",
        headers: admin_headers,
        params: {
          author: { first_name: "Nelson Rholihlahla" }
        },
        as: :json

      expect(response).to have_http_status(:ok)
    end

      it "allows an admin to delete another user's author" do
      expect {
        delete "/api/v1/authors/#{other_author.id}",
          headers: admin_headers
      }.to change(Author, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
