import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";
import { i18n } from "discourse-i18n";
import { buildSlides, loadSlideshowSettings } from "../lib/slideshow-data.js";

export default class BoardsSlideshowDeckRoute extends DiscourseRoute {
  async model({ board_id: boardId, column_id: columnId }) {
    const settings = await loadSlideshowSettings(boardId);
    const column = settings.columns.find(
      ({ id }) => String(id) === String(columnId)
    );
    const result = {
      board: settings.board,
      column,
      available: false,
      slides: [],
    };

    if (!column?.eligible || !column.enabled) {
      return result;
    }

    const { board, columns } = await ajax(`/boards/api/boards/${boardId}.json`);
    const source = columns.find(({ id }) => id === column.id);
    if (source?.default_sort === "priority") {
      result.available = true;
      result.slides = buildSlides(source, board.show_topic_thumbnail);
    }

    return result;
  }

  titleToken() {
    return i18n("boards_slideshow.launcher");
  }
}
