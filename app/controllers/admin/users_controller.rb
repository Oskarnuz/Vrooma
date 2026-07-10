module Admin
  class UsersController < BaseController
    before_action :set_user, only: [:show, :update]

    def index
      users = User.order(created_at: :desc)
      users = users.where('email ILIKE ? OR first_name ILIKE ?',
                          "%#{params[:q]}%", "%#{params[:q]}%") if params[:q].present?
      @pagy, @users = pagy(users, limit: 25)
    end

    def show
      @orders = @user.orders.recent.limit(10)
    end

    def update
      if @user.update(user_params)
        redirect_to admin_user_path(@user), notice: 'Usuario actualizado.'
      else
        render :show, status: :unprocessable_entity
      end
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:role)
    end
  end
end
