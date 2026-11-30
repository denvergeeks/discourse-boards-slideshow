# frozen_string_literal: true

module DiscourseBoardsSlideshow
  class PagesController < BaseController
    def respond
      find_column if params[:column_id]
      render body: nil
    end
  end
end
