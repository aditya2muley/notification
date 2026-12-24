class SessionsController < ApplicationController
    skip_before_action :authenticate!

    def create
        user = User.authenticate_by(email: params[:email].to_s, password: params[:password].to_s)
        return head :unauthorized unless user

        render json: { token: JsonWebToken.encode(user.id) }
    end
end
