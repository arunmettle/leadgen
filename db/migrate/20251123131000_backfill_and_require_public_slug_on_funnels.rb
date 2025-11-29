# frozen_string_literal: true

class BackfillAndRequirePublicSlugOnFunnels < ActiveRecord::Migration[8.1]
  def up
    Funnel.reset_column_information

    Funnel.where(public_slug: nil).find_each do |funnel|
      funnel.update_columns(public_slug: generate_unique_slug(funnel))
    end

    change_column_null :funnels, :public_slug, false
  end

  def down
    change_column_null :funnels, :public_slug, true
  end

  private

  def generate_unique_slug(funnel)
    base = (funnel.title.presence || "funnel").parameterize
    slug = base
    suffix = 1
    while Funnel.exists?(public_slug: slug)
      suffix += 1
      slug = "#{base}-#{suffix}"
    end
    slug
  end
end
