class User < ApplicationRecord
  devise :database_authenticatable, # :registerable,
         :recoverable, :rememberable, :validatable

  has_many :favorites, dependent: :destroy
  has_many :internships, through: :favorites

  has_many :comments, dependent: :destroy

  has_one :profile

  has_many :invites,
           class_name: "Invite",
           foreign_key: "inviter_id"

  has_one :invite,
          class_name: "Invite",
          foreign_key: "invitee_id"

  after_create :create_profile
  after_create :create_invites

  def create_invites
    3.times do
      invites.create!
    end
  end
end