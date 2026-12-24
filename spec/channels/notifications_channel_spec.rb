require "rails_helper"
require "support/helpers"

RSpec.describe NotificationsChannel, type: :channel do
  let(:user) { create_user("owner@example.com") }

  before do
    stub_connection current_user: user
    subscribe
  end

  it "streams for the current user" do
    expect(subscription).to be_confirmed
    expect(subscription).to have_stream_for(user)
  end

  it "sends the unread count on subscribe" do
    expect(transmissions.last).to eq("type" => "badge", "unread_count" => 0)
  end
end
