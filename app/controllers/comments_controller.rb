class CommentsController < ApplicationController
  include InternshipDiscussion

  before_action :authenticate_user!
  before_action :set_internship

  rescue_from CanCan::AccessDenied do
    render plain: "У вас нет доступа к этому действию.",
           status: :forbidden
  end

  def create
    attributes = params.expect(
      comment: [:title, :body, :kind, :comment_id]
    )

    parent_id = attributes.delete(:comment_id)

    @comment = @internship.comments.build(attributes)
    @comment.user = current_user

    if parent_id.present?
      @comment.parent_comment = @internship.comments.roots.find(parent_id)
    end

    authorize! :create, @comment

    if @comment.save
      thread = @comment.parent_comment || @comment

      redirect_to internship_path(
        @internship,
        discussion: discussion_filter == "all" ? "all" : thread.kind,
        open: thread.id,
        anchor: "comment_#{thread.id}"
      ), status: :see_other
    else
      if @comment.reply?
        @discussion_reply_form = @comment
        @discussion_open_id = @comment.comment_id.to_s

        filter = if discussion_filter == "all"
          "all"
        else
          @comment.parent_comment.kind
        end

        prepare_discussion(filter: filter)
      else
        @discussion_form = @comment

        prepare_discussion
      end

      render "internships/show", status: :unprocessable_content
    end
  end

  def destroy
    comment = @internship.comments.find(params.expect(:id))

    authorize! :destroy, comment

    parent_id = comment.comment_id

    comment.destroy!

    redirect_to internship_path(
      @internship,
      discussion: discussion_filter,
      open: parent_id,
      anchor: parent_id ? "comment_#{parent_id}" : "discussion"
    ), status: :see_other
  end

  private

  def set_internship
    @internship = Internship.find(params.expect(:internship_id))
  end
end