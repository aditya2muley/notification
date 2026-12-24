require "rails_helper"
require "support/helpers"

RSpec.describe "API", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:owner) { create_user("owner@example.com") }
  let(:fan) { create_user("fan@example.com") }
  let!(:blog_post) { owner.posts.create!(title: "Hello") }

  describe "POST /login" do
    it "returns a token" do
      post "/login", params: { email: fan.email, password: "secret123" }, as: :json

      expect(response).to have_http_status(:ok)
      expect(JsonWebToken.user_from(response.parsed_body["token"])).to eq(fan)
    end

    it "rejects a wrong password" do
      post "/login", params: { email: fan.email, password: "wrong" }, as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "likes" do
    it "requires a token" do
      post "/posts/#{blog_post.id}/like"

      expect(response).to have_http_status(:unauthorized)
    end

    it "rejects an expired token" do
      headers = auth(fan)
      travel 2.hours
      post "/posts/#{blog_post.id}/like", headers: headers

      expect(response).to have_http_status(:unauthorized)
    end

    it "likes only once" do
      expect { 2.times { post "/posts/#{blog_post.id}/like", headers: auth(fan) } }
        .to change(Like, :count).by(1).and change(UserNotification, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "unlikes" do
      Like.create!(user: fan, post: blog_post)
      delete "/posts/#{blog_post.id}/like", headers: auth(fan)

      expect(response).to have_http_status(:no_content)
      expect(Like.count).to eq(0)
    end
  end

  describe "notifications" do
    before { Like.create!(user: fan, post: blog_post) }

    it "lists your own notifications" do
      get "/notifications", headers: auth(owner)

      expect(response.parsed_body["unread_count"]).to eq(1)
      expect(response.parsed_body["notifications"].size).to eq(1)
    end

    it "hides other users' notifications" do
      get "/notifications", headers: auth(fan)

      expect(response.parsed_body["notifications"]).to be_empty
    end

    it "marks all as read" do
      post "/notifications/read_all", headers: auth(owner)

      expect(response).to have_http_status(:no_content)
      expect(owner.notifications.unread.count).to eq(0)
    end
  end
end
