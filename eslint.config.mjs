import js from "@eslint/js";
import { defineConfig } from "eslint/config";

export default defineConfig({
  files: ["static/js/**/*.js", "tests/frontend/**/*.mjs", "eslint.config.mjs"],
  extends: [js.configs.recommended],
});
