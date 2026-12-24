module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      token = request.params[:token].to_s
      Rails.logger.warn "Cable token: length=#{token.length}, parts=#{token.split('.').size}"

      self.current_user = JsonWebToken.user_from(token)
      reject_unauthorized_connection unless current_user
    end
  end
end
