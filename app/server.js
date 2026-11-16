const http = require("node:http");
const os = require("node:os");

const PORT = Number(process.env.PORT || 3000);
const VERSION = process.env.APP_VERSION || "dev";
const FAIL_RATE = Number(process.env.FAIL_RATE || 0); // 0 to 1
const DELAY_MS = Number(process.env.DELAY_MS || 0);

// One JSON object per line on stdout. Logs Insights can query these fields directly.
function log(level, msg, extra = {}) {
  console.log(JSON.stringify({ time: new Date().toISOString(), level, msg, version: VERSION, ...extra }));
}

function send(res, status, body) {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(body));
}

const server = http.createServer((req, res) => {
  const start = Date.now();
  res.on("finish", () => {
    if (req.url === "/health") return; // a check every 10 s would drown the logs
    log("info", "request", { method: req.method, path: req.url, status: res.statusCode, ms: Date.now() - start });
  });

  // Never affected by FAIL_RATE or DELAY_MS
  if (req.url === "/health") return send(res, 200, { status: "ok" });
  if (req.url === "/version") return send(res, 200, { version: VERSION, host: os.hostname() });

  if (req.url === "/") {
    return setTimeout(() => {
      if (Math.random() < FAIL_RATE) return send(res, 500, { error: "injected failure", version: VERSION });
      send(res, 200, { message: "hello from blue-green-app", version: VERSION });
    }, DELAY_MS);
  }

  send(res, 404, { error: "not found" });
});

server.listen(PORT, () => log("info", "listening", { port: PORT, failRate: FAIL_RATE, delayMs: DELAY_MS }));

// Graceful shutdown: stop accepting connections, let in-flight requests finish, exit 0
function shutdown(signal) {
  log("info", "shutdown started", { signal });
  server.close(() => {
    log("info", "shutdown complete");
    process.exit(0);
  });
  setTimeout(() => process.exit(1), 10_000).unref(); // safety net if a connection never drains
}

process.on("SIGTERM", () => shutdown("SIGTERM"));
process.on("SIGINT", () => shutdown("SIGINT"));