## Unreleased

## 0.1.2

- The kit code is now MIT licensed.

## 0.1.1

First public release.

- Nine widgets, drawn in full (`VedikaWidget`) or as compact text panels in your app's font (`CustomerWidget`).
- One theme map for accent, light and dark, radius and font, and two pickers your users can change it with.
- `CustomerDataProvider`: the free sandbox needs no key, and production calls go to your own server. The
  widgets then show no Vedika name in any state, loading and errors included.
- A value starting with `vk_live_` or `vk_ent_` is refused in `apiKey`. Keep that key on your server.
