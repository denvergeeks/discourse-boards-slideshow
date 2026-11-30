# frozen_string_literal: true

RSpec.describe DiscourseBoardsSlideshow::ColumnsController do
  fab!(:owner, :user)
  fab!(:reader, :user)
  fab!(:outsider, :user)
  fab!(:read_group, :group)
  fab!(:board) { Fabricate(:boards_board, created_by: owner) }
  fab!(:priority) { Fabricate(:boards_column, board:, title: "Featured", position: 0) }
  fab!(:recency) do
    Fabricate(:boards_column, board:, title: "Recent", default_sort: :recency, position: 1)
  end

  let(:settings_url) { "/boards-slideshow/api/boards/#{board.id}.json" }
  let(:column_url) { "/boards-slideshow/api/boards/#{board.id}/columns/#{priority.id}.json" }
  let(:flags) { DiscourseBoardsSlideshow::SlideshowColumn }

  before do
    enable_current_plugin
    SiteSetting.boards_enabled = true
    read_group.add(reader)
    Fabricate(
      :access_control_list_with_groups,
      target: board,
      permission: "view",
      groups: [read_group],
    )
  end

  it "lets the owner enable and disable a Priority column idempotently" do
    sign_in(owner)

    2.times do
      put column_url, params: { enabled: true }
      expect(response.status).to eq(200)
      expect(response.parsed_body).to eq("column_id" => priority.id, "enabled" => true)
    end
    expect(flags.where(column: priority).count).to eq(1)

    2.times do
      put column_url, params: { enabled: false }
      expect(response.status).to eq(200)
      expect(response.parsed_body["enabled"]).to eq(false)
    end
    expect(flags.where(column: priority)).not_to exist
  end

  it "lists all columns for managers but only enabled Priority columns for readers" do
    flags.create!(column: priority)
    flags.create!(column: recency)
    sign_in(owner)

    get settings_url
    expect(response.status).to eq(200)
    expect(response.parsed_body).to include("can_manage" => true)
    expect(response.parsed_body["columns"]).to eq(
      [
        { "id" => priority.id, "title" => "Featured", "eligible" => true, "enabled" => true },
        { "id" => recency.id, "title" => "Recent", "eligible" => false, "enabled" => true },
      ],
    )

    sign_in(reader)
    get settings_url
    expect(response.status).to eq(200)
    expect(response.parsed_body).to include("can_manage" => false)
    expect(response.parsed_body["columns"].pluck("id")).to eq([priority.id])
  end

  it "lets a reader view settings but not set flags" do
    sign_in(reader)
    get settings_url
    expect(response.status).to eq(200)
    expect(response.parsed_body["columns"]).to eq([])

    put column_url, params: { enabled: true }
    expect(response.status).to eq(403)
    expect(flags.where(column: priority)).not_to exist
  end

  it "does not disclose private board data through either route" do
    sign_in(outsider)
    get settings_url
    expect(response.status).to eq(403)

    page_url = "/boards-slideshow/#{board.id}/#{priority.id}"
    get page_url, as: :json
    expect(response.status).to eq(403)

    get page_url
    expect(response.body).not_to include(board.name)
    expect(response.body).not_to include(priority.title)
  end

  it "does not accept a column belonging to another board" do
    foreign_column = Fabricate(:boards_column)
    sign_in(owner)
    put "/boards-slideshow/api/boards/#{board.id}/columns/#{foreign_column.id}.json",
        params: {
          enabled: true,
        }
    expect(response.status).to eq(404)
    expect(flags.where(column: foreign_column)).not_to exist
  end

  it "rejects a malformed boolean without changing the existing flag" do
    sign_in(owner)
    flags.create!(column: priority)

    put column_url, params: { enabled: [] }
    expect(response.status).to eq(400)
    expect(flags.where(column: priority)).to exist
  end

  it "rejects enabling Recency and allows clearing a flag after changing sort" do
    sign_in(owner)
    url = "/boards-slideshow/api/boards/#{board.id}/columns/#{recency.id}.json"

    put url, params: { enabled: true }
    expect(response.status).to eq(422)
    expect(flags.where(column: recency)).not_to exist

    flags.create!(column: recency)
    put url, params: { enabled: false }
    expect(response.status).to eq(200)
    expect(flags.where(column: recency)).not_to exist
  end

  it "cleans up flags even when a column is deleted without Rails callbacks" do
    flags.create!(column: priority)
    priority.delete
    expect(flags.where(column_id: priority.id)).not_to exist
  end

  it "is unavailable when either plugin is disabled" do
    sign_in(owner)
    SiteSetting.boards_slideshow_enabled = false
    get settings_url
    expect(response.status).to eq(404)

    SiteSetting.boards_slideshow_enabled = true
    SiteSetting.boards_enabled = false
    get settings_url
    expect(response.status).to eq(404)
  end
end
