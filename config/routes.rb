# frozen_string_literal: true

DiscourseBoardsSlideshow::Engine.routes.draw do
  get "/api/boards/:board_id" => "columns#index",
      :defaults => {
        format: :json,
      },
      :constraints => {
        board_id: /\d+/,
      }
  put "/api/boards/:board_id/columns/:column_id" => "columns#update",
      :defaults => {
        format: :json,
      },
      :constraints => {
        board_id: /\d+/,
        column_id: /\d+/,
      }

  get "/:board_id" => "pages#respond", :constraints => { board_id: /\d+/ }
  get "/:board_id/:column_id" => "pages#respond",
      :constraints => {
        board_id: /\d+/,
        column_id: /\d+/,
      }
end

Discourse::Application.routes.draw do
  mount ::DiscourseBoardsSlideshow::Engine, at: "/boards-slideshow"
end
