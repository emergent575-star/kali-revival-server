const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization"
};

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...cors, "Content-Type": "application/json; charset=utf-8" }
  });
}

function base64url(bytes) {
  let binary = "";
  for (const byte of new Uint8Array(bytes)) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

function decodeBase64url(value) {
  const base64 = value.replace(/-/g, "+").replace(/_/g, "/");
  return atob(base64 + "=".repeat((4 - base64.length % 4) % 4));
}

async function hmacKey(secret) {
  return crypto.subtle.importKey(
    "raw",
    new TextEncoder().encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign", "verify"]
  );
}

async function makeToken(payload, secret) {
  const encoded = base64url(new TextEncoder().encode(JSON.stringify(payload)));
  const key = await hmacKey(secret);
  const signature = await crypto.subtle.sign(
    "HMAC", key, new TextEncoder().encode(encoded)
  );
  return encoded + "." + base64url(signature);
}

async function readToken(token, secret) {
  const parts = token.split(".");
  if (parts.length !== 2) return null;
  const key = await hmacKey(secret);
  const valid = await crypto.subtle.verify(
    "HMAC",
    key,
    Uint8Array.from(decodeBase64url(parts[1]), c => c.charCodeAt(0)),
    new TextEncoder().encode(parts[0])
  );
  if (!valid) return null;
  const payload = JSON.parse(decodeBase64url(parts[0]));
  if (!payload || typeof payload.expires !== "number" || payload.expires < Date.now()) return null;
  return payload;
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: cors });
    }

    const url = new URL(request.url);

    if (request.method === "GET" && url.pathname === "/") {
      return json({
        server: "Kali Revival",
        status: "online",
        registrationEnabled: false
      });
    }

    if (request.method === "GET" && url.pathname === "/health") {
      return json({ ok: true });
    }

    if ((url.pathname === "/api/register" || url.pathname === "/api/signup") &&
        request.method === "POST") {
      return json({ success: false, message: "Account creation is disabled" }, 403);
    }

    if (url.pathname === "/api/login" && request.method === "POST") {
      if (!env.KALI_USERNAME || !env.KALI_PASSWORD || !env.AUTH_SECRET) {
        return json({ success: false, message: "Server secrets are not configured" }, 500);
      }

      let body;
      try {
        body = await request.json();
      } catch {
        return json({ success: false, message: "Invalid JSON" }, 400);
      }

      if (body.username !== env.KALI_USERNAME || body.password !== env.KALI_PASSWORD) {
        return json({ success: false, message: "Incorrect username or password" }, 403);
      }

      const token = await makeToken({
        username: env.KALI_USERNAME,
        expires: Date.now() + 24 * 60 * 60 * 1000
      }, env.AUTH_SECRET);

      return json({
        success: true,
        user: { id: 1, username: env.KALI_USERNAME },
        token
      });
    }

    if (url.pathname === "/api/me" && request.method === "GET") {
      if (!env.AUTH_SECRET) {
        return json({ success: false, message: "Server secrets are not configured" }, 500);
      }

      const authorization = request.headers.get("Authorization") || "";
      const token = authorization.startsWith("Bearer ") ? authorization.slice(7) : "";

      try {
        const payload = await readToken(token, env.AUTH_SECRET);
        if (!payload || payload.username !== env.KALI_USERNAME) {
          return json({ success: false, message: "Not logged in" }, 401);
        }
        return json({
          success: true,
          user: { id: 1, username: payload.username }
        });
      } catch {
        return json({ success: false, message: "Not logged in" }, 401);
      }
    }

    return json({ success: false, message: "Not found" }, 404);
  }
};
