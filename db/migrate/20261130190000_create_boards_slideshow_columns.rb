# frozen_string_literal: true

class CreateBoardsSlideshowColumns < ActiveRecord::Migration[8.1]
  def change
    create_table :boards_slideshow_columns do |t|
      t.bigint :column_id, null: false
      t.timestamps
      t.index :column_id, unique: true
      # Boards retained this table name when moving from Kanban into core.
      t.foreign_key :discourse_kanban_columns, column: :column_id, on_delete: :cascade
    end
  end
end
