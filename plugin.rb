# frozen_string_literal: true

# name: discourse-boards-slideshow
# about: Present topic cards in the Priority order of a Discourse Boards column.
# version: 0.1.0
# authors: denvergeeks
# url: https://github.com/denvergeeks/discourse-boards-slideshow
# required_version: 2026.11.0-latest

enabled_site_setting :boards_slideshow_enabled

register_asset "stylesheets/boards-slideshow.scss"

module ::DiscourseBoardsSlideshow
  PLUGIN_NAME = "discourse-boards-slideshow"
end

require_relative "lib/discourse_boards_slideshow/engine"
