# frozen_string_literal: true

class CreateFunnels < ActiveRecord::Migration[8.1]
  def change
    create_table :funnels do |t|
      t.string :title, null: false
      t.text :description
      t.references :user, null: false, foreign_key: true
      t.string :public_slug

      t.timestamps
    end

    add_index :funnels, :public_slug, unique: true
  end
end
