# frozen_string_literal: true

class DropQuestionsAndQuestionId < ActiveRecord::Migration[8.1]
  def change
    if foreign_key_exists?(:lead_answers, :questions)
      remove_foreign_key :lead_answers, :questions
    end
    remove_reference :lead_answers, :question, index: true, if_exists: true
    drop_table :questions, if_exists: true
  end
end
