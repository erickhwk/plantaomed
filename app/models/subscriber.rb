# frozen_string_literal: true

class Subscriber < ApplicationRecord
  belongs_to :share_link
  has_many :push_subscriptions, as: :pushable, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { scope: :share_link_id }
end
