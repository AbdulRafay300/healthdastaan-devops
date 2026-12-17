import { createServer } from "node:http";
import { createHmac } from "node:crypto";
import { signingKey, upstreamPort } from "./fixture-session.ts";

createServer((request, response) => {
  response.setHeader("Content-Type", "application/json");
  if (request.url === "/ready") return response.end("{}");
  const token = request.headers.authorization?.replace(/^Bearer /, "") ?? "";
  const [header, payload, signature] = token.split(".");
  const valid =
    signature &&
    createHmac("sha256", signingKey)
      .update(header + "." + payload)
      .digest("base64url") === signature;
  if (request.method === "GET" && request.url === "/v1/auth/me" && valid) {
    const { sub, role } = JSON.parse(Buffer.from(payload, "base64url").toString("utf8"));
    if (role === "practitioner" || role === "org_owner") {
      return response.end(
        JSON.stringify({
          id: sub,
          email: role + "@example.test",
          roles: [role],
          ...(role === "practitioner"
            ? { practitioner: { verificationStatus: "approved" } }
            : {}),
        })
      );
    }
  }
  response.statusCode = 404;
  response.end(JSON.stringify({ errorCode: "NOT_FOUND" }));
}).listen(upstreamPort, "127.0.0.1");
