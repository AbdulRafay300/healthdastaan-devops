import { createHmac } from "node:crypto";

export const upstreamPort = 3201;
export const upstreamUrl = `http://127.0.0.1:${upstreamPort}`;
export const signingKey = "local-playwright-fixture-only";

export function createFixtureToken(role: "practitioner" | "org_owner") {
  const encode = (data: object) =>
    Buffer.from(JSON.stringify(data)).toString("base64url");
  const header = encode({ alg: "HS256", typ: "JWT" });
  const payload = encode({
    sub: "synthetic-" + role,
    role,
    exp: Math.floor(Date.now() / 1000) + 300,
  });
  const content = header + "." + payload;
  return (
    content + "." + createHmac("sha256", signingKey).update(content).digest("base64url")
  );
}
