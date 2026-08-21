"use strict";

const assert = require("node:assert/strict");
const { loadDemo } = require("./util");

(async () => {
  const { app, request } = loadDemo();
  const response = await request(app).get("/health").expect(200);
  assert.equal(response.headers["strict-transport-security"], "max-age=86400; includeSubDomains");
  console.log("PASS: effective header has one-day max-age and no preload directive");
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
