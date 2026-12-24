class LikesController < ApplicationController
    def create
      post = Post.find(params[:post_id])
      Like.create_or_find_by!(user: current_user, post: post) # liking twice does nothing
      head :created
    end

    def destroy
      current_user.likes.find_by(post_id: params[:post_id])&.destroy
      head :no_content
    end
end
