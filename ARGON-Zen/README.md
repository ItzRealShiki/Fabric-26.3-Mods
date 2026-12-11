# ARGON — Zen-based browser rebuild

ARGON is being rebuilt from the **actual Zen Browser source**, not from a Qt imitation.
The aim is to retain Zen's real browser chrome, spacing, tab rail, sidebar, workspaces,
menus, animations, settings pages and first-run experience. Only ARGON's product identity
and release channel should differ.

## Upstream snapshot

- Repository: https://github.com/zen-browser/desktop
- Branch: `dev`
- Pinned commit: `137e73850fc14c6e559bf0a9cfa29a1fd3c6a763`
- Snapshot date: 2026-12-10
- Upstream license: Mozilla Public License 2.0

The pinned commit makes the source reproducible. It can be advanced deliberately after
checking upstream changes; it is not silently tracking a moving branch during a build.

## Features retained from Zen

- The original Zen browser interface and browser engine.
- Zen's sidebar, vertical tabs, workspaces, tab groups and split view.
- Zen's original settings and customization flows.
- Zen's original first-run welcome flow.
- The existing first-run ad-blocker choice. The upstream welcome code identifies
  uBlock Origin by its add-on ID and defaults the "block ads" choice to enabled.
- Firefox's built-in privacy and tracking-protection capabilities.

The welcome flow is intentionally not rewritten here: preserving the upstream file keeps
its appearance, behavior and translations in sync with Zen.

The first bootstrap changes the product name and executable identity only. Zen's upstream
logo/icon assets are not replaced yet; original ARGON artwork must be added before a
public ARGON-branded release. This does not require changing the Zen interface itself.

## Prepare on Windows

From this repository, run:

```cmd
ARGON-Zen\Build-ARGON-Zen.cmd
```

This clones the pinned Zen source into `%USERPROFILE%\ARGON-Zen\desktop`, then changes
only the Surfer product metadata to ARGON. The source's MPL license and notices remain
with the upstream code.

To attempt a local source build after preparation:

```cmd
ARGON-Zen\Build-ARGON-Zen.cmd -Build
```

A full Firefox/Zen build is a substantial native build, not a small Qt app build. It
downloads/builds the Gecko engine and needs the toolchain and disk space required by
Mozilla's build system. The optional build path is provided for local testing; it has
not been validated as a complete Windows release build yet.

## Cost policy

The project must remain free to build and use: no paid CI runners, paid build services,
subscription SDKs, telemetry backends or paid APIs. The full browser can be built locally
without paying for hosted build machines. Standard GitHub public-repository features can
be used where they remain within GitHub's free offering.

## Important status

This branch is the isolated rebuild scaffold and pinned-source bootstrap. It is **not**
a completed ARGON installer and no successful ARGON-Zen build is claimed yet. The older
Qt prototype under `ARGON-Temp` is left untouched for reference and rollback.

## Licensing

Zen's upstream source is MPL-2.0. Modified MPL-covered files must keep their license
notices and source availability obligations. Third-party code and assets keep their own
licenses. ARGON must not remove upstream credits or present Zen's work as wholly original.
