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

  describe "cross-user authorization" do
    let(:other_user) { FactoryBot.create(:user) }
    let!(:my_author) { FactoryBot.create(:author, user: user) }
    let!(:other_author) do
      FactoryBot.create(:author,
                        user: other_user,
                        first_name: "NotYours",
                        email: "other.author@example.com"
                       )
    end

    it "does not list other user's authors" do
      get "/api/v1/authors", headers: headers

      ids = response.parsed_body.map { |a| a["id"] }
      expect(response).to have_http_status(:ok)
      expect(ids).to contain_exactly(my_author.id)
      expect(ids).not_to include(other_author.id)
    end

    it "does not show another user's author" do
      get "/api/v1/authors/#{other_author.id}", headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to include("NotYours")
    end

    it "does not update another user's author" do
      patch "/api/v1/authors/#{other_author.id}",
        params: { author: { first_name: "Hacked" } }, headers: headers, as: :json

        expect(response).to have_http_status(:not_found)
        expect(other_author.reload.first_name).to eq("NotYours")
    end

    it "does not delete another user's author" do
      expect {
        delete "/api/v1/authors/#{other_author.id}", headers: headers, as: :json
      }.not_to change(Author, :count)

      expect(response).to have_http_status(:not_found)
      expect(Author.exists?(other_author.id)).to be(true)
    end
  end
end
