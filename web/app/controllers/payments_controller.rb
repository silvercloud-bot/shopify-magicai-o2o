class PaymentsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:webhook]

  # POST /api/payments/checkout
  def checkout
    plan = Plan.find(params[:plan_id])
    project = CommercialProject.find(params[:project_id])

    session = Stripe::Checkout::Session.create({
      payment_method_types: ['card', 'promptpay'],
      line_items: [{
        price_data: {
          currency: params[:currency] || 'thb',
          product_data: {
            name: plan.name,
            description: "#{plan.credits} Credits",
          },
          unit_amount: (plan.price * 100).to_i,
        },
        quantity: 1,
      }],
      mode: 'payment',
      success_url: "#{request.base_url}/api/payments/success?session_id={CHECKOUT_SESSION_ID}",
      cancel_url: "#{request.base_url}/api/payments/cancel",
      metadata: {
        project_id: project.id,
        plan_id: plan.id,
        credits: plan.credits
      }
    })

    # บันทึก Order
    Order.create!(
      project_id: project.id.to_s,
      plan_id: plan.id,
      amount: plan.price,
      status: 'pending',
      gateway: 'stripe',
      stripe_session_id: session.id
    )

    render json: { url: session.url }
  end

  # GET /api/payments/success
  def success
    session = Stripe::Checkout::Session.retrieve(params[:session_id])
    order = Order.find_by(stripe_session_id: session.id)

    if order && session.payment_status == 'paid'
      order.complete!
      render json: { 
        ok: true, 
        message: "Payment successful!",
        credits: order.plan.credits
      }
    else
      render json: { ok: false, message: "Payment pending" }
    end
  end

  # POST /api/payments/webhook
  def webhook
    payload = request.body.read
    sig_header = request.env['HTTP_STRIPE_SIGNATURE']

    begin
      event = Stripe::Webhook.construct_event(
        payload, sig_header, ENV['STRIPE_WEBHOOK_SECRET']
      )
    rescue => e
      return render json: { error: e.message }, status: 400
    end

    case event.type
    when 'checkout.session.completed'
      handle_payment_success(event.data.object)
    when 'payment_intent.payment_failed'
      handle_payment_failed(event.data.object)
    end

    render json: { received: true }
  end

  private

  def handle_payment_success(session)
    order = Order.find_by(stripe_session_id: session.id)
    return unless order

    order.complete! unless order.status == 'completed'
    
    LineNotificationJob.perform_later(order.id)
  end

  def handle_payment_failed(payment_intent)
    order = Order.find_by(stripe_payment_intent: payment_intent.id)
    order&.update!(status: 'failed')
  end
end
