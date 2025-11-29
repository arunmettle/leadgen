# frozen_string_literal: true

class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :display_name, null: false
      t.string :tagline
      t.text :bio
      t.string :phone_number
      t.string :email
      t.string :website_url
      t.string :office_address
      t.string :license_number
      t.string :service_areas
      t.string :facebook_url
      t.string :instagram_url
      t.string :linkedin_url
      t.boolean :is_public, default: true, null: false
      t.string :slug

      t.timestamps
    end

    add_index :profiles, :slug
  end
end
