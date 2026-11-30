import { module, test } from "qunit";
import { buildSlides } from "discourse/plugins/discourse-boards-slideshow/discourse/lib/slideshow-data";

module("Unit | Boards slideshow | deck data", function () {
  test("preserves the Board API's topic sequence, without floats or hidden cards", function (assert) {
    const column = {
      default_sort: "priority",
      cards: [
        {
          card_type: "topic",
          topic: { id: 82, slug: "first", title: "First", image_url: "/first.png" },
        },
        { card_type: "floater", title: "Notes" },
        { card_type: "topic", topic_id: 91 },
        {
          card_type: "topic",
          topic: { id: 14, slug: "last", title: "Last" },
        },
      ],
    };

    const slides = buildSlides(column, true);
    column.cards.reverse();

    assert.deepEqual(slides.map(({ topic }) => topic.id), [82, 14]);
    assert.true(slides[0].url.endsWith("/t/first/82"));
    assert.strictEqual(slides[0].imageUrl, "/first.png");
    assert.strictEqual(buildSlides(column, false)[1].imageUrl, null);
  });

  test("does not construct a slideshow for a Recency column", function (assert) {
    assert.deepEqual(buildSlides({ default_sort: "recency" }, true), []);
  });
});
