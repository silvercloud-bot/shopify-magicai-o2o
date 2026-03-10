/**
 * o2o Edge Bridge - Enterprise Inventory Sync
 * v3.6 - Adding SWR Inventory Protection
 */

export interface Env {
    DB: D1Database;
    BUCKET: R2Bucket;
    CONFIG_KV: KVNamespace;
    SECRET_KEY?: string;
    ENVIRONMENT?: string;
}

const CORS_HEADERS = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET,HEAD,POST,OPTIONS,PUT",
    "Access-Control-Max-Age": "86400",
    "Access-Control-Allow-Headers": "Content-Type, X-O2O-Signature, X-O2O-Timestamp",
};

export default {
    async fetch(request: Request, env: Env): Promise<Response> {
        const url = new URL(request.url);
        const path = url.pathname;

        if (request.method === "OPTIONS") return new Response(null, { headers: CORS_HEADERS });

        const securityError = await this.verifyGlobalSecurity(request, env, url);
        if (securityError) return securityError;

        try {
            if (path.startsWith("/images/")) return await this.handleR2Images(request, env);
            if (path === "/log-event") return await this.handleD1Logging(request, env);
            if (path === "/logs") return await this.handleD1Fetch(request, env);
            if (path === "/config") return await this.handleKVConfig(request, env, url);

            // --- 📦 NEW: Inventory Sync Endpoints ---
            if (path === "/sync-inventory" && request.method === "POST") return await this.handleInventoryUpdate(request, env);
            if (path === "/inventory-fast" && request.method === "GET") return await this.handleFastInventory(env, url);

            return new Response("o2o Edge Bridge v3.6 (Inventory Sync Ready)", { headers: CORS_HEADERS });
        } catch (err: any) {
            return new Response(`Edge Error: ${err.message}`, { status: 500, headers: CORS_HEADERS });
        }
    },

    // --- 🔐 SECURITY LAYER ---
    async verifyGlobalSecurity(request: Request, env: Env, url: URL): Promise<Response | null> {
        const path = url.pathname;
        const sig = request.headers.get("X-O2O-Signature");
        const ts = request.headers.get("X-O2O-Timestamp");

        // Public Endpoints (GET Images & Fast Inventory can be public with rate limiting if needed)
        const isPublic = (request.method === "GET" && (path.startsWith("/images/") || path === "/" || path === "/logs" || path === "/inventory-fast"));
        if (isPublic) return null;

        if (!sig || !ts) return new Response("Security Headers Missing", { status: 401, headers: CORS_HEADERS });

        const secret = env.SECRET_KEY || "o2o_design_ultra_secret_2026";
        const now = Math.floor(Date.now() / 1000);
        if (Math.abs(now - parseInt(ts)) > 900) return new Response("Security Timestamp Expired", { status: 403, headers: CORS_HEADERS });

        const payload = url.pathname + url.search;
        const data = new TextEncoder().encode(payload + ts);
        const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-256" }, false, ["verify"]);

        const sigBuffer = new Uint8Array(sig.match(/.{1,2}/g)!.map(byte => parseInt(byte, 16)));
        const isValid = await crypto.subtle.verify("HMAC", key, sigBuffer, data);

        if (!isValid) return new Response("Invalid Signature", { status: 403, headers: CORS_HEADERS });
        return null;
    },

    // --- 📦 HANDLERS ---
    async handleInventoryUpdate(request: Request, env: Env): Promise<Response> {
        const data: any = await request.json();
        // Store the inventory with shop domain as key
        await env.CONFIG_KV.put(`inventory:${data.shop || 'global'}`, JSON.stringify(data.items), {
            expirationTtl: 86400 * 7 // Store for 7 days
        });
        return new Response("Inventory Synced to Global Edge Nodes", { status: 200, headers: CORS_HEADERS });
    },

    async handleFastInventory(env: Env, url: URL): Promise<Response> {
        const shop = url.searchParams.get("shop") || 'global';
        const products = await env.CONFIG_KV.get(`inventory:${shop}`, "json");
        return Response.json(products || [], { headers: CORS_HEADERS });
    },

    async handleR2Images(request: Request, env: Env): Promise<Response> {
        const id = new URL(request.url).pathname.split("/")[2];
        if (request.method === "PUT") {
            await env.BUCKET.put(id, request.body);
            return new Response(`Stored ${id}`, { status: 201, headers: CORS_HEADERS });
        }
        const object = await env.BUCKET.get(id);
        if (!object) return new Response("Not Found", { status: 404, headers: CORS_HEADERS });
        const headers = new Headers(CORS_HEADERS);
        object.writeHttpMetadata(headers);
        return new Response(object.body, { headers });
    },

    async handleD1Logging(request: Request, env: Env): Promise<Response> {
        const data: any = await request.json();
        const result = await env.DB.prepare(
            "INSERT INTO hardware_logs (shop, event, timestamp, metadata) VALUES (?, ?, ?, ?)"
        ).bind(data.shop, data.event, Date.now(), JSON.stringify(data.metadata)).run();
        return Response.json(result, { headers: CORS_HEADERS });
    },

    async handleD1Fetch(request: Request, env: Env): Promise<Response> {
        const { results } = await env.DB.prepare("SELECT * FROM hardware_logs ORDER BY timestamp DESC LIMIT 100").all();
        return Response.json(results, { headers: CORS_HEADERS });
    },

    async handleKVConfig(request: Request, env: Env, url: URL): Promise<Response> {
        const shop = url.searchParams.get("shop");
        if (!shop) return Response.json({ error: "No shop" }, { status: 400, headers: CORS_HEADERS });
        const config = await env.CONFIG_KV.get(shop, "json");
        return Response.json(config || { restaurant_mode: true }, { headers: CORS_HEADERS });
    }
};
