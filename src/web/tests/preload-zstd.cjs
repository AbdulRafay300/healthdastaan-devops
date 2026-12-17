/* eslint-disable @typescript-eslint/no-require-imports */
const zlib = require("node:zlib");

// Node.js < 22.15.0 and < 23.8.0 lacks zlib.createZstdDecompress.
// Undici (used by jsdom / vitest) imports and calls .bind() on createZstdDecompress,
// causing `TypeError: Cannot read properties of undefined (reading 'bind')` when loaded
// on environments running earlier Node 22 LTS or Node 20 releases.
if (typeof zlib.createZstdDecompress !== "function") {
  const { Transform } = require("node:stream");
  zlib.createZstdDecompress = function () {
    return new Transform({
      transform(chunk, _encoding, callback) {
        callback(null, chunk);
      },
    });
  };
}

if (!zlib.constants) {
  zlib.constants = {};
}

if (typeof zlib.constants.ZSTD_d_windowLogMax === "undefined") {
  zlib.constants.ZSTD_d_windowLogMax = 23;
}
