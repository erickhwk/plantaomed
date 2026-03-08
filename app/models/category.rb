# frozen_string_literal: true

class Category < ApplicationRecord
  belongs_to :user
  has_many :shifts

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validates :color, presence: true
end
