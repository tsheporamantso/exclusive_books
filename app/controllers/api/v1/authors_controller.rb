class Api::V1::AuthorsController < ApplicationController
  def index
    authors = current_user.authors
    render json: authors
  end

  def show
    author = current_user.authors.find(params[:id])
    render json: author
  end

  def create
    author = current_user.authors.new(author_params)

    if author.save
      render json: author, status: :created
    else
      render json: { errors: author.errors.full_messages },
        status: :unprocessable_content
    end
  end

  def update
    author = current_user.authors.find(params[:id])

    if author.update(author_params)
      render json: author, status: :ok
    else
      render json: { errors: author.errors.full_messages },
        status: :unprocessable_content
    end
  end

  def destroy
    author = current_user.authors.find(params[:id])

    if author.destroy
      head :no_content
    else
      render json: { errors: author.errors.full_messages },
        status: :unprocessable_content
    end
  end

  private

  def author_params
    params.require(:author).permit(
      :first_name,
      :last_name,
      :email,
      :contact_number,
      :date_of_birth,
      :user_id
    )
  end
end
