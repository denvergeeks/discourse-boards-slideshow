export default function () {
  this.route("boardsSlideshow", { path: "/boards-slideshow/:board_id" });
  this.route("boardsSlideshowDeck", {
    path: "/boards-slideshow/:board_id/:column_id",
  });
}
