# frozen_string_literal: true

# Disponível apenas em desenvolvimento. Nunca exposto em produção.
class Dev::SessionsController < ApplicationController
  skip_before_action :require_authentication

  def create
    raise "Dev login não disponível fora do ambiente de desenvolvimento" unless Rails.env.development?

    user = User.find_or_create_by!(provider: "google_oauth2", uid: "dev_user_001") do |u|
      u.name = "Dr. Murilo (Dev)"
      u.email = "dev@plantaomed.local"
    end
    user.seed_default_categories! if user.categories.empty?

    sign_in(user)
    redirect_to root_path, notice: "Logado como #{user.name} (modo dev)"
  end
end
