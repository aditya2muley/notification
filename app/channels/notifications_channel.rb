class NotificationsChannel < ApplicationCable::Channel
  def subscribed
    stream_for current_user
    transmit({ type: "badge", unread_count: current_user.notifications.unread.count })
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
