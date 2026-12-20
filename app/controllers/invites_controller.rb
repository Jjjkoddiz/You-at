class InvitesController < ApplicationController
  before_action :authenticate_user!, only: %i[index update]

  def index
    unless current_user.admin?
      return redirect_to root_path, alert: "У вас нет доступа."
    end

    @invites = Invite.used.includes(:inviter, :invitee)
  end

  def update
    invite = current_user.invites.left.find(params.expect(:id))

    email = params.expect(invite: [:email])[:email].to_s.strip.downcase

    if email.blank? || User.exists?(email: email)
      return redirect_to profile_path,
                         alert: "Укажите почту нового пользователя."
    end

    token = SecureRandom.hex(32)

    invite.with_lock do
      raise ActiveRecord::RecordNotFound unless invite.email.nil?

      invite.update!(email: email, token: token)
    end

    InviteMailer.with(email: email, token: token)
                .send_link.deliver_now

    redirect_to profile_path,
                flash: { invite_sent: "Приглашение отправлено." },
                status: :see_other

  rescue ActiveRecord::RecordInvalid => error
    redirect_to profile_path,
                alert: error.record.errors.full_messages.to_sentence
  end

  def use
    @invite = find_invite
  end

  def create_user
    @invite = find_invite

    @invite.with_lock do
      unless @invite.invitee_id.nil? &&
             @invite.token == params[:token]

        raise ActiveRecord::RecordNotFound
      end

      @user = User.create!(
        email: @invite.email,
        password: params.expect(:password),
        admin: false
      )

      @invite.update!(
        invitee: @user,
        token: nil
      )
    end

    redirect_to new_user_session_path,
                notice: "Аккаунт создан. Теперь войдите в систему.",
                status: :see_other

  rescue ActiveRecord::RecordInvalid => error
    flash.now[:alert] = error.record.errors.full_messages.to_sentence
    render :use, status: :unprocessable_content
  end

  private

  def find_invite
    token = params.expect(:token).presence

    raise ActiveRecord::RecordNotFound unless token

    Invite.where.not(email: nil)
          .find_by!(token: token, invitee_id: nil)
  end
end