require 'rails_helper'

RSpec.describe "Api::V1::Checkouts", type: :request do
  let(:user) { FactoryBot.create(:user) }
  let(:headers) { auth_headers(user) }
  let(:book) { FactoryBot.create(:book) }

  let(:payment_intent) do
    instance_double(
      Stripe::PaymentIntent,
      id: "pi_test_123",
      client_secret: "pi_test_123_secret"
    )
  end

  describe "POST /api/v1/checkouts" do
    before do
      allow(StripePaymentIntent)
        .to receive(:create)
        .and_return(payment_intent)
    end

    context "when the user is authenticated" do
      it "creates an order and returns the payment client secret" do
        expect {
          post "/api/v1/checkouts",
               params: {
                 items: [ { book_id: book.id, quantity: 2 } ]
               },
               headers: headers,
               as: :json
        }.to change(Order, :count).by(1)

        expect(response).to have_http_status(:created)

        json = response.parsed_body

        expect(json["order"]["user_id"]).to eq(user.id)
        expect(json["order"]["status"]).to eq("pending")
        expect(json["client_secret"]).to eq("pi_test_123_secret")
      end
    end

    context "when the user is not authenticated" do
      it "returns unauthorized" do
        post "/api/v1/checkouts",
             params: {
               items: [ { book_id: book.id, quantity: 1 } ]
             },
             as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end

    context "when the cart is empty" do
      it "returns an unprocessable content response" do
        post "/api/v1/checkouts",
             params: { items: [] },
             headers: headers,
             as: :json
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["error"]).to eq("Cart cannot be empty")
      end
    end

    context "when a book cannot be found" do
      it "returns an unprocessable content response" do
        post "/api/v1/checkouts",
             params: {
               items: [ { book_id: -1, quantity: 1 } ]
             },
             headers: headers,
             as: :json

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body["error"])
          .to eq("One or more books could not be found")
      end
    end
  end
end
