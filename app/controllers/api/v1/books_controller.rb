class Api::V1::BooksController < ApplicationController
  load_and_authorize_resource
  before_action :set_book, only: [ :show, :update, :destroy ]

  def index
    @books = current_user.books.includes(:author)
     .by_category(params[:category])
     .sort_by_category(params[:sort])

   render json: @books.as_json(methods: :book_image_url)
  end

  def show
    render json: @book.as_json(methods: :book_image_url)

  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def create
    author_id = book_params[:author_id]
    author = current_user.authors.find(author_id) if author_id.present?

    @book = current_user.books.new(book_params.except(:author_id))
    @book.author = author

    if @book.save
      render json: @book.as_json(methods: :book_image_url), status: :created
    else
      render json: { errors: @book.errors.full_messages }, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def update
    if book_params[:author_id].present?
      @book.author = current_user.authors.find(book_params[:author_id])
    end

    if @book.update(book_params.except(:author_id))
      render json: @book.as_json(methods: :book_image_url), status: :ok
    else
      render json: { errors: @book.errors.full_messages }, status: :unprocessable_content
    end

  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def destroy
    @book.destroy
    head :no_content

  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  private

  def set_book
    @book = current_user.books.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :author, :price, :ratings, :synopsis, :category, :author_id, :published_year, :book_image)
  end
end
