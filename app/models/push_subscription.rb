# frozen_string_literal: true

class PushSubscription < ApplicationRecord
  belongs_to :pushable, polymorphic: true

  validates :endpoint, presence: true, uniqueness: true
  validates :p256dh_key, presence: true
  validates :auth_key, presence: true

  scope :active, -> { where(active: true) }

  def deactivate!
    update!(active: false)
  end
end
