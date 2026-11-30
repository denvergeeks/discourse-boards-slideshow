# frozen_string_literal: true

module DiscourseBoardsSlideshow
  class SlideshowColumn < ActiveRecord::Base
    self.table_name = "boards_slideshow_columns"

    belongs_to :column, class_name: "Boards::Column"
  end
end
