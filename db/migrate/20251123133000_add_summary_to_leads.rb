# frozen_string_literal: true

class AddSummaryToLeads < ActiveRecord::Migration[8.1]
  def change
    add_column :leads, :summary, :text
  end
end
