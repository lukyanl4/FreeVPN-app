import * as esbuild from "esbuild";
import { polyfillNode } from "esbuild-plugin-polyfill-node";
await esbuild.build({ entryPoints: ["src/app.js"], bundle: true, outfile: "assets/app.js", format: "iife", platform: "browser", target: "chrome80", minify: true,
  define: { global: "globalThis" }, plugins: [{ name: "gramjs-crypto", setup(b) { b.onResolve({ filter: /^crypto$/ }, () => ({ path: process.cwd() + "/node_modules/telegram/crypto/crypto.js" })); } }, polyfillNode({ polyfills: { fs: "empty", net: "empty" } })], logLevel: "warning" });
