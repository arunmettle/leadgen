# frozen_string_literal: true

class CreateFormFields < ActiveRecord::Migration[8.1]
  def change
    create_table :form_fields do |t|
      t.references :funnel_step, null: false, foreign_key: true
      t.string :label, null: false
      t.string :field_type, null: false
      t.boolean :required, default: true, null: false
      t.integer :position
      t.string :placeholder
      t.string :help_text
      t.text :options

      t.timestamps
    end

    add_index :form_fields, [:funnel_step_id, :position]
  end
end
