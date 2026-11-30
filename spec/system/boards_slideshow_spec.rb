# frozen_string_literal: true

RSpec.describe "Boards slideshows", type: :system do
  fab!(:owner, :user)
  fab!(:reader, :user)
  fab!(:read_group, :group)
  fab!(:board) { Fabricate(:boards_board, created_by: owner) }
  fab!(:column) { Fabricate(:boards_column, board:, title: "Featured") }
  fab!(:first_topic) { Fabricate(:topic, title: "First in the priority deck") }
  fab!(:second_topic) { Fabricate(:topic, title: "Second in the priority deck") }
  fab!(:second_card) do
    Fabricate(:boards_topic_card, board:, column:, topic: second_topic, position: 20)
  end
  fab!(:first_card) do
    Fabricate(:boards_topic_card, board:, column:, topic: first_topic, position: 10)
  end
  fab!(:floater) { Fabricate(:boards_card, board:, column:, position: 15) }

  before do
    enable_current_plugin
    SiteSetting.boards_enabled = true
  end

  it "enables a deck from the board and presents topic cards in Priority order" do
    sign_in(owner)
    visit "/boards/#{board.slug}/#{board.id}"

    find(".boards-slideshow-launcher a").click
    find(".boards-slideshow__toggle").click
    find(".boards-slideshow__open-deck").click
    expect(page).to have_current_path("/boards-slideshow/#{board.id}/#{column.id}")
    expect(page).to have_css(".boards-slideshow__slide-title", text: first_topic.title)
    expect(page).to have_css(".boards-slideshow__position", text: "Slide 1 of 2")

    find(".boards-slideshow__next").click
    expect(page).to have_css(".boards-slideshow__slide-title", text: second_topic.title)
    find(".boards-slideshow__next").send_keys(:arrow_left)
    expect(page).to have_css(".boards-slideshow__slide-title", text: first_topic.title)

    find(".boards-slideshow__open-topic").click
    expect(page).to have_current_path("/t/#{first_topic.slug}/#{first_topic.id}")
    expect(page).to have_no_css(".boards-slideshow-launcher")
  end

  it "omits private topics for a reader of the board" do
    read_group.add(reader)
    Fabricate(
      :access_control_list_with_groups,
      target: board,
      permission: "view",
      groups: [read_group],
    )
    private_topic = Fabricate(:topic, category: Fabricate(:private_category, group: Fabricate(:group)))
    Fabricate(:boards_topic_card, board:, column:, topic: private_topic, position: 1)
    DiscourseBoardsSlideshow::SlideshowColumn.create!(column:)

    sign_in(reader)
    visit "/boards-slideshow/#{board.id}/#{column.id}"

    expect(page).to have_css(".boards-slideshow__slide-title", text: first_topic.title)
    expect(page).to have_css(".boards-slideshow__position", text: "Slide 1 of 2")
    expect(page).to have_no_text(private_topic.title)
  end
end
