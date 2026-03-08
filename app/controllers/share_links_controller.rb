# frozen_string_literal: true

class ShareLinksController < ApplicationController
  def index
    @share_links = current_user.share_links.order(created_at: :desc)
  end

  def create
    @share_link = current_user.share_links.create!(active: true)
    redirect_to share_links_path, notice: "Link de compartilhamento criado."
  end

  def destroy
    link = current_user.share_links.find(params[:id])
    link.revoke!
    redirect_to share_links_path, notice: "Link revogado."
  end
end
