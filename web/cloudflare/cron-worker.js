export default {
  async scheduled(event, env, ctx) {
    const url = env.API_ORIGIN + "/api/segments/refresh";
    ctx.waitUntil(fetch(url, { method: "POST" }));
  }
};
