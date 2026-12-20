class Admin::HomeController < ApplicationController
  before_action :authenticate_user!

  def index
    return head :forbidden unless current_user.admin?

    @subscriptions = Subscription.order(created_at: :desc, id: :desc)
  end
end
