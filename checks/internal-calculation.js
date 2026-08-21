"use strict";

const assert = require("node:assert/strict");
const { loadDemo } = require("./util");

(async () => {
  const { app, request } = loadDemo();
  const response = await request(app).get("/health/calculation").expect(200);
  assert.equal(response.body.result, 2);
  console.log("PASS: fixed internal calculation returned 2");
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
