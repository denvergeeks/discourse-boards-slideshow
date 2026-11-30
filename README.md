# Discourse Boards Slideshow

Present the visible topic cards from a Priority-sorted column in Discourse Boards. A board manager can enable the slideshow separately for each column. The plugin does not change Board cards, drag-and-drop, or Board shortcuts.

## What viewers see

1. Open a board and choose **Slideshows**.
2. Open an enabled column. The deck takes a snapshot of the column's current Priority order, excluding standalone cards and topics the viewer cannot discover.
3. Use **Previous slide** and **Next slide**, or the left and right arrow keys while focused inside the deck. Autoplay is optional, starts off, and is unavailable when reduced motion is requested. Reopen or reload the deck to pick up Board changes.

A manager sees an enable/disable control on the Slideshows page. A column switched to Recency is unavailable until it returns to Priority. Managers can clear its saved flag in the meantime.

## Install on self-hosted Discourse

- **Compatibility baseline:** [Discourse v2026.11.0-latest](https://github.com/discourse/discourse/tree/v2026.11.0-latest) and its bundled [Boards plugin](https://meta.discourse.org/t/discourse-boards/411414). Keep Boards enabled.
- **Private repository:** Grant the build environment read-only GitHub access to this repository before rebuilding. Use a deploy key or your existing private-plugin setup. Do not put a GitHub access token in `app.yml` or commit it to any repository.
- **discourse_docker:** In `containers/app.yml`, add a clone command to the existing `after_code` plugin-install hook, with its working directory set to `$home/plugins`. Use the protocol your private checkout is configured for, for example:

  ```sh
  git clone git@github.com:denvergeeks/discourse-boards-slideshow.git
  ```

  Rebuild your staging container first with `./launcher rebuild app`. See the [official plugin installation guide](https://meta.discourse.org/t/install-plugins-on-a-self-hosted-site/19157) for the hook structure. For predictable production rebuilds, pin the plugin to a reviewed commit in your deployment configuration.
- **Enable:** Set `boards_slideshow_enabled` in Discourse site settings. Optionally adjust `boards_slideshow_autoplay_seconds` (8 seconds by default).

## Use Don's Topic Preview Modal

Install [Topic Preview Modal](https://meta.discourse.org/t/topic-preview-modal/409712) in the active theme. The plugin does not import, copy, or patch the theme component.

| Integration | Theme settings | Behavior |
|---|---|---|
| Existing link interception | `open_all_topic_links = true` | On a root-path site, **Open topic** opens Don's modal when the theme is active on that device. This setting also affects eligible links elsewhere on the site. |
| Explicit slide preview button | `trigger_style = button`, `plugin_outlet = boards-slideshow-topic-preview` | Don's expand trigger appears beside the slide's link, unless the topic category is excluded by the theme. This also works for subfolder sites where the reviewed global link matcher does not account for the site prefix. Changing the single `plugin_outlet` setting moves Don's button from its former outlet. |
| No modal integration | No theme settings required | **Open topic** navigates to the topic normally. |

The deck and the preview are separate: opening a preview does not leave the deck, and closing it returns to the same slide. Advance from the deck after closing the preview. The plugin intentionally does not auto-open successive modals or add controls inside Don's modal, because the theme exposes no public API for doing that. Check this flow in the active desktop and mobile themes before rolling it out.

## Maintenance and testing

- **Launcher:** Uses Discourse's `above-main-container` outlet and the Boards route names. There is no Boards markup injection or `modifyClass` override.
- **Permissions and data:** The plugin checks Boards Guardian permissions for every request. It stores only enabled column IDs and reuses the Boards API for topic cards, rather than duplicating its visibility rules. The database foreign key points to the bundled plugin's historical `discourse_kanban_columns` table and removes flags when columns are deleted.
- **Upgrade checks:** Verify the Boards routes, payload, Guardian methods, and foreign key target after upgrading. The preview integrations were source-checked against [Don's component at `4469a23`](https://github.com/VaperinaDEV/discourse-topic-preview-modal/tree/4469a2330b5596293a334d6bb679debd6c16e35a). Check both paths again when updating that component.
- **Tests:** From a compatible Discourse checkout with the plugin in `plugins/discourse-boards-slideshow`, run:

  ```sh
  LOAD_PLUGINS=1 RAILS_ENV=test bin/rake db:migrate
  LOAD_PLUGINS=1 bin/rspec plugins/discourse-boards-slideshow/spec
  LOAD_PLUGINS=1 bin/rake 'plugin:qunit[discourse-boards-slideshow]'
  ```

  GitHub Actions uses the [Discourse plugin workflow](https://github.com/discourse/.github/blob/main/.github/workflows/discourse-plugin.yml) at the compatibility baseline. Request, browser, and frontend tests cover authorization, settings, eligibility, ordered navigation, and ordinary topic links. Test the actual third-party modal on staging, since automated tests do not install the theme.
