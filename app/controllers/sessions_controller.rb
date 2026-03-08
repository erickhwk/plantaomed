# frozen_string_literal: true

class SessionsController < ApplicationController
  skip_before_action :require_authentication, only: [ :new, :create, :failure ]

  def new
    redirect_to root_path if current_user
  end

  def create
    user = User.from_omniauth(request.env["omniauth.auth"])
    sign_in(user)
    redirect_to root_path, notice: "Bem-vindo, #{user.name}!"
  rescue => e
    Rails.logger.error "OmniAuth error: #{e.message}"
    redirect_to root_path, alert: "Erro ao fazer login. Tente novamente."
  end

  def failure
    redirect_to root_path, alert: "Falha na autenticação: #{params[:message]}"
  end

  def destroy
    sign_out
    redirect_to root_path, notice: "Você saiu com sucesso."
  end
end
