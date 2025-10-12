class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :family_name, :given_name, :address, :remarks])
    devise_parameter_sanitizer.permit(:sign_in, keys: [:email])
    devise_parameter_sanitizer.permit(:account_update, keys: [:family_name, :given_name, :address, :remarks, :is_admin])
  end

  def after_sign_in_path_for(resource)
    # Prüfe, ob der User gerade über den Admin-Bereich erstellt wurde
    if session[:admin_created_user]
      session.delete(:admin_created_user)
      users_path
    else
      books_path
    end
  end
end