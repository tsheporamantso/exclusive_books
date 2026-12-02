require 'rails_helper'

RSpec.describe "Api::V1::Books", type: :request do
  
  describe "GET api/v1/books" do
    it "returns a success response" do
      
      FactoryBot.create(:book)
      
      get "/api/v1/books", headers: headers, as: :json 

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(1)
    end
  end

  describe "POST api/v1/books" do
    it "should create book with valid params" do
    
      FactoryBot.create(:book)
      
      params = {
        book: {
          title: "Memor of D.Ramantso",
          author: "D Ramantso",
          price: 668,
          ratings: 5,
          synopsis: "The days and times of Dumisani Ramantso",
          category: "Biography"
        }
      }
      
      expect {
        post "/api/v1/books", params: params, headers: headers, as: :json
      }.to change(Book, :count).by(1)
      
      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("author" => "D Ramantso")
    end

    it "returns 422 with invalid params" do
      params = { book: { title: "" } }

      post "/api/v1/books", params: params, headers: headers, as: :json

      expect {
        post "/api/v1/books", params: params, headers: headers, as: :json
      }.not_to change(Book, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "PATCH api/v1/books/:id" do 
    it "updates the book" do
      
      book = FactoryBot.create(:book, title: "Old title")
      
      params = { book: { title: "New Title" } }

      patch "/api/v1/books/#{book.id}", params: params, headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      expect(book.reload.title).to eq("New Title")
    end
  end

  describe "DELETE api/v1/books/:id" do
    it "should delete book" do
      book = FactoryBot.create(:book)
    
      expect{
        delete "/api/v1/books/#{book.id}", headers: headers, as: :json
      }.to change(Book, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
