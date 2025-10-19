import http from "http";
import PG from "pg";

const { DB_USER, DB_PASSWORD, DB_HOST, DB_PORT, DB_NAME, PORT } = process.env;

const pool = new PG.Pool({
  user: DB_USER,
  password: DB_PASSWORD,
  host: DB_HOST,
  port: Number(DB_PORT),
  database: DB_NAME,
});

const port = Number(PORT) || 3000;

http.createServer(async (req, res) => {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");

  if (req.method === "OPTIONS") {
    res.writeHead(204);
    res.end();
    return;
  }

  console.log(`Request: ${req.url}`);

  if (req.url === "/api") {
    res.writeHead(200, { "Content-Type": "application/json" });

    try {
      const result = await pool.query("SELECT * FROM users LIMIT 1");
      const user = result.rows[0];

      const data = {
        database: true,
        userAdmin: user?.role === "admin",
      };

      res.end(JSON.stringify(data));
    } catch (err) {
      console.error("Database query failed:", err);
      res.writeHead(500, { "Content-Type": "application/json" });
      res.end(JSON.stringify({ error: "Database query failed" }));
    }

  } else if (req.url === "/healthz") {
    res.writeHead(200, { "Content-Type": "text/plain" });
    res.end("OK");

  } else {
    res.writeHead(404, { "Content-Type": "text/plain" });
    res.end("Not Found");
  }
}).listen(port, () => {
  console.log(`Database connected.`);
  console.log(`Server running on port ${port}`);
});
