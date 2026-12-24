class JsonWebToken
    def self.encode(user_id)
        payload = { user_id: user_id, exp: 1.hour.from_now.to_i}
        JWT.encode(payload, Rails.application.secret_key_base, 'HS256')
    end

    def self.user_from(token)
        payload, = JWT.decode(token, Rails.application.secret_key_base, true, algorithm: "HS256")
        User.find_by(id: payload["user_id"])
    rescue JWT::DecodeError => e
        Rails.logger.warn("JWT: #{e.class} - #{e.message}")
        nil
    end
end