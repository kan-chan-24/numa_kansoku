module ApplicationHelper
  NAV_ICONS = {
    "observe" => '<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/><circle cx="11" cy="11" r="1.5" fill="currentColor"/>',
    "ranking" => '<path d="M5 20V12M12 20V6M19 20V15"/>',
    "users"   => '<circle cx="9" cy="9" r="3"/><circle cx="17" cy="11" r="2.2"/><path d="M3.5 19c.8-3 3-4.5 5.5-4.5s4.7 1.5 5.5 4.5M15 15.5c2.6 0 4.3 1.2 5 3.5"/>',
    "mypage"  => '<circle cx="12" cy="12" r="8"/><circle cx="12" cy="12" r="2.5"/><path d="M12 4v3M12 17v3M4 12h3M17 12h3"/>'
  }.freeze

  def nav_items
    [
      [timeline_path, "observe", "観測", controller_name == "timelines"],
      [ranking_path, "ranking", "ランキング", controller_name == "rankings"],
      [users_path, "users", "観測員", controller_name == "users" && !own_profile?],
      [mypage_path, "mypage", "マイページ", %w[mypages tutorials].include?(controller_name) || own_profile?]
    ]
  end

  # 自分のプロフィール（観測記録）を見ているときは「マイページ」を光らせる
  def own_profile?
    controller_name == "users" && action_name == "show" && @user == current_user
  end

  def nav_icon(key, size: "w-5 h-5")
    tag.svg(NAV_ICONS[key].html_safe, viewBox: "0 0 24 24", class: size, fill: "none", stroke: "currentColor",
            "stroke-width": "1.6", "stroke-linecap": "round", "stroke-linejoin": "round")
  end

  def tab_link(label, path, active)
    link_to label, path, class: "tab #{'tab-active font-bold' if active}"
  end

  def relative_time(time)
    diff = Time.current - time
    return "たった今" if diff < 60
    return "#{(diff / 60).to_i}分前" if diff < 3600
    return "#{(diff / 3600).to_i}時間前" if diff < 86_400
    return "#{(diff / 86_400).to_i}日前" if diff < 7 * 86_400

    l(time, format: "%-m/%-d %H:%M")
  end

  # 沈没具合（称号）のバッジ。深いほど大きく、赤く
  def depth_badge(title, depth)
    tag.span(title, class: "lv-badge lv-#{depth}")
  end

  def depth_meter(depth)
    safe_join((1..7).map { |i| tag.span(class: "inline-block w-2 h-2 rounded-full #{i <= depth ? "lv-dot-on-#{depth}" : 'border border-base-content/25'}") }, " ")
  end
end
