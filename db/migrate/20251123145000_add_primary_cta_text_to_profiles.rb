# frozen_string_literal: true

class AddPrimaryCtaTextToProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :profiles, :primary_cta_text, :string unless column_exists?(:profiles, :primary_cta_text)
  end
end
