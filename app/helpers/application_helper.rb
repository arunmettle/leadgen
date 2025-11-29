module ApplicationHelper
  def public_funnel_step_link(funnel, position, preview: nil)
    url_for(
      controller: "public/funnels",
      action: "show_step",
      slug: funnel.public_slug,
      step_position: position,
      preview: preview,
      only_path: true
    )
  end

  def public_profile_link(slug)
    url_for(
      controller: "public/profiles",
      action: "show",
      slug: slug,
      only_path: true
    )
  end

  def render_stars(rating)
    value = rating.to_i.clamp(0, 5)
    filled = "★" * value
    empty = "☆" * (5 - value)
    (filled + empty).html_safe
  end

  def pending_testimonials_count
    return 0 unless user_signed_in? && current_user.profile

    current_user.profile.testimonials.pending.count
  end
end
