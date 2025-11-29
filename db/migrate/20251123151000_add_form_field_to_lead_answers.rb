# frozen_string_literal: true

class AddFormFieldToLeadAnswers < ActiveRecord::Migration[8.1]
  def change
    add_reference :lead_answers, :form_field, foreign_key: true unless column_exists?(:lead_answers, :form_field_id)
    change_column_null :lead_answers, :question_id, true if column_exists?(:lead_answers, :question_id)
  end
end
