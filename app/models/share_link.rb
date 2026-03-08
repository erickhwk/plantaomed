# frozen_string_literal: true

class ShareLink < ApplicationRecord
  belongs_to :user
  has_many :subscribers, dependent: :destroy

  validates :token, presence: true, uniqueness: true

  before_validation :generate_token, on: :create

  def revoke!
    update!(active: false)
  end

  private

  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(16)
  end
end
