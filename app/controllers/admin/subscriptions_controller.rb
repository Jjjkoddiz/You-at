class Admin::SubscriptionsController < ApplicationController
  before_action :authenticate_user!

  def index
    return head :forbidden unless current_user.admin?

    redirect_to admin_home_index_path(anchor: "subscriptions")
  end
end
