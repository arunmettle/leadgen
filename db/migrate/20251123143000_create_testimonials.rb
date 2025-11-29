# frozen_string_literal: true

class CreateTestimonials < ActiveRecord::Migration[8.1]
  def change
    create_table :testimonials do |t|
      t.references :profile, null: false, foreign_key: true
      t.string :client_name, null: false
      t.string :excerpt
      t.text :full_text
      t.integer :rating
      t.integer :position

      t.timestamps
    end

    add_index :testimonials, [:profile_id, :position]
  end
end
