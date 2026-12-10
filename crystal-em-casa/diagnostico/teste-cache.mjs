// Teste do cache de instruções no OpenRouter (10/12/2026). Roda DENTRO do container da Crystal, com a chave que já
// está lá (nunca é impressa). 15 pedidos com texto fixo inventado, sem dado de cliente: cerca de US$ 0,02 e 1,5 min.
// Uso: ver o item 220 do CONTINUAR-EM-OUTRA-CONTA.md.
const K = process.env.OPENROUTER_API_KEY, B = (process.env.OPENROUTER_BASE_URL || "https://openrouter.ai/api/v1").replace(/\/$/, "");
if (!K) { console.log("sem chave neste container"); process.exit(1); }
const run = Math.random().toString(36).slice(2, 8);
const fixo = (v) => `Teste de cache ${run} ${v}. ` + Array.from({ length: 260 }, (_, n) => `Linha ${n}: este texto fixo existe apenas para medir o desconto de cache e nao tem dado de cliente.`).join("\n");
const variantes = {
  "1 como hoje       ": (p, t) => ({ messages: [{ role: "system", content: p + "\n\n" + t }] }),
  "2 com sessao fixa ": (p, t) => ({ session_id: "teste-" + run, messages: [{ role: "system", content: p + "\n\n" + t }] }),
  "3 marca + sessao  ": (p, t) => ({ session_id: "teste-" + run, prompt_cache_options: { mode: "explicit", ttl: "30m" }, messages: [{ role: "system", content: [{ type: "text", text: p, prompt_cache_breakpoint: { mode: "explicit" } }, { type: "text", text: t }] }] }),
  "4 marca sem sessao": (p, t) => ({ prompt_cache_options: { mode: "explicit", ttl: "30m" }, messages: [{ role: "system", content: [{ type: "text", text: p, prompt_cache_breakpoint: { mode: "explicit" } }, { type: "text", text: t }] }] }),
  "5 cache desligado ": (p, t) => ({ prompt_cache_options: { mode: "explicit" }, messages: [{ role: "system", content: p + "\n\n" + t }] }),
};
for (const [nome, monta] of Object.entries(variantes)) {
  const p = fixo(nome.trim());
  for (let i = 1; i <= 3; i++) {
    const c = monta(p, `Dados deste turno: ${i} ${Math.random()}`);
    c.messages.push({ role: "user", content: "Responda apenas: ok" });
    const corpo = { model: "openai/gpt-6-luna", max_tokens: 1500, reasoning: { effort: "minimal", exclude: true }, provider: { data_collection: "deny" }, usage: { include: true }, ...c };
    try {
      const r = await fetch(B + "/chat/completions", { method: "POST", headers: { authorization: "Bearer " + K, "content-type": "application/json", "x-title": "Crystal teste de cache" }, body: JSON.stringify(corpo) });
      const j = await r.json().catch(() => ({}));
      const u = j.usage || {}, d = u.prompt_tokens_details || {};
      if (!r.ok || j.error) console.log(`${nome} #${i} ERRO ${r.status} ${String(j.error?.message || "").slice(0, 120)}`);
      else console.log(`${nome} #${i} fornecedor=${j.provider} entrada=${u.prompt_tokens} lido=${d.cached_tokens ?? 0} gravado=${d.cache_write_tokens ?? "-"} custo=${Number(u.cost ?? 0).toFixed(6)}`);
    } catch (e) { console.log(`${nome} #${i} ERRO de rede ${e.name}`); }
    await new Promise((ok) => setTimeout(ok, 4000));
  }
}
