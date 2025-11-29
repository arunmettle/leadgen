# frozen_string_literal: true

class RemoveLegacyFieldsFromTestimonials < ActiveRecord::Migration[8.1]
  def change
    remove_column :testimonials, :excerpt, :string, if_exists: true
    remove_column :testimonials, :full_text, :text, if_exists: true
  end
end
