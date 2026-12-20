class Api::V1::AuthorsController < ApplicationController
  load_and_authorize_resource  

  def index
    render json: @authors
  end

  def show
    render json: @author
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
    author = Author.accessible_by(current_ability).find(params[:id])
    
    if @author.update(author_params)
      render json: @author, status: :ok
    else
      render json: { errors: @author.errors.full_messages },
        status: :unprocessable_content
    end
  end

  def destroy
    author = Author.accessible_by(current_ability).find(params[:id])

    if @author.destroy
      head :no_content
    else
      render json: { errors: @author.errors.full_messages },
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
      :date_of_birth
    )
  end
end
