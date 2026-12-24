require "rails_helper"
require "support/helpers"

RSpec.describe Like, type: :model do
  let(:owner) { create_user("owner@example.com") }
  let(:fan) { create_user("fan@example.com") }
  let!(:blog_post) { owner.posts.create!(title: "Hello") }

  it "notifies the post owner" do
    like = Like.create!(user: fan, post: blog_post)

    expect(like.notifications.sole).to have_attributes(recipient: owner, actor: fan, action: "liked", read_at: nil)
  end

  it "does not notify you about your own like" do
    expect { Like.create!(user: owner, post: blog_post) }.not_to change(UserNotification, :count)
  end

  it "broadcasts to the owner" do
    expect { Like.create!(user: fan, post: blog_post) }
      .to have_broadcasted_to(owner).from_channel(NotificationsChannel)
      .with(hash_including("type" => "new_notification", "unread_count" => 1))
  end

  it "removes the notification when unliked" do
    like = Like.create!(user: fan, post: blog_post)

    expect { like.destroy }.to change(UserNotification, :count).by(-1)
  end
end
