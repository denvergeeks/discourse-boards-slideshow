# frozen_string_literal: true

module DiscourseBoardsSlideshow
  class ColumnsController < BaseController
    before_action :ensure_logged_in, only: :update

    def index
      can_manage = guardian.can_manage_board?(@board)
      enabled_ids =
        SlideshowColumn.where(column_id: @board.columns.select(:id)).pluck(:column_id).to_set

      columns =
        @board.columns.filter_map do |column|
          enabled = enabled_ids.include?(column.id)
          eligible = column.priority?
          available = eligible && enabled
          next unless can_manage || available

          { id: column.id, title: column.unicode_title, eligible:, enabled: }
        end

      render json: {
               board: {
                 id: @board.id,
                 slug: @board.slug,
                 title: @board.unicode_name,
               },
               columns:,
               can_manage:,
             }
    end

    def update
      raise Discourse::InvalidAccess unless guardian.can_manage_board?(@board)

      column = find_column
      enabled =
        case params[:enabled]
        when true, "true"
          true
        when false, "false"
          false
        else
          raise Discourse::InvalidParameters.new(:enabled)
        end

      updated =
        column.with_lock do
          next false if enabled && !column.priority?

          if enabled
            SlideshowColumn.find_or_create_by!(column:)
          else
            SlideshowColumn.where(column:).delete_all
          end
          true
        end

      unless updated
        return render_json_error(I18n.t("boards_slideshow.errors.priority_required"), status: 422)
      end

      render json: { column_id: column.id, enabled: }
    end
  end
end
