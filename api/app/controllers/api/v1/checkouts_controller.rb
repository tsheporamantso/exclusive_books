class Api::V1::CheckoutsController < ApplicationController
  before_action :authenticate_user!

  def create
    result = Checkout.new(
      user: current_user,
      items: checkout_params
    ).call

    render json: {
      order: result[:order],
      client_secret: result[:client_secret]
    }, status: :created
  rescue Checkout::Error => e
    render json: { error: e.message }, status: :unprocessable_content
  end


  private

  def checkout_params
    return [] if params[:items] == []

    params.require(:items).map do |item|
      item.permit(:book_id, :quantity).to_h
    end
  end
end
