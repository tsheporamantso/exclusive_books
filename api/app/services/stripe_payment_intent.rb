class StripePaymentIntent
  class Error < StandardError; end

  def self.create(amount:, currency:)
    Stripe::PaymentIntent.create(
      amount: amount,
      currency: currency
    )
  rescue Stripe::StripeError => e
    Rails.logger.error("Stripe PaymentIntent creation failed: #{e.class}")
    raise Error, "Payment could not be initiated"
  end
end
