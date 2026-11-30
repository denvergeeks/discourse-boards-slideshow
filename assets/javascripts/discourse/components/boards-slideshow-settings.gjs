import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { array, fn } from "@ember/helper";
import { action } from "@ember/object";
import { LinkTo } from "@ember/routing";
import { popupAjaxError } from "discourse/lib/ajax-error";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";
import { setSlideshowEnabled } from "../lib/slideshow-data.js";

export default class BoardsSlideshowSettings extends Component {
  @tracked overrides = {};
  @tracked saving = false;

  get columns() {
    return this.args.model.columns.map((column) => {
      const enabled = this.overrides[column.id] ?? column.enabled;
      return {
        ...column,
        enabled,
        available: column.eligible && enabled,
        canToggle: column.eligible || enabled,
        toggleLabel: i18n(
          enabled ? "boards_slideshow.disable" : "boards_slideshow.enable",
          { column: column.title }
        ),
      };
    });
  }

  @action
  async toggle(column) {
    if (this.saving) {
      return;
    }
    this.saving = true;
    try {
      const { enabled } = await setSlideshowEnabled(
        this.args.model.board.id,
        column.id,
        !column.enabled
      );
      if (!this.isDestroying) {
        this.overrides = { ...this.overrides, [column.id]: enabled };
      }
    } catch (error) {
      if (!this.isDestroying) {
        popupAjaxError(error);
      }
    } finally {
      if (!this.isDestroying) {
        this.saving = false;
      }
    }
  }

  <template>
    <div class="boards-slideshow">
      <LinkTo
        @models={{array @model.board.slug @model.board.id}}
        @route="boardsBoard"
      >
        {{i18n "boards_slideshow.back_to_board"}}
      </LinkTo>
      <h1>{{i18n "boards_slideshow.board_title" board=@model.board.title}}</h1>

      {{#if this.columns.length}}
        <ul class="boards-slideshow__columns">
          {{#each this.columns key="id" as |column|}}
            <li
              class="boards-slideshow__column"
              data-slideshow-column-id={{column.id}}
            >
              <h2>{{column.title}}</h2>
              <div class="boards-slideshow__column-actions">
                {{#if column.available}}
                  <LinkTo
                    class="btn btn-primary boards-slideshow__open-deck"
                    @models={{array @model.board.id column.id}}
                    @route="boardsSlideshowDeck"
                  >
                    {{i18n "boards_slideshow.open_slideshow" column=column.title}}
                  </LinkTo>
                {{/if}}
                {{#if @model.canManage}}
                  <span aria-live="polite" class="boards-slideshow__status">
                    {{#if column.eligible}}
                      {{#if column.enabled}}
                        {{i18n "boards_slideshow.enabled"}}
                      {{else}}
                        {{i18n "boards_slideshow.disabled"}}
                      {{/if}}
                    {{else}}
                      {{i18n "boards_slideshow.priority_required"}}
                    {{/if}}
                  </span>
                  {{#if column.canToggle}}
                    <DButton
                      aria-disabled={{this.saving}}
                      class="btn-default boards-slideshow__toggle"
                      @action={{fn this.toggle column}}
                      @translatedLabel={{column.toggleLabel}}
                    />
                  {{/if}}
                {{/if}}
              </div>
            </li>
          {{/each}}
        </ul>
      {{else}}
        <p>{{i18n "boards_slideshow.no_columns"}}</p>
      {{/if}}
    </div>
  </template>
}
