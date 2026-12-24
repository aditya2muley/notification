class ApplicationController < ActionController::API
    before_action :authenticate!

    private

    attr_reader :current_user

    def authenticate!
        header = request.headers["Authorization"].to_s
        token = header.split(" ").last
        Rails.logger.warn "Auth header: present=#{header.present?}, parts=#{token.to_s.split('.').size}"

        @current_user = JsonWebToken.user_from(token)
        head :unauthorized unless @current_user
    end

end
