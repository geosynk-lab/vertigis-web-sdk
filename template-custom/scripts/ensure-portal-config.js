#!/usr/bin/env node
// @ts-check
"use strict";

// Runs before "npm start" and "npm run build" (prestart, prebuild).
// src/auth/portalConfig.json is not committed (see .gitignore), but src/auth/index.ts imports it.
// If the file is missing (for example, in a fresh clone), copy it from portalConfig.example.json.
// The example has "enabled": false, so the build does not use development OAuth.

import fs from "node:fs";
import path from "node:path";

const authDir = path.join(process.cwd(), "src/auth");
const configPath = path.join(authDir, "portalConfig.json");
const examplePath = path.join(authDir, "portalConfig.example.json");

if (!fs.existsSync(configPath) && fs.existsSync(examplePath)) {
    fs.copyFileSync(examplePath, configPath);
    console.log("[INFO] Made src/auth/portalConfig.json from portalConfig.example.json.");
}
