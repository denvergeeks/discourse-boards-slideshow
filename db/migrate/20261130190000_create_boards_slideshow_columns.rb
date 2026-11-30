# frozen_string_literal: true

class CreateBoardsSlideshowColumns < ActiveRecord::Migration[8.1]
  def change
    create_table :boards_slideshow_columns do |t|
      # Boards retained this table name when moving from Kanban into core.
      t.references :column,
                   null: false,
                   index: { unique: true },
                   foreign_key: { to_table: :discourse_kanban_columns, on_delete: :cascade }
      t.timestamps
    end
  end
end
