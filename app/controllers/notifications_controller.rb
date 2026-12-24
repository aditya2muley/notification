class NotificationsController < ApplicationController
  def index
    list = current_user.notifications.includes(:actor).order(created_at: :desc).limit(30)
    render json: { unread_count: current_user.notifications.unread.count,
                   notifications: list.map(&:as_payload) }
  end

  def read_all
    current_user.notifications.unread.update_all(read_at: Time.current)
    NotificationsChannel.broadcast_to(current_user, { type: "badge", unread_count: 0 })
    head :no_content
  end
end
