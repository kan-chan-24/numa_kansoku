class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:nickname, :icon])
    devise_parameter_sanitizer.permit(:account_update, keys: [:nickname, :icon])
  end

  def after_sign_in_path_for(_resource)
    timeline_path
  end

  def test_tools_enabled?
    !Rails.env.production? || ENV["ENABLE_TEST_TOOLS"] == "true"
  end
  helper_method :test_tools_enabled?
end
