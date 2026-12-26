require "rails_helper"

RSpec.describe StripePaymentIntent do
  describe ".create" do
    let(:payment_intent) { instance_double(Stripe::PaymentIntent) }

    it "creates a PaymentIntent successfully" do
      allow(Stripe::PaymentIntent).to receive(:create)
        .with(amount: 1000, currency: "usd")
        .and_return(payment_intent)

      result = described_class.create(amount: 1000, currency: "usd")

      expect(result).to eq(payment_intent)
    end

    it "handles Stripe API errors" do
      allow(Stripe::PaymentIntent).to receive(:create)
        .and_raise(Stripe::APIError.new("Stripe unavailable"))

      expect {
        described_class.create(amount: 1000, currency: "usd")
      }.to raise_error(
        StripePaymentIntent::Error,
        "Payment could not be initiated"
      )
    end
  end
end
