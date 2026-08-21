"use strict";

const assert = require("node:assert/strict");
const { loadDemo } = require("./util");

(async () => {
  const { app, request } = loadDemo();
  const response = await request(app).get("/health").expect(200);
  assert.equal(
    response.headers["strict-transport-security"],
    "max-age=31536000; includeSubDomains; preload"
  );
  console.log("PASS: pinned Helmet default emits includeSubDomains");
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
