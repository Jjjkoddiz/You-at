module CommentsHelper
  def discussion_author(user)
    user.profile&.username.presence ||
      user.name.presence ||
      "Участник"
  end

  def discussion_kind(kind)
    kind == "experience" ? "Личный опыт" : "Вопрос"
  end

  def discussion_reply_count(number)
    word = if (11..14).cover?(number % 100)
      "ответов"
    else
      case number % 10
      when 1
        "ответ"
      when 2..4
        "ответа"
      else
        "ответов"
      end
    end

    "#{number} #{word}"
  end
end