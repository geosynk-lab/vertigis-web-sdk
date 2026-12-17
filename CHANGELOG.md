# Changelog

## [Unreleased]

### Added

-   Add `./start.sh remote` (`start.bat remote` on Windows) and `npm run start:remote` to new projects. This mode pulls
    the branch from `origin`, then fetches it again each 5 seconds while the server runs. It fast-forwards only. It does
    not change local commits or uncommitted changes.
-   Add `./build.sh upload-gc [public-url] [name]` (`build.bat upload-gc [public-url] [name]` on Windows) to new
    projects. This command builds the project, then uploads `build/<name>.js` to Google Cloud Storage with `gcloud`. Then
    it shows the public URL of the library.
-   Add `project.config` to new projects. This file contains the values that `build.sh`, `start.sh`, and
    `npm run auth:portal` use, with a comment for each value. Examples: the build name, the upload URL, the remote
    branch, and the portal URL and client ID. A command-line argument overrides the value in the file.

### Fixed

-   Set `@vertigis/web-sdk` to `~3.1.8` in new projects. Before, it was `latest`. Version 3.2.0 cannot find
    `@vertigis/react-ui`, so `npm run build` failed.
-   Make `npm install` keep `node_modules/.bin/vertigis-web-sdk` in new projects. Before, `create` added the link
    `@geosynk/vertigis-web-sdk` to `@vertigis/web-sdk`. The next `npm install` removed this link as extraneous, and it
    also removed the shared `vertigis-web-sdk` bin. Then `npm run build` failed with `vertigis-web-sdk: not found`.
-   Make the `.gitignore` of new projects ignore `certs/*.pem`, `certs/*.key`, `certs/*.pfx`, `certs/*.crt`, `.env*`,
    `src/auth/portalConfig.json`, and `.tgrep/`. Before, `git add -A` added the private key `certs/key.pem`.
-   Add `src/auth/portalConfig.example.json` and `scripts/ensure-portal-config.js` to new projects. Before `npm start`
    and `npm run build`, the script makes `src/auth/portalConfig.json` from the example if it is missing. Thus a fresh
    clone builds, although `portalConfig.json` is not committed.
-   Make the dev server of new projects use `certs/cert.pem` and `certs/key.pem`. Before, `webpack-dev-server` made its
    own certificate for `localhost` only, so `https://localtest.me:3001` showed `NET::ERR_CERT_COMMON_NAME_INVALID`. To
    remove the browser warning, add `certs/cert.pem` to the trusted root certificates of the OS once. On Windows:
    `certutil -addstore -user Root certs\cert.pem`.
-   Make `certs/generate-cert.bat` of new projects show a warning when `openssl` fails. Before, it could show
    "[SUCCESS]". It also makes the certificate again when `key.pem` is missing.

### Changed

-   Make `start.sh` and `start.bat` of new projects use the `PORT` environment variable. If that port is taken, they
    stop with an error. Without `PORT`, they use 3001, or the first free port from 3000 up. Before, they stopped all
    processes on ports 3000 and 3001. Now several projects can run side by side. `npm start` also uses `PORT`.
-   Make the production gate in `build.sh`, `build.bat`, and `Dockerfile.build` of new projects also look for
    `oauth_callback` in `build/main.js`. Before, it looked only for `localtest.me`.
-   In `src/tokens/ui.ts` of new projects, set `UI_TOKENS.control.buttonForeground` to `--emphasizedButtonForeground`,
    the partner of `--emphasizedButtonBackground`. Before, it was `--buttonForeground`, which belongs to a different pair.
-   Remove `UI_TOKENS.accent.contrastText` from new projects. No host token is paired with `--primaryAccent`, so text on
    an accent fill can be unreadable in brand themes (for example black on black). For a selected state, use
    `UI_TOKENS.control.itemSelected` with the inherited text and an accent border.
-   Add `CustomWidget.css` and `CustomWidgetErrorBoundary.css` to new projects. Each component view has a co-located
    CSS file, as the `vertigis-web-sdk-skill` validator rule `COMPONENT_CSS_PAIR` requires.
-   Add three rules to the `AGENTS.md` of new projects: no text on a `--primaryAccent` fill, dev OAuth isolation in
    production builds, and host command interception with `{ targetInactive: true }` and `context.next(args)`.

### Fixed

-   Fix `start.bat remote`, which did not stop the sync window when the dev server stopped

## [3.1.1] - 2026-10-15

### Changed

-   Update TypeScript in new projects to `^6.0.3`

## [3.1.0] - 2026-08-24

### Added

-   Add a banner comment with the library ID and the versions of Web, the Web SDK, and `@vertigis/sdk-library` to the
    built library
-   Set `allowScripts` to false for `@mui/x-telemetry` and `@vaadin/vaadin-usage-statistics` in new projects

### Removed

-   Remove `baseUrl` from the `tsconfig.json` of new projects

## [3.0.3] - 2026-07-13

### Fixed

-   Fix the sample project for Web 5.42 (the sample does not compile with earlier versions of Web)

## [3.0.2] - 2026-04-16

### Fixed

-   Exclude `react` and `react-dom` subpath imports, such as `react/jsx-runtime`, from the bundle again (regression in
    2.0.0)
-   Fix a type error in the sample project

## [3.0.1] - 2026-02-03

### Fixed

-   Include `@arcgis` packages other than `@arcgis/core` in the bundle again (regression in 2.0.0)

## [3.0.0] - 2026-01-20

### Changed

-   **Breaking:** Change the default host of `start` from `0.0.0.0` to `localhost`
-   Update TypeScript in new projects to `^5.4.0`
-   Change the Prettier print width of new projects from 100 to 120

### Added

-   Add the `--host`, `--port`, `--allowed-hosts`, `--type`, `--key`, `--cert`, and `--ca` arguments to `start`

### Removed

-   Remove the `upgrade` script from new projects (use `npx @vertigis/web-sdk@latest upgrade` instead)

## [2.0.2] - 2025-12-09

### Fixed

-   Use the `devServer` settings from the `webpack.config.js` of the project in `start`

## [2.0.1] - 2025-07-23

### Added

-   Add a `lint` script to new projects

## [2.0.0] - 2025-07-15

_To use this release with an existing project, run `npx @vertigis/web-sdk@latest upgrade` in the project folder._

### Changed

-   **Breaking:** Update ESLint from 8 to 9 and use an `eslint.config.js` flat configuration instead of `.eslintrc.js`
-   **Breaking:** Change new projects to ES modules (`"type": "module"`)
-   Make `upgrade` add `eslint.config.js` and set `"type": "module"` in existing projects
-   Make `create` initialize git with a `main` branch
-   Update TypeScript in new projects to 5.3 and Prettier to 3.5
-   Update `postcss-preset-env` from 9 to 10

### Added

-   Add support for a `webpack.config.js` file in the project folder to customize the webpack configuration
-   Add a `webpack.config.js` file to new projects

[3.1.1]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v3.1.1
[3.1.0]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v3.1.0
[3.0.3]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v3.0.3
[3.0.2]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v3.0.2
[3.0.1]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v3.0.1
[3.0.0]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v3.0.0
[2.0.2]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v2.0.2
[2.0.1]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v2.0.1
[2.0.0]: https://github.com/vertigis/vertigis-web-sdk/releases/tag/v2.0.0
