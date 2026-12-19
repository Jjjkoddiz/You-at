class InternshipsController < ApplicationController
  include InternshipDiscussion

  before_action :authenticate_user!

  def index
    @internships = Internship.includes(:company).order(created_at: :desc)

    @favorites_by_internship_id = current_user.favorites
      .where(internship_id: @internships.map(&:id))
      .index_by(&:internship_id)
  end

  def show
    @internship = Internship.find(params.expect(:id))

    prepare_discussion
  end
end