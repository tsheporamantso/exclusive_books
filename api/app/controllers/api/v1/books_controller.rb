class Api::V1::BooksController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[index show]
  load_and_authorize_resource

  def index
    @books = Book.accessible_by(current_ability).includes(:author)
     .by_category(params[:category])
     .sort_by_category(params[:sort])

   render json: @books.as_json(
     methods: :book_image_url,
     include: {
       author: {
         only: [:id, :first_name, :last_name]
       }
     }
   )
  end

  def show
    render json: @book.as_json(methods: :book_image_url)

  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def create
    author_id = book_params[:author_id]
    author = find_author(author_id) if author_id.present?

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
      @book.author = find_author(book_params[:author_id])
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

  def book_params
    params.require(:book).permit(:title, :author, :price, :ratings, :synopsis, :category, :author_id, :published_year, :book_image)
  end

  def find_author(author_id)
    if current_user.admin?
      Author.find(author_id)
    else
      current_user.authors.find(author_id)
    end
  end
end
