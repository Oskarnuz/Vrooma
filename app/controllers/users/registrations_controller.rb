module Users
  class RegistrationsController < Devise::RegistrationsController
    def after_sign_up_path_for(_resource)
      account_root_path
    end

    def after_inactive_sign_up_path_for(_resource)
      root_path
    end
  end
end
