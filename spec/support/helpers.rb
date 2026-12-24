module Helpers
  def create_user(email)
    User.create!(email: email, password: "secret123")
  end

  def auth(user)
    { "Authorization" => "Bearer #{JsonWebToken.encode(user.id)}" }
  end
end

RSpec.configure { |config| config.include Helpers }
