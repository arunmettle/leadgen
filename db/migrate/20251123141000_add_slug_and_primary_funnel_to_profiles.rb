# frozen_string_literal: true

class AddSlugAndPrimaryFunnelToProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :profiles, :slug, :string unless column_exists?(:profiles, :slug)
    add_column :profiles, :primary_funnel_id, :integer unless column_exists?(:profiles, :primary_funnel_id)

    add_index :profiles, :slug, unique: true unless index_exists?(:profiles, :slug)
    add_index :profiles, :primary_funnel_id unless index_exists?(:profiles, :primary_funnel_id)
    add_foreign_key :profiles, :funnels, column: :primary_funnel_id unless foreign_key_exists?(:profiles, :funnels, column: :primary_funnel_id)
  end
end
