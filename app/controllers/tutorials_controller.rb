class TutorialsController < ApplicationController
  def show
    @step = params[:step].to_i
    session[:test_started_at] = Time.current.to_i if @step == 6 && params[:retry].blank? && session[:test_started_at].blank?
    @test_started_at = Time.zone.at(session[:test_started_at].to_i) if session[:test_started_at]
    @received = @test_started_at && current_user.last_ping_at && current_user.last_ping_at >= @test_started_at
    render "tutorials/step#{@step}"
  end

  def complete
    session.delete(:test_started_at)
    current_user.update!(tutorial_completed_at: Time.current)
    redirect_to timeline_path, notice: "観測員登録が完了しました。いってらっしゃい"
  end
end
