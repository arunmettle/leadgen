# frozen_string_literal: true

class CreateLeadAnswers < ActiveRecord::Migration[8.1]
  def change
    create_table :lead_answers do |t|
      t.references :lead, null: false, foreign_key: true
      t.references :question, null: false, foreign_key: true
      t.text :value

      t.timestamps
    end

    add_index :lead_answers, [:lead_id, :question_id]
  end
end
