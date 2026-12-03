require 'rails_helper'

RSpec.describe "Api::V1::Books", type: :request do
  describe "GET api/v1/books" do
    it "returns a success response" do
      FactoryBot.create(:book)

      get "/api/v1/books", as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(1)
    end
  end

  describe "POST api/v1/books" do
    
    let(:author) { FactoryBot.create(:author) }
    
    let(:valid_params) {
      {
        book: FactoryBot.attributes_for(:book, author_id: author.id)
      }
    }
    
    it "should create book with valid params" do

      expect {
        post "/api/v1/books", params: valid_params, as: :json
      }.to change(Book, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("category" => "Biography")
    end

    it "returns 422 with invalid params" do
      params = { book: { title: "" } }

      expect {
        post "/api/v1/books", params: params, as: :json
      }.not_to change(Book, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH api/v1/books/:id" do
    it "updates the book" do
      book = FactoryBot.create(:book, title: "Old title")

      params = { book: { title: "New Title" } }

      patch "/api/v1/books/#{book.id}", params: params, as: :json

      expect(response).to have_http_status(:ok)
      expect(book.reload.title).to eq("New Title")
    end
  end

  describe "DELETE api/v1/books/:id" do
    it "should delete book" do
      book = FactoryBot.create(:book)

      expect {
        delete "/api/v1/books/#{book.id}", as: :json
      }.to change(Book, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
