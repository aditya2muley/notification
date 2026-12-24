class Like < ApplicationRecord
  belongs_to :user
  belongs_to :post
  has_many :notifications, as: :notifiable, class_name: "UserNotification", dependent: :destroy
  after_create_commit :notify_post_owner

  private

    def notify_post_owner
      return if post.user_id == user_id

      notifications.create!(recipient: post.user, actor: user, action: "liked")
    end
end
