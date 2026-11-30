# frozen_string_literal: true

module DiscourseBoardsSlideshow
  class BaseController < ::ApplicationController
    requires_plugin PLUGIN_NAME
    requires_plugin "boards"

    before_action :dont_cache_page
    before_action :find_readable_board

    private

    def find_readable_board
      @board = ::Boards::Board.find_by(id: params[:board_id])
      raise Discourse::NotFound unless @board
      raise Discourse::InvalidAccess unless guardian.can_read_board?(@board)
    end

    def find_column
      @board.columns.find_by(id: params[:column_id]) || raise(Discourse::NotFound)
    end
  end
end
