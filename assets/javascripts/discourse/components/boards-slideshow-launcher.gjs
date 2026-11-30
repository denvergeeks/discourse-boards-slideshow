import Component from "@glimmer/component";
import { LinkTo } from "@ember/routing";
import { service } from "@ember/service";
import { i18n } from "discourse-i18n";

export default class BoardsSlideshowLauncher extends Component {
  @service router;
  @service siteSettings;

  get boardId() {
    const route = this.router.currentRoute;
    if (
      this.siteSettings.boards_slideshow_enabled &&
      (route?.name === "boardsBoard" || route?.name === "boardsBoardCard")
    ) {
      return route.params.id;
    }
  }

  <template>
    {{#if this.boardId}}
      <div class="boards-slideshow-launcher">
        <LinkTo
          class="btn btn-default"
          @model={{this.boardId}}
          @route="boardsSlideshow"
        >
          {{i18n "boards_slideshow.launcher"}}
        </LinkTo>
      </div>
    {{/if}}
  </template>
}
