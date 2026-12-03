class Users::RegistrationsController < Devise::RegistrationsController
  # 退会：報告なし・記録はすべて削除し、オートメーション削除の案内へ
  def destroy
    resource.destroy
    Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name)
    redirect_to goodbye_path, status: :see_other
  end

  protected

  def after_sign_up_path_for(_resource)
    tutorial_path(1)
  end

  def after_update_path_for(_resource)
    mypage_path
  end
end
