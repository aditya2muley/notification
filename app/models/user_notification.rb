class UserNotification < ApplicationRecord
  belongs_to :notifiable, polymorphic: true
  belongs_to :recipient, class_name: "User"
  belongs_to :actor, class_name: "User"

  scope :unread, -> { where(read_at: nil) }
  after_create_commit { push("new_notification") }
  after_destroy_commit { push("badge") }

  def as_payload
    { id: id, actor: actor.email, action: action, read: read_at.present?, created_at: created_at }
  end

  private

  def push(type)
    data = { type: type, unread_count: UserNotification.unread.where(recipient_id: recipient_id).count }
    data[:notification] = as_payload if type == "new_notification"
    NotificationsChannel.broadcast_to(recipient, data)
  end
end
