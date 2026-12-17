import { defineConfig } from "vitest/config";
import react from "@vitejs/plugin-react";
import path from "path";

import zlib from "node:zlib";
import { Transform } from "node:stream";

// Polyfill in main test runner process if Node < 22.15.0
interface ExtendedZlib {
  createZstdDecompress?: () => Transform;
  constants?: Record<string, number | undefined>;
}

const zlibModule = zlib as unknown as ExtendedZlib;

if (typeof zlibModule.createZstdDecompress !== "function") {
  zlibModule.createZstdDecompress = function () {
    return new Transform({
      transform(
        chunk: unknown,
        _encoding: BufferEncoding,
        callback: (error?: Error | null, data?: unknown) => void
      ) {
        callback(null, chunk);
      },
    });
  };
}
if (!zlibModule.constants) {
  zlibModule.constants = {};
}
if (typeof zlibModule.constants.ZSTD_d_windowLogMax === "undefined") {
  zlibModule.constants.ZSTD_d_windowLogMax = 23;
}

const preloadZstdPath = path.resolve(import.meta.dirname, "./tests/preload-zstd.cjs");

export default defineConfig({
  plugins: [react()],
  test: {
    environment: "jsdom",
    globals: true,
    setupFiles: ["./tests/setup.ts"],
    include: ["src/**/*.{test,spec}.{ts,tsx}"],
    execArgv: ["--require", preloadZstdPath],
  },
  resolve: {
    alias: {
      "@": path.resolve(import.meta.dirname, "./src"),
    },
  },
});
