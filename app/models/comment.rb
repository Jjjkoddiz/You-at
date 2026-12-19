class Comment < ApplicationRecord
  belongs_to :internship
  belongs_to :user

  belongs_to :parent_comment,
             class_name: "Comment",
             foreign_key: :comment_id,
             inverse_of: :replies,
             optional: true

  has_many :replies,
           -> { order(created_at: :asc, id: :asc) },
           class_name: "Comment",
           foreign_key: :comment_id,
           inverse_of: :parent_comment,
           dependent: :destroy

  scope :roots, -> { where(comment_id: nil) }

  before_validation :prepare_content

  validates :body,
            presence: { message: "Напишите текст сообщения." },
            length: {
              maximum: 3000,
              message: "Текст должен быть не длиннее 3000 символов."
            }

  validates :title,
            presence: { message: "Добавьте заголовок." },
            length: {
              maximum: 120,
              message: "Заголовок должен быть не длиннее 120 символов."
            },
            unless: :reply?

  validates :kind,
            inclusion: {
              in: %w[question experience],
              message: "Выберите вопрос или личный опыт."
            }

  validate :valid_parent

  def reply?
    comment_id.present? || parent_comment.present?
  end

  private

  def prepare_content
    self.body = body.to_s.strip
    self.title = title.to_s.strip

    if reply?
      self.title = nil
      self.kind = parent_comment.kind if parent_comment
    end
  end

  def valid_parent
    return unless reply?

    if parent_comment.nil?
      errors.add(:base, "Публикация для ответа не найдена.")
    elsif parent_comment == self || parent_comment.reply?
      errors.add(:base, "Ответ можно оставить только под основной публикацией.")
    elsif parent_comment.internship_id != internship_id
      errors.add(:base, "Ответ должен относиться к той же стажировке.")
    end
  end
end
