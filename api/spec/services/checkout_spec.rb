require "rails_helper"

RSpec.describe Checkout do
  subject(:checkout) { described_class.new(user: user, items: items) }

  let(:user) { FactoryBot.create(:user) }
  let(:items) { [] }

  describe "#normalize_items" do
    context "when the cart is empty" do
      it "raises an error" do
        expect { checkout.send(:normalize_items) }
          .to raise_error(Checkout::Error, "Cart cannot be empty")
      end
    end

    context "when cart items are valid" do
      let(:items) do
        [
          { book_id: 1, quantity: 2 },
          { book_id: 2, quantity: 1 }
        ]
      end
      it "returns normalized items" do
        expect(checkout.send(:normalize_items)).to eq(
          { 1 => 2, 2 => 1 }
        )
      end
    end

    context "when quantity is fractional" do
      let(:items) do
        [
          { book_id: 1, quantity: 1.5 }
        ]
      end

      it "raises an error" do
        expect { checkout.send(:normalize_items) }
          .to raise_error(Checkout::Error, "Invalid cart item")
      end
    end

    context "when book ID is fractional" do
      let(:items) do
        [
          { book_id: 1.5, quantity: 1 }
        ]
      end

      it "raises an error" do
        expect { checkout.send(:normalize_items) }
          .to raise_error(Checkout::Error, "Invalid cart item")
      end
    end

    context "when a book appears more than once" do
      let(:items) do
        [
          { book_id: 1, quantity: 2 },
          { book_id: 1, quantity: 3 }
        ]
      end

      it "consolidates quantities" do
        expect(checkout.send(:normalize_items)).to eq({ 1 => 5 })
      end
    end
  end

  describe "#fetch_books" do
    let!(:book_one) { FactoryBot.create(:book, price: 100.00) }
    let!(:book_two) { FactoryBot.create(:book, price: 150.00) }

    it "retrieves books using their IDs" do
      result = checkout.send(
        :fetch_books,
        { book_one.id => 2, book_two.id => 1 }
      )

      expect(result).to eq(
        book_one.id => book_one,
        book_two.id => book_two
      )
    end

    it "raises an error when a book cannot be found" do
      expect do
        checkout.send(:fetch_books, { 999_999 => 1 })
      end.to raise_error(
        Checkout::Error,
        "One or more books could not be found"
      )
    end
  end

  describe "#calculate_subtotal" do
    let!(:book_one) { FactoryBot.create(:book, price: 100.00) }
    let!(:book_two) { FactoryBot.create(:book, price: 150.00) }

    it "calculates the subtotal using database prices" do
      normalized_items = {
        book_one.id => 2,
        book_two.id => 1
      }

      books = {
        book_one.id => book_one,
        book_two.id => book_two
      }

      result = checkout.send(
        :calculate_subtotal,
        normalized_items,
        books
      )

      expect(result).to eq(BigDecimal("350.00"))
    end
  end

  describe "#create_order" do
    let(:book_one) { FactoryBot.create(:book, title: "Ruby on Rails", price: 100.00) }
    let(:book_two) { FactoryBot.create(:book, title: "Learning React", price: 150.00) }

    let(:normalized_items) do
      {
        book_one.id => 2,
        book_two.id => 1
      }
    end

    let(:books) do
      {
        book_one.id => book_one,
        book_two.id => book_two
      }
    end

    let(:subtotal) { BigDecimal("350.00") }

    it "creates an order for the user" do
      expect {
        checkout.send(:create_order, normalized_items, books, subtotal)
      }.to change(user.orders, :count).by(1)
    end

    it "creates order items with the correct snapshots" do
      order = checkout.send(:create_order, normalized_items, books, subtotal)

      expect(order.order_items.count).to eq(2)

      first_item = order.order_items.find_by(book: book_one)

      expect(first_item.book_title).to eq("Ruby on Rails")
      expect(first_item.quantity).to eq(2)
      expect(first_item.unit_price).to eq(BigDecimal("100.00"))
    end

    it "calculates the order totals correctly" do
      order = checkout.send(:create_order, normalized_items, books, subtotal)

      expect(order.subtotal).to eq(BigDecimal("350.00"))
      expect(order.delivery_fee).to eq(BigDecimal("60.00"))
      expect(order.total).to eq(BigDecimal("410.00"))
      expect(order.currency).to eq("ZAR")
    end

    it "creates the order with pending status" do
      order = checkout.send(:create_order, normalized_items, books, subtotal)

      expect(order.status).to eq("pending")
    end

    context "when an order item fails validation" do
      before do
        allow_any_instance_of(OrderItem)
          .to receive(:save!)
          .and_raise(
            ActiveRecord::RecordInvalid.new(OrderItem.new)
          )
      end

      it "rolls back the order and raises a checkout error" do
        expect {
          checkout.send(:create_order, normalized_items, books, subtotal)
        }.to raise_error(Checkout::Error)

        expect(user.orders.count).to eq(0)
      end
    end
  end

  describe "#call" do
    let!(:book) { FactoryBot.create(:book, price: 100.00) }

    let(:items) do
      [
        { book_id: book.id, quantity: 2 }
      ]
    end

    it "creates a pending order with the correct totals" do
      result = checkout.call
      order = result[:order]

      expect(order).to be_persisted
      expect(order.status).to eq("pending")
      expect(order.subtotal).to eq(200)
      expect(order.delivery_fee).to eq(60)
      expect(order.total).to eq(260)
    end

    it "creates the associated order items" do
      result = checkout.call
      order = result[:order]

      expect(order.order_items.count).to eq(1)
      expect(order.order_items.first.book_title).to eq(book.title)
      expect(order.order_items.first.quantity).to eq(2)
    end

    it "creates a Stripe PaymentIntent using the order total" do
      payment_intent = instance_double(
        Stripe::PaymentIntent,
        id: "pi_test_123",
        client_secret: "pi_test_123_secret"
      )

      allow(StripePaymentIntent).to receive(:create).and_return(payment_intent)

      checkout.call

      expect(StripePaymentIntent).to have_received(:create).with(
        amount: 26000,
        currency: "zar"
      )
    end

    it "persists the Stripe PaymentIntent ID on the order" do
      payment_intent = instance_double(
        Stripe::PaymentIntent,
        id: "pi_test_123",
        client_secret: "pi_test_123_secret"
      )

      allow(StripePaymentIntent).to receive(:create).and_return(payment_intent)

      result = checkout.call

      expect(result[:order].stripe_payment_intent_id).to eq("pi_test_123")
    end

    it "returns the order and PaymentIntent client secret" do
      payment_intent = instance_double(
        Stripe::PaymentIntent,
        id: "pi_test_123",
        client_secret: "pi_test_123_secret"
      )

      allow(StripePaymentIntent).to receive(:create).and_return(payment_intent)

      result = checkout.call

      expect(result[:order]).to be_a(Order)
      expect(result[:client_secret]).to eq("pi_test_123_secret")
    end

    it "cancels the order when Stripe PaymentIntent creation fails" do
      allow(StripePaymentIntent)
        .to receive(:create)
        .and_raise(StripePaymentIntent::Error, "Payment could not be initiated")

      expect {
        checkout.call
      }.to raise_error(Checkout::Error, "Payment could not be initiated")

      order = Order.last

      expect(order.status).to eq("cancelled")
      expect(order.stripe_payment_intent_id).to be_nil
    end
  end
end
