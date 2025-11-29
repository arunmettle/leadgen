# frozen_string_literal: true

class CreateTestimonialRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :testimonial_requests do |t|
      t.references :profile, null: false, foreign_key: true
      t.string :token, null: false
      t.string :client_name
      t.string :client_email
      t.string :status, default: "open"
      t.datetime :responded_at

      t.timestamps
    end

    add_index :testimonial_requests, :token, unique: true
    add_index :testimonial_requests, :status
  end
end
