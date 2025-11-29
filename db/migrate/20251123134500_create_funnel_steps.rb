# frozen_string_literal: true

class CreateFunnelSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :funnel_steps do |t|
      t.references :funnel, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.integer :position

      t.timestamps
    end

    add_index :funnel_steps, [:funnel_id, :position]
  end
end
