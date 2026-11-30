import { ajax } from "discourse/lib/ajax";
import getURL from "discourse/lib/get-url";

export async function loadSlideshowSettings(boardId) {
  const { board, columns, can_manage: canManage } = await ajax(
    `/boards-slideshow/api/boards/${boardId}.json`
  );
  return { board, columns, canManage };
}

export function setSlideshowEnabled(boardId, columnId, enabled) {
  return ajax(
    `/boards-slideshow/api/boards/${boardId}/columns/${columnId}.json`,
    { type: "PUT", data: { enabled } }
  );
}

export function buildSlides(column, showThumbnails) {
  // The Boards API has already ACL-filtered and Priority-sorted these cards.
  // Copy the sequence once; never subscribe the deck to ongoing board edits.
  if (column?.default_sort !== "priority") {
    return [];
  }

  return (column.cards ?? [])
    .filter((card) => card.card_type === "topic" && card.topic?.id)
    .map(({ topic }) => ({
      topic,
      title: topic.unicode_title || topic.title,
      url: getURL(`/t/${encodeURIComponent(topic.slug || "-")}/${topic.id}`),
      imageUrl: showThumbnails ? topic.image_url : null,
    }));
}
