# frozen_string_literal: true

class CreateQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :questions do |t|
      t.references :funnel, null: false, foreign_key: true
      t.integer :position
      t.string :body, null: false
      t.string :field_type

      t.timestamps
    end

    add_index :questions, [:funnel_id, :position]
  end
end
