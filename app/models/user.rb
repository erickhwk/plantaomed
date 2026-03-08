# frozen_string_literal: true

class User < ApplicationRecord
  has_many :shifts, dependent: :destroy
  has_many :workplaces, dependent: :destroy
  has_many :categories, dependent: :destroy
  has_many :share_links, dependent: :destroy
  has_many :push_subscriptions, as: :pushable, dependent: :destroy

  validates :provider, presence: true
  validates :uid, presence: true, uniqueness: { scope: :provider }
  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false }

  DEFAULT_CATEGORIES = [
    { name: "Plantão", color: "#FFFFFF", default: true },
    { name: "Troca", color: "#FBBF24", default: false },
    { name: "Plantão PG", color: "#34D399", default: false },
    { name: "Coringa", color: "#22D3EE", default: false }
  ].freeze

  def self.from_omniauth(auth)
    user = find_or_initialize_by(provider: auth.provider, uid: auth.uid)
    user.name = auth.info.name
    user.email = auth.info.email
    user.avatar_url = auth.info.image

    is_new = user.new_record?
    user.save!
    user.seed_default_categories! if is_new
    user
  end

  def seed_default_categories!
    DEFAULT_CATEGORIES.each do |attrs|
      categories.find_or_create_by!(name: attrs[:name]) do |cat|
        cat.color = attrs[:color]
        cat.default = attrs[:default]
      end
    end
  end
end
