# frozen_string_literal: true

class AddStatusAndRequestToTestimonials < ActiveRecord::Migration[8.1]
  def change
    add_column :testimonials, :status, :string, default: "pending" unless column_exists?(:testimonials, :status)
    add_column :testimonials, :testimonial_request_id, :integer unless column_exists?(:testimonials, :testimonial_request_id)

    add_index :testimonials, :status unless index_exists?(:testimonials, :status)
    add_index :testimonials, :testimonial_request_id unless index_exists?(:testimonials, :testimonial_request_id)
  end
end
