# SD PLAYER — public Cloudflare Worker edition

This source is published on a separate GitHub branch to avoid modifying the portfolio site's default branch. It deploys as a standalone Cloudflare Worker named `sd-player`.

## Features

Responsive media player for device-selected video, audio, and images; no uploads; playlist, previous/next, search, per-file removal, file drag-and-drop, optional folder picker, playback speed, browser fullscreen, local resume positions, light/dark theme, and offline application shell with a service worker.

## Deployment

The public Worker serves `/`, `/app.js`, `/app.css`, `/logo.webp`, `/manifest.webmanifest`, and `/sw.js`. Cloudflare provides TLS on its workers.dev host. User files are never uploaded by this app.

## Limitations

Browser native codecs only; MKV, AVI and some MOV videos may not play. This does not register as the system's default player or provide native VLC. Library entries are session-only, and playback positions are stored locally. Offline installation depends on browser and PWA rules. The embedded WebP logo is a reduced-resolution rendition of the uploaded original image. Recording studio, cloud sync, and comprehensive device testing are not included.
