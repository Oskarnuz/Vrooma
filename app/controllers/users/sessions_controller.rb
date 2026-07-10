module Users
  class SessionsController < Devise::SessionsController
    def after_sign_in_path_for(resource)
      resource.admin? ? admin_root_path : account_root_path
    end
  end
end
