# frozen_string_literal: true

class AddBodyToTestimonials < ActiveRecord::Migration[8.1]
  def change
    add_column :testimonials, :body, :text unless column_exists?(:testimonials, :body)
  end
end
