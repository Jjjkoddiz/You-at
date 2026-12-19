module InternshipDiscussion
  extend ActiveSupport::Concern

  private

  def discussion_filter
    value = params[:discussion].to_s

    %w[question experience].include?(value) ? value : "all"
  end

  def prepare_discussion(filter: discussion_filter)
    @discussion_filter = filter

    @discussion_threads = @internship.comments.roots
      .includes({ user: :profile }, { replies: { user: :profile } })
      .order(created_at: :desc, id: :desc)

    if @discussion_filter != "all"
      @discussion_threads = @discussion_threads.where(
        kind: @discussion_filter
      )
    end

    @discussion_form ||= @internship.comments.build(
      kind: @discussion_filter == "experience" ? "experience" : "question"
    )

    @discussion_open_id ||= params[:open].to_s
  end
end