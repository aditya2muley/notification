require "rails_helper"
require "support/helpers"

RSpec.describe ApplicationCable::Connection, type: :channel do
  let(:user) { create_user("owner@example.com") }

  it "connects with a valid token" do
    connect "/cable?token=#{JsonWebToken.encode(user.id)}"

    expect(connection.current_user).to eq(user)
  end

  it "rejects a missing token" do
    expect { connect "/cable" }.to have_rejected_connection
  end

  it "rejects a bad token" do
    expect { connect "/cable?token=PASTE_OWNER_TOKEN" }.to have_rejected_connection
  end
end
