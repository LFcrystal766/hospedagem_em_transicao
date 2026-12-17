#!/usr/bin/env bash
# Diagnóstico do áudio que não transcreve (17/12/2026). SÓ LEITURA: não muda nada no servidor.
# Roda na VPS como root. Não imprime segredo: da chave mostra só os 4 primeiros caracteres e o tamanho.
# O passo 5 manda UM áudio de 1 segundo (um apito, sem voz de ninguém) ao serviço de transcrição, com a chave que
# já está no container da API, e mostra só o código HTTP e os limites que o serviço informa. Custo: menos de 1 centavo.
set -u
API=crystal_app_app_api

echo "== 1. Versões no ar"
docker service ls --format '{{.Name}} {{.Image}}' | grep crystal_app_app_ | grep -v -e postgres -e redis

echo
echo "== 2. Configuração da transcrição no serviço da API (chave: só o começo e o tamanho)"
docker service inspect "$API" --format '{{range .Spec.TaskTemplate.ContainerSpec.Env}}{{println .}}{{end}}' |
  awk -F= '/^TRANSCRIPTION_/ { n=$1; v=substr($0, length(n)+2);
    if (n ~ /KEY/) printf "  %s = %s... (%d caracteres)\n", n, substr(v,1,4), length(v);
    else printf "  %s = %s\n", n, v; achou=1 }
    END { if (!achou) print "  NENHUMA variável TRANSCRIPTION_ no serviço (a imagem usa o padrão e, sem chave, não transcreve)" }'

echo
echo "== 3. Log da API, últimos 4 dias (hora UTC): avisos de transcrição por dia, tipo, código e status HTTP"
L=/tmp/.log-api-audio.txt
docker service logs --timestamps --since 96h "$API" > "$L" 2>&1
echo "  linhas de log lidas: $(wc -l < "$L")"
grep -F 'sem TRANSCRIPTION_API_KEY' "$L" | awk '{ print "  " substr($1,1,16) " SUBIU SEM CHAVE DE TRANSCRIÇÃO" }' | sort -u
awk '/transcri/ { d=substr($1,1,10); m=""; c=""; s="";
  if (match($0, /"msg":"[^"]*"/)) m=substr($0, RSTART+7, RLENGTH-8);
  if (match($0, /"code":"[^"]*"/)) c=substr($0, RSTART+8, RLENGTH-9);
  if (match($0, /"status":[^,}]*/)) s=substr($0, RSTART+9, RLENGTH-9);
  if (m != "") print d " | " m " | " c " | " s }' "$L" | sort | uniq -c | sed 's/^/  /'

echo
echo "== 4. Por hora (UTC), só as falhas do serviço, as últimas 24 horas que tiveram falha"
awk '/"transcrição: falhou"/ { s="";
  if (match($0, /"status":[^,}]*/)) s=substr($0, RSTART+9, RLENGTH-9);
  print substr($1,1,10) " " substr($1,12,2) "h status=" s }' "$L" | sort | uniq -c | tail -n 24 | sed 's/^/  /'
rm -f "$L"

echo "== 5. Teste direto do serviço de transcrição (1 s de apito, de dentro do container da API)"
C=$(docker ps -q -f "name=${API}\." | head -1)
if [ -z "$C" ]; then echo "  container da API não encontrado"; else
docker exec -i "$C" node --input-type=module <<'JS'
const url = process.env.TRANSCRIPTION_API_URL || "https://api.groq.com/openai/v1/audio/transcriptions";
const key = process.env.TRANSCRIPTION_API_KEY;
const modelo = process.env.TRANSCRIPTION_MODEL || "whisper-large-v3-turbo";
if (!key) { console.log("  SEM TRANSCRIPTION_API_KEY dentro do container: o app responde 'não entendi o áudio' a todo áudio"); process.exit(0); }
const taxa = 16000, n = taxa, b = Buffer.alloc(44 + n * 2);
b.write("RIFF", 0); b.writeUInt32LE(36 + n * 2, 4); b.write("WAVE", 8); b.write("fmt ", 12); b.writeUInt32LE(16, 16);
b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(taxa, 24); b.writeUInt32LE(taxa * 2, 28); b.writeUInt16LE(2, 32);
b.writeUInt16LE(16, 34); b.write("data", 36); b.writeUInt32LE(n * 2, 40);
for (let i = 0; i < n; i++) b.writeInt16LE(Math.round(8000 * Math.sin((2 * Math.PI * 440 * i) / taxa)), 44 + i * 2);
const f = new FormData();
f.append("file", new Blob([b], { type: "audio/wav" }), "teste.wav");
f.append("model", modelo); f.append("language", "pt"); f.append("response_format", "json");
const destino = new URL(url.endsWith("/audio/transcriptions") ? url : url.replace(/\/+$/, "") + "/audio/transcriptions");
console.log(`  destino: ${destino.host}  modelo: ${modelo}`);
try {
  const r = await fetch(destino, { method: "POST", headers: { authorization: `Bearer ${key}` }, body: f, signal: AbortSignal.timeout(20000) });
  console.log(`  resposta HTTP: ${r.status}`);
  for (const [h, v] of r.headers) if (/ratelimit|retry-after/i.test(h)) console.log(`  ${h}: ${v}`);
  const corpo = await r.text();
  if (!r.ok) {
    let m = corpo; try { const j = JSON.parse(corpo); m = `${j.error?.type ?? ""} ${j.error?.code ?? ""} ${j.error?.message ?? ""}`; } catch {}
    console.log(`  erro do serviço: ${m.replace(/gsk_[A-Za-z0-9]+/g, "[chave]").slice(0, 300)}`);
  } else console.log("  o serviço aceitou a chave e transcreveu (o texto do apito não importa)");
} catch (e) { console.log(`  falha de rede: ${e.name} ${String(e.cause?.code ?? "")}`); }
JS
fi

echo
echo "== 6. No banco do app (hora de Brasília, 10 dias): áudios recebidos, quantos ficaram sem texto e quantas falhas C07"
P=$(docker ps -q -f name=crystal_app_app_postgres | head -1)
docker exec -i "$P" sh -c 'psql -U "${POSTGRES_USER:-postgres}" -d crystal_web_chat -P pager=off' <<'SQL'
select (created_at at time zone 'America/Sao_Paulo')::date as dia,
       count(*) filter (where direction = 'in' and content_type = 'audio') as audios,
       count(*) filter (where direction = 'in' and content_type = 'audio' and btrim(content) = '') as audios_sem_texto,
       count(*) filter (where direction = 'out' and error_code = 'transcription_unavailable') as falhas_c07
  from messages where created_at > now() - interval '10 days' group by 1 order by 1 desc;
select lower(substring(media_path from '\.([A-Za-z0-9]+)$')) as formato, count(*) as audios_3_dias,
       count(*) filter (where btrim(content) = '') as sem_texto
  from messages where direction = 'in' and content_type = 'audio' and created_at > now() - interval '3 days'
 group by 1 order by 2 desc;
SQL
