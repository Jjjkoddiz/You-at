class InviteMailer < ApplicationMailer

  def send_link
    @url = use_invite_url(params[:token])

    mail(
      to: params[:email],
      subject: "Вас пригласили в YOU AT"
    )
  end

end
