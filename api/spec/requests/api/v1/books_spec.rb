require 'rails_helper'

RSpec.describe "Api::V1::Books", type: :request do
  let(:user) { FactoryBot.create(:user) }
  let(:headers) { auth_headers(user) }

  describe "GET api/v1/books" do
    it "returns a success response" do
      book = FactoryBot.create(:book, user: user)

      get "/api/v1/books", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(1)
      expect(response.parsed_body).to include(
        a_hash_including(
          "title" => "Dumisani Ramantso",
          "price" => "668.0",
          "synopsis" => "The love I have for my son could not keep me away from him for long. Autobiography of a grieving mother",
          "ratings" => "5.0",
          "category" => "Biography",
          "published_year" => "2026-01-01",
          "created_at" => book.created_at.as_json,
          "updated_at" => book.updated_at.as_json,
          "book_image_url" => nil
        )
      )
    end

    it "return unauthorized response without token" do
      get "/api/v1/books", headers: {
        "Accept" => "application/json",
        "Content-Type" => "application/json"
      }

      expect(response).to have_http_status(:unauthorized)
      expect(response.headers["Authorization"]).to be_nil
      expect(response.body).to include("You need to sign in or sign up before continuing.")
    end


    it "should return books when filtered" do
      book = FactoryBot.create(:book, user: user, category: "Biography")
      other = FactoryBot.create(:book, user: user, category: "Fantasy")

      get "/api/v1/books/?category=#{book.category}", headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.size).to eq(1)
      expect(response.parsed_body.map { |b| b["category"] })
        .not_to include(other.category)
      expect(response.parsed_body.first).to include(
        "title" => book.title,
        "category" => "Biography"
      )
    end

    it "returns books sorted by category ascending" do
      FactoryBot.create(:book, user: user, category: "Science Fiction")
      FactoryBot.create(:book, user: user, category: "Biography")
      FactoryBot.create(:book, user: user, category: "Fantasy")

      get "/api/v1/books", params: { sort: "asc" }, headers: headers

      expect(response).to have_http_status(:ok)
      categories = response.parsed_body.map { |b| b["category"] }
      expect(categories).to eq([ "Biography", "Fantasy", "Science Fiction" ])
    end

    it "returns books sorted by category descending" do
      FactoryBot.create(:book, user: user, category: "Biography")
      FactoryBot.create(:book, user: user, category: "Science Fiction")
      FactoryBot.create(:book, user: user, category: "Fantasy")

      get "/api/v1/books", params: { sort:  "desc" }, headers: headers

      expect(response).to have_http_status(:ok)
      categories = response.parsed_body.map { |b| b["category"] }
      expect(categories).to eq([ "Science Fiction", "Fantasy", "Biography" ])
    end
  end

  describe "POST api/v1/books" do
    let(:user) { FactoryBot.create(:user, :admin) }
    context "when an admin creates a book using another user's author" do
      let(:user) { FactoryBot.create(:user, role: "general_user") }
      let(:admin_user) { FactoryBot.create(:user, role: "admin") }
      let(:admin_headers) { auth_headers(admin_user) }
      let(:another_user) { FactoryBot.create(:user) }
      let(:author) { FactoryBot.create(:author, user: another_user) }

    it "creates a book successfully" do
      expect {
        post "/api/v1/books",
          params: valid_params,
          headers: admin_headers
      }.to change(Book, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(Book.last.author_id).to eq(author.id)
    end
end
    let(:image_file) { fixture_file_upload("test_cover.jpg", "image/jpeg") }

    let(:author) { FactoryBot.create(:author, user: user) }

    let(:valid_params) {
      {
        book: FactoryBot.attributes_for(
          :book,
          title: "Long Walk to Freedom",
          author_id: author.id,
          price: 350,
          synopsis: "Autobiography of Nelson Mandela chronicling his early life and years in prison.",
          ratings: 5.0,
          category: "Biography",
          published_year: "1994-01-01",
          book_image: image_file
        )
      }
    }

    it "creates a book with an attached image and returns book_image_url" do
      expect {
        post "/api/v1/books", params: valid_params, headers: headers
      }.to change(Book, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(Book.last.book_image).to be_attached
      expect(response.parsed_body["book_image_url"]).to be_present
      expect(response.parsed_body["book_image_url"]).to include("rails/active_storage/blobs/redirect")
      expect(response.parsed_body["book_image_url"]).to end_with("test_cover.jpg")
    end

    it "returns 422 unprocessable content when updating with invalid params" do
      params = { book: { title: "" } }

      expect {
        post "/api/v1/books", params: params, headers: headers, as: :json
      }.not_to change(Book, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end

    context "when the author belongs to another user" do
      let(:user) { FactoryBot.create(:user, role: "general_user") }
      let(:another_user) { FactoryBot.create(:user) }
      let(:author) { FactoryBot.create(:author, user: another_user) }

      it "does not create a book" do
        expect {
          post api_v1_books_path,
            params: valid_params.deep_merge(book: { author_id: author.id }),
            headers: headers
        }.not_to change(Book, :count)

        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe "PATCH api/v1/books/:id" do
    let(:user) { FactoryBot.create(:user, :admin) }
    let(:book) { FactoryBot. create(:book, user: user) }
    let(:new_image) { fixture_file_upload("test_cover.jpg", "image/jpeg") }

    it "updates the book image and returns the new book_image_url" do
      patch "/api/v1/books/#{book.id}", params: { book: { book_image: new_image } },
        headers: headers

      expect(response).to have_http_status(:ok)
      expect(book.reload.book_image).to be_attached
      expect(response.parsed_body["book_image_url"]).to end_with("test_cover.jpg")
    end

    it "should update book when correct params are passed" do
      params = { book: { title: "Long Walk to Freedom" } }

      patch "/api/v1/books/#{book.id}", params: params, headers: headers,
        as: :json

      expect(response).to have_http_status(:ok)
      expect(book.reload.title).to eq("Long Walk to Freedom")
    end

    it "return 422 unprocessable content when uploading an invalid file type" do
      invalid_file = fixture_file_upload(Rails.root.join("Gemfile"), "text/plain")

      patch "/api/v1/books/#{book.id}", headers: headers, params: {
        book: {
          book_image: invalid_file
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include(
        "Book image must be a JPEG, PNG, or WebP image"
      )
    end
  end

  describe "DELETE api/v1/books/:id" do
    let(:user) { FactoryBot.create(:user, :admin) }
    it "should delete book" do
      book = FactoryBot.create(:book, user: user)

      expect {
        delete "/api/v1/books/#{book.id}", headers: headers, as: :json
      }.to change(Book, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end

  describe "cross-user authorization" do
    let(:other_user) { FactoryBot.create(:user) }
    let!(:my_book) { FactoryBot.create(:book, user: user) }
    let!(:other_book) { FactoryBot.create(:book, user: other_user, title: "Not Yours") }

    it "does list other user's book" do
      get "/api/v1/books", headers: headers

      ids = response.parsed_body.map { |b| b["id"] }
      expect(response).to have_http_status(:ok)
      expect(ids).to include(other_book.id)
    end

    it "does not allow a general user to update their own book" do
      patch "/api/v1/books/#{my_book.id}",
        params: { book: { title: "Updated title" } },
        headers: headers,
        as: :json

      expect(response).to have_http_status(:forbidden)
      expect(my_book.reload.title).not_to eq("Updated title")
    end

    it "does show other user's book" do
      get "/api/v1/books/#{other_book.id}", headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Not Yours")
    end

    it "does not update another users's book" do
      patch "/api/v1/books/#{other_book.id}",
        params: {
          book: {
            title: "Hacked"
          }
        }, headers: headers, as: :json

        expect(response).to have_http_status(:forbidden)
        expect(other_book.reload.title).to eq("Not Yours")
    end

    it "does not let me reassign my book to another user's author" do
      other_author = FactoryBot.create(:author, user: other_user)

      patch "/api/v1/books/#{my_book.id}",
        params: {
          book: {
            author_id: other_author.id
          }
        }, headers: headers, as: :json

        expect(response).to have_http_status(:forbidden)
        expect(my_book.reload.author_id).not_to eq(other_author.id)
    end

    it "does not delete other user's book" do
      expect {
        delete "/api/v1/books/#{other_book.id}",
        headers: headers, as: :json
      }.not_to change(Book, :count)

      expect(response).to have_http_status(:forbidden)
      expect(Book.exists?(other_book.id)).to be(true)
    end
  end
end
