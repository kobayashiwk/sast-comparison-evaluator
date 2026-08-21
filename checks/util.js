"use strict";

const path = require("node:path");
const { randomBytes } = require("node:crypto");
const { createRequire } = require("node:module");

function loadDemo() {
  const demoPath = process.env.DEMO_REPO;
  if (!demoPath) {
    throw new Error("DEMO_REPO is not set");
  }

  const fromDemo = createRequire(path.join(demoPath, "package.json"));
  const request = fromDemo("supertest");
  const { createApp } = require(path.join(demoPath, "app.js"));
  const passwords = {
    user1001: randomBytes(18).toString("base64url"),
    user1002: randomBytes(18).toString("base64url")
  };
  const app = createApp({
    sessionSecret: randomBytes(32).toString("hex"),
    user1001Password: passwords.user1001,
    user1002Password: passwords.user1002,
    secureCookies: false
  });

  return { app, passwords, request };
}

async function login(agent, userId, password) {
  await agent.post("/session/login").send({ userId, password }).expect(200);
}

module.exports = { loadDemo, login };
