import DiscourseRoute from "discourse/routes/discourse";
import { i18n } from "discourse-i18n";
import { loadSlideshowSettings } from "../lib/slideshow-data.js";

export default class BoardsSlideshowRoute extends DiscourseRoute {
  model({ board_id: boardId }) {
    return loadSlideshowSettings(boardId);
  }

  titleToken() {
    return i18n("boards_slideshow.launcher");
  }
}
