class Checkout
  DELIVERY_FEE = BigDecimal("60.00")

  class Error < StandardError; end

  def initialize(user:, items:)
    @user = user
    @items = items
  end

  def call
    normalized_items = normalize_items
    books = fetch_books(normalized_items)
    subtotal = calculate_subtotal(normalized_items, books)

    order = create_order(normalized_items, books, subtotal)
    payment_intent = create_payment_intent(order)

    order.update!(stripe_payment_intent_id: payment_intent.id)

    {
      order: order,
      client_secret: payment_intent.client_secret
    }
  rescue StripePaymentIntent::Error => e
    order&.update!(status: "cancelled")
    raise Error, e.message
  end

  private

  def normalize_items
    raise Error, "Cart cannot be empty" if @items.blank?

    normalized = @items.each_with_object(Hash.new(0)) do |item, result|
      book_id = item[:book_id] || item["book_id"]
      quantity = item[:quantity] || item["quantity"]

      unless book_id.present? && quantity.present?
        raise Error, "Invalid cart item"
      end

      quantity = Integer(quantity.to_s, 10)
      raise Error, "Quantity must be greater than zero" unless quantity.positive?

      result[Integer(book_id.to_s, 10)] += quantity
    rescue ArgumentError, TypeError
      raise Error, "Invalid cart item"
    end

    normalized
  end

  def fetch_books(normalized_items)
    books = Book.where(id: normalized_items.keys).index_by(&:id)

    unless books.size == normalized_items.size
      raise Error, "One or more books could not be found"
    end

    books
  end

  def calculate_subtotal(normalized_items, books)
    normalized_items.sum do |book_id, quantity|
      books.fetch(book_id).price * quantity
    end
  end

  def create_order(normalized_items, books, subtotal)
    Order.transaction do
      order = @user.orders.create!(
        subtotal: subtotal,
        delivery_fee: DELIVERY_FEE,
        total: subtotal + DELIVERY_FEE,
        currency: "ZAR"
      )

      normalized_items.each do |book_id, quantity|
        book = books.fetch(book_id)

        order.order_items.create!(
          book: book,
          book_title: book.title,
          quantity: quantity,
          unit_price: book.price
        )
      end

      order
    end
  rescue ActiveRecord::RecordInvalid => e
    raise Error, e.record.errors.full_messages.to_sentence
  end

  def create_payment_intent(order)
    StripePaymentIntent.create(
      amount: (order.total * 100).to_i,
      currency: order.currency.downcase
    )
  end
end
