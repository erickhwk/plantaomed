# frozen_string_literal: true

class Shift < ApplicationRecord
  belongs_to :user
  belongs_to :workplace
  belongs_to :category

  enum :period, { day: 0, night: 1 }

  validates :date, presence: true
  validates :period, presence: true
  validates :date, uniqueness: {
    scope: [ :user_id, :period ],
    message: "já possui um plantão neste período"
  }
  validates :notes, length: { maximum: 500 }

  scope :for_month, ->(year, month) {
    where(date: Date.new(year, month).beginning_of_month..Date.new(year, month).end_of_month)
  }
  scope :for_date, ->(date) { where(date: date) }
  scope :chronological, -> { order(date: :asc, period: :asc) }
end
