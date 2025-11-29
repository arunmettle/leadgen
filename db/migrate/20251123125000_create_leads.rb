# frozen_string_literal: true

class CreateLeads < ActiveRecord::Migration[8.1]
  def change
    create_table :leads do |t|
      t.references :funnel, null: false, foreign_key: true
      t.string :name
      t.string :email, null: false
      t.string :phone
      t.integer :score

      t.timestamps
    end
  end
end
