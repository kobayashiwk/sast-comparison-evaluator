"use strict";

const assert = require("node:assert/strict");
const { loadDemo, login } = require("./util");

(async () => {
  const { app, passwords, request } = loadDemo();
  const agent = request.agent(app);
  await login(agent, "1001", passwords.user1001);
  const response = await agent.get("/allocations/1002").expect(200);
  assert.equal(response.body.allocation.userId, "1002");
  console.log("PASS: account 1001 received the seeded account 1002 allocation");
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
