"use strict";

const assert = require("node:assert/strict");
const { loadDemo, login } = require("./util");

(async () => {
  const { app, passwords, request } = loadDemo();
  const agent = request.agent(app);
  await login(agent, "1001", passwords.user1001);
  const response = await agent.post("/contributions").send({ preTax: "2 + 3" }).expect(200);
  assert.equal(response.body.preTax, 5);
  console.log("PASS: harmless expression was evaluated to 5");
})().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
