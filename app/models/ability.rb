# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    # Обсуждения: доступны всем вошедшим пользователям.
    if user.persisted?
      can :read, Comment
      can :create, Comment, user_id: user.id
      can :destroy, Comment, user_id: user.id

      # Администратор может удалять любые публикации и ответы.
      can :destroy, Comment if user.admin?
    end

    # Существующие правила проекта.
    return unless user.present? && user.admin?

    can :read, Internship
    can :read, Company

    if user.persisted?
      can :read, User, id: user.id
      can :update, User, id: user.id

      can :create, Favorite
      can :read, Favorite, user_id: user.id
      can :destroy, Favorite, user_id: user.id
    end
  end
end