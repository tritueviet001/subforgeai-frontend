# SubForgeAI Frontend

A browser-based workspace for creating subtitles, translating captions, generating voice-over audio, and rendering video exports. The interface and processing pipeline run in the browser; this repository includes the production frontend bundle and a small Node.js server for local hosting.

## Features

- Import video, audio, SRT, and VTT files.
- Transcribe media, edit subtitle segments, and translate captions.
- Generate voice-over audio and render video exports in the browser.
- Cache supported models locally for repeat and offline use.
- Configure subtitle appearance, translation providers, and voice settings.

## Requirements

- Node.js 18 or newer
- A modern browser. WebGPU support is recommended for local model features.

## Run locally

```bash
npm start
```

Open <http://localhost:4173> in your browser. To use a different port:

```bash
PORT=8080 npm start
```

The static site is served from `dist/`. Some model downloads and optional translation or voice services may require an internet connection and their own configuration in the app.

## Project layout

```text
.
├── dist/             # Production frontend, assets, model manifests, and fonts
├── package.json      # Node.js start command
└── server.mjs        # Dependency-free static file server
```

This checkout was provided as a production build. The original React source files and source maps were not included, so the frontend bundle in `dist/assets/` is retained as shipped rather than presented as reconstructed source.

## Notes

- Imported media is processed by the browser app. Review each provider's own privacy and data handling terms before configuring remote services.
- Generated test output under `dist/test-output/` is intentionally excluded from version control.

## License

No license file was included with the provided project. Add a license before granting permissions for reuse or redistribution.
