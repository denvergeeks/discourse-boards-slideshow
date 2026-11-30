import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import { LinkTo } from "@ember/routing";
import { service } from "@ember/service";
import { modifier } from "ember-modifier";
import PluginOutlet from "discourse/components/plugin-outlet";
import lazyHash from "discourse/helpers/lazy-hash";
import DButton from "discourse/ui-kit/d-button";
import { i18n } from "discourse-i18n";

export default class BoardsSlideshowDeck extends Component {
  @service modal;
  @service siteSettings;

  @tracked index = 0;
  @tracked playing = false;
  @tracked reducedMotion = false;

  bindDeck = modifier((element) => {
    const media = window.matchMedia("(prefers-reduced-motion: reduce)");
    const updateMotion = () => {
      this.reducedMotion = media.matches;
      if (media.matches) {
        this.stop();
      }
    };
    const stopWhenHidden = () => {
      if (document.hidden) {
        this.stop();
      }
    };

    updateMotion();
    element.addEventListener("keydown", this.handleKeydown);
    element.addEventListener("focusin", this.stop);
    media.addEventListener("change", updateMotion);
    document.addEventListener("visibilitychange", stopWhenHidden);

    return () => {
      element.removeEventListener("keydown", this.handleKeydown);
      element.removeEventListener("focusin", this.stop);
      media.removeEventListener("change", updateMotion);
      document.removeEventListener("visibilitychange", stopWhenHidden);
      this.#clearTimer();
    };
  });

  #timer;

  get slides() {
    return this.args.model.slides;
  }

  get slide() {
    return this.slides[this.index];
  }

  get multiSlide() {
    return this.slides.length > 1;
  }

  get canAutoplay() {
    return this.multiSlide && !this.reducedMotion;
  }

  get position() {
    return { current: this.index + 1, total: this.slides.length };
  }

  get positionLabel() {
    return i18n("boards_slideshow.position", this.position);
  }

  get announcement() {
    return i18n("boards_slideshow.announcement", {
      ...this.position,
      title: this.slide?.title,
    });
  }

  get liveMode() {
    return this.playing ? "off" : "polite";
  }

  get playbackLabel() {
    return this.playing ? "boards_slideshow.pause" : "boards_slideshow.play";
  }

  @action
  stop() {
    this.playing = false;
    this.#clearTimer();
  }

  @action
  togglePlayback() {
    if (this.playing) {
      this.stop();
    } else if (this.canAutoplay) {
      this.playing = true;
      this.#schedule();
    }
  }

  @action
  previous() {
    this.stop();
    this.#move(-1);
  }

  @action
  next() {
    this.stop();
    this.#move(1);
  }

  @action
  handleKeydown(event) {
    if (
      !this.multiSlide ||
      this.modal.activeModal ||
      event.defaultPrevented ||
      event.altKey ||
      event.ctrlKey ||
      event.metaKey ||
      event.shiftKey ||
      !["ArrowLeft", "ArrowRight"].includes(event.key)
    ) {
      return;
    }

    const rtl = window.getComputedStyle(event.currentTarget).direction === "rtl";
    event.preventDefault();
    if ((event.key === "ArrowRight") !== rtl) {
      this.next();
    } else {
      this.previous();
    }
  }

  #move(offset) {
    const length = this.slides.length;
    if (length > 1) {
      this.index = (this.index + offset + length) % length;
    }
  }

  #clearTimer() {
    window.clearTimeout(this.#timer);
  }

  #schedule() {
    this.#timer = window.setTimeout(() => {
      if (!this.playing || this.modal.activeModal || document.hidden) {
        this.stop();
        return;
      }
      this.#move(1);
      this.#schedule();
    }, this.siteSettings.boards_slideshow_autoplay_seconds * 1000);
  }

  <template>
    <div class="boards-slideshow">
      <LinkTo @model={{@model.board.id}} @route="boardsSlideshow">
        {{i18n "boards_slideshow.back_to_slideshows"}}
      </LinkTo>
      {{#if @model.column}}
        <h1>{{@model.column.title}}</h1>
      {{else}}
        <h1>{{i18n "boards_slideshow.launcher"}}</h1>
      {{/if}}

      {{#if @model.available}}
        {{#if this.slide}}
          <section
            aria-label={{@model.column.title}}
            aria-roledescription={{i18n "boards_slideshow.carousel"}}
            class="boards-slideshow__carousel"
            {{this.bindDeck}}
          >
            <div class="boards-slideshow__controls">
              {{#if this.canAutoplay}}
                <DButton
                  class="btn-default boards-slideshow__play"
                  @action={{this.togglePlayback}}
                  @label={{this.playbackLabel}}
                />
              {{/if}}
              {{#if this.multiSlide}}
                <DButton
                  class="btn-default boards-slideshow__previous"
                  @action={{this.previous}}
                  @label="boards_slideshow.previous"
                />
                <DButton
                  class="btn-default boards-slideshow__next"
                  @action={{this.next}}
                  @label="boards_slideshow.next"
                />
              {{/if}}
              <span class="boards-slideshow__position">{{this.positionLabel}}</span>
            </div>

            <div aria-atomic="true" aria-live={{this.liveMode}} class="sr-only">
              {{this.announcement}}
            </div>

            <article
              class="boards-slideshow__slide"
              {{on "mouseenter" this.stop}}
            >
              {{#if this.slide.imageUrl}}
                <img
                  alt=""
                  class="boards-slideshow__image"
                  src={{this.slide.imageUrl}}
                />
              {{/if}}
              <h2 class="boards-slideshow__slide-title">{{this.slide.title}}</h2>
              <div class="boards-slideshow__topic-actions">
                {{! Keep a native topic anchor for Don's optional link interceptor. }}
                <a
                  class="btn btn-primary boards-slideshow__open-topic"
                  href={{this.slide.url}}
                  {{on "click" this.stop}}
                >
                  {{i18n "boards_slideshow.open_topic"}}
                </a>
                <PluginOutlet
                  @name="boards-slideshow-topic-preview"
                  @outletArgs={{lazyHash topic=this.slide.topic}}
                />
              </div>
            </article>
          </section>
        {{else}}
          <p>{{i18n "boards_slideshow.no_topics"}}</p>
        {{/if}}
      {{else}}
        <p>{{i18n "boards_slideshow.not_available"}}</p>
      {{/if}}
    </div>
  </template>
}
