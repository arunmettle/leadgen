class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :profile, dependent: :destroy
  has_many :funnels, dependent: :destroy

  enum :role, { agent: "agent", admin: "admin" }, default: "agent"

  accepts_nested_attributes_for :profile
end
