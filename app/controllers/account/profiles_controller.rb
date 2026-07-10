module Account
  class ProfilesController < BaseController
    def show; end

    def edit; end

    def update
      if current_user.update(profile_params)
        redirect_to account_profile_path, notice: 'Perfil actualizado correctamente.'
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def profile_params
      params.require(:user).permit(:first_name, :last_name, :phone, :email,
                                   :password, :password_confirmation, :current_password)
    end
  end
end
