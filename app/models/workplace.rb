# frozen_string_literal: true

class Workplace < ApplicationRecord
  belongs_to :user
  has_many :shifts

  validates :name, presence: true, uniqueness: { scope: :user_id, case_sensitive: false }

  scope :active, -> { where(active: true) }
  scope :alphabetical, -> { order(:name) }

  def deactivate!
    update!(active: false)
  end
end
