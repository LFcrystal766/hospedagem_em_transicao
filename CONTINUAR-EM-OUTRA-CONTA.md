# Continuar em outra conta (passagem de 13/10/2026, fim da tarde)

Escrito para o caso de os créditos desta conta acabarem no meio do trabalho. Uma sessão nova do Claude Code,
em qualquer conta, consegue continuar lendo este arquivo, o `CLAUDE.md`, o `PROXIMOS-PASSOS.md` e o
`crystal-em-casa/publicar-prd.md`. A conversa inteira (só as mensagens, com chaves, e-mails, telefones e CPFs
mascarados) foi entregue ao dono como `conversa-crystal-2026-10-13.md`. Ela **não** fica no repositório: pode
ter nome de aluno colado de alguma saída.

## 1. Preparar a conta nova (uma vez)

1. Em claude.ai, ligar o **GitHub** (Configurações › Conectores) com acesso aos dois repositórios:
   `LFcrystal766/hospedagem_em_transicao` (este: roteiros, scripts da VPS, SQL, auditorias) e
   `LFcrystal766/crystal-web-chat` (o app: API, web, nossa Crystal). Se o GitHub pedir, instalar o app
   "Claude" nos dois.
2. Ligar o conector do **Supabase** (projeto "Crystal AI", `hwbllqepvhddakszqdbk`). Opcionais: Hostinger (leitura
   da VPS), Cloudflare, n8n.
3. Segredos: este ambiente não tem nenhuma variável de segredo hoje; nada a copiar. Se um dia for rodar o degrau 2
   do site, o `CLOUDFLARE_API_TOKEN` vai nas variáveis do ambiente da nuvem, nunca no chat.
4. Os artefatos (páginas no claude.ai) são desta conta. Cópias estão em `artefato/`; para ver os originais na outra
   conta, compartilhar o link a partir desta enquanto ela ainda abre.
5. Abrir uma sessão do Claude Code neste repositório e colar a mensagem abaixo.

### Primeira mensagem para a sessão nova

> Sou o Luiz, dono da Crystal (crystalnowpp). Estou continuando numa conta nova o trabalho de outra sessão do
> Claude Code. Leia, nesta ordem: `CLAUDE.md`, `CONTINUAR-EM-OUTRA-CONTA.md`, `PROXIMOS-PASSOS.md` e
> `crystal-em-casa/publicar-prd.md`. Depois adicione e clone `LFcrystal766/crystal-web-chat` e confira no GitHub
> as branches citadas na seção 3 (`otimizacao/painel-rapido`, `painel/onda4`, `backup/onda4-2026-10-13`).
> Me responda em português simples, contando cada passo: (1) o que está no ar, (2) o que estava em andamento e
> em que ponto ficou no GitHub, (3) o próximo passo que depende de mim. Não publique nada na VPS: quem roda os
> comandos lá sou eu.

## 2. O que está no ar (13/10)

| Coisa | Estado |
|---|---|
| App na VPS (`177.7.61.136`) | **`sha-c45a71a`** (onda 6) desde 21/10 ~11:00 UTC; antes **`sha-9ec8151`** (painel novo) desde 14/10 ~09:25 UTC; antes **`sha-3773e2e`** desde 13/10 18:44 UTC (correção do painel que derrubava a API por falta de memória; volta `sha-0e2f79d`). Antes, `sha-0e2f79d`, publicado em 13/10 14:13 UTC. É o `sha-5a5b198` de 10/10 (modelo por fornecedor com tabela de gasto de 7 dias, "Ligações da Crystal", avisos programados com prévia, correções da bateria do painel) **mais as fichas**. Volta: `bash bootstrap-vps.sh app-subir sha-74092e0`. Backup feito antes, cópia cifrada no R2. |
| Painel (Operação) | `op_memoria_unica = on`, `op_whatsapp_silencio = on`, **sem modelo salvo** (a Crystal usa o padrão da imagem). |
| Supabase | `app_memoria_ficha.sql` aplicado em 13/10 (migração `app_memoria_ficha_20261012`): tabela com RLS, 6 funções só para `service_role`, 0 linhas. A função de teste `zz_teste_cabecalho_20261009` foi apagada pelo dono em 13/10. |
| Chatwoot | v4.18.0-ce em `atendimento.`, canal do app ligado (`CHAT_TRANSPORT=chatwoot`). |
| Compras | Assiny → nosso n8n → `crystal_compras` no Supabase → app liberado. Sem agência desde 09/10. |
| Site | Degrau 1 feito (DNS no Cloudflare, cinza). Degrau 2 não começou; chamado AZAN #RAI-374885. |
| OpenRouter | Saldo US$ 47,79 por volta de 15h UTC e US$ 32,87 às 18h50 UTC de 13/10 (US$ 15 em ~4 h). Conferir a origem (pilotos das fichas ou uso dos alunos) e recarregar antes de zerar: sem saldo, a Crystal para. |
| `bootstrap-vps.sh` | Versão atual: commit `1075cb3` (sha256 `f865a1a7a9392406b311c70cd1329c1e1ddb7877f1a95c2705e0f1064239821a`, com `app-construir`); antes `54acea7` (sha256 `ef72390c430af804d8371c84e9a7a6dcd24a5f08a1ecf90d71f09b12e563eec6`); antes `c0379c9`, sha256 `770983400c98d05bd98065e7efc515dc48de5b9ccc4e91ae9a2c505c47ad7d6d` (tem o `crystal-conferir` corrigido e o `painel-diagnostico`). |

## 3. O que estava em andamento

1. **Painel intermitente (área "Painel", gráficos).** O dono relatou que às vezes carrega e às vezes não.
   Causas achadas no código (falta a prova da VPS):
   - o resultado fica guardado só 60 s e a tela atualiza a cada 60 s: quase toda atualização refaz a conta;
   - a conta lê todas as mensagens de 2× o período, com o texto inteiro (inclusive as respostas da Crystal);
   - a tabela `messages` não tem índice em `created_at`: o filtro por data varre a tabela inteira;
   - a web desiste em 30 s.

   **Correção pronta:** branch `otimizacao/painel-rapido` do app (`3773e2e`, 6 commits sobre a produção), CI
   verde, imagem **`sha-3773e2e`**. A causa principal era outra: um formatador de data criado por mensagem
   travava a API por 12–77 s. Depois: 0,6–1,9 s. Roteiro em `publicar-prd.md`, seção "Correção do painel
   intermitente". **Prova da VPS (13/10): a API morreu por falta de memória 3 vezes em 16 h** (exit 137,
   ~976 MB de 1 GiB), `auditorias/2026-10-13/painel-diagnostico.md`. `crystal-conferir` deu TUDO LIGADO.
   **Publicado pelo dono em 13/10 18:44 UTC**, `crystal-conferir` TUDO LIGADO. Conferir em 14/10 com
   `painel-diagnostico 6`: nenhum "exit (137)" novo na API. Já portado para a onda 4 (`painel/onda4` `22a65c1`, com
   a `pa12_26_metricas` em `CREATE INDEX IF NOT EXISTS`).
2. **Conferência de ponta a ponta.** O `crystal-conferir` de 10/10 quebrava sem modelo no painel ("modelo: unbound
   variable"); corrigido em `182a12e`. Esperando o dono rodar de novo e colar a saída (deve terminar em
   "TUDO LIGADO").
3. **Painel novo (onda 4, caminho A): NO AR desde 14/10 ~09:25 UTC** (`auditorias/2026-10-14/publicacao-onda4.md`;
   backfill 80/80, cadeia íntegra, TUDO LIGADO). n8n do pacote aplicado e VPS reiniciada (kernel 6.8.0-147) em 14/10, TUDO
   LIGADO depois. Falta: cadastrar link do checkout e pacotes no painel. Antes: `painel/onda4` em `9ec8151`, CI verde (run
   38463529669), imagem **`sha-9ec8151`** (com o limite de imagens e o crédito do pacote; não usar `sha-06aaa0a` nem
   `sha-22a65c1`). Tem a T2, as fichas, 16
   correções da QA (`auditorias/2026-10-13/onda4-qa.md`) e a correção do painel intermitente (com o índice em
   `IF NOT EXISTS`, ensaiado). Esperando o dono: escolher a madrugada (02:00–05:00) e responder a pendência 20 do
   PRD (o suporte pode desligar e religar aluno? hoje pode). Para entrega própria: números de Mensagens e "Sem usar
   o app" em Métricas, cinco chaves de Configurações e o cartão "Coerência legal". Roteiro:
   `crystal-em-casa/publicar-prd.md`, "Publicação do painel novo (onda 4)"; ordem obrigatória: API parada →
   migração + backfill da auditoria → API nova.
4. **Fichas dos alunos.** SQL e imagem no ar. Falta o dono rodar, em Operação › Crystal › "Ficha completa de cada
   aluno": "Prever custo"; piloto de 20 com `openai/gpt-4.1-mini` (12 meses, teto US$ 5); outro de 20 com
   `anthropic/claude-haiku-4.5` (mesmo alcance e teto). Comparar fichas e custo.

5. **Mensagens: números do "não" (pedido do dono 13/10): PARADO, não está na onda 4.** O agente foi interrompido
   no meio (a interrupção do dono às ~17h parou os agentes em segundo plano). O trabalho incompleto, sem bateria,
   ficou guardado em `backup/onda4-mensagens-nao-wip` (`2810461`, base `22a65c1`, 12 arquivos: notices repos/tipos,
   DetalheEnvio, Enviadas, microcopy). Retomar só se o dono pedir: juntar com `painel/onda4` e terminar (não
   entregues com motivo, não abriram, não clicaram/sem botão, resumo na lista, filtros "Não abriu"/"Não clicou").
6. **Alma da Crystal no painel (onda 5, pedido do dono 13/10).** Decisões: **superadmin** edita, testa e publica;
   acompanhar com bateria de perguntas-padrão, amostra de conversas reais (👍/👎 e nota) e números do dia a dia;
   editáveis: a alma, as regras de formato e a base de conhecimento. Fatos levantados: a alma é
   `apps/crystal/prompt/crystal.md` (~17 mil caracteres, dentro da imagem: hoje mudar = publicar imagem nova); as
   regras de formato são o `BLOCO_FORMATO` em `apps/crystal/src/prompt.ts`; a base é a tabela
   `leticia_crystal_hybrid_search` do Supabase (27 trechos: 9 regras de ouro, exemplos, diretrizes e estágios), buscada
   pela Edge Function `crystal_hybrid_search` (embedding `openai/text-embedding-3-small`, 1536, pelo OpenRouter com o
   segredo `OPENROUTER_API_KEY_CRYSTAL` da função: **conferir de quem é essa conta**; se for da agência, a busca depende
   dela). Não existe papel superadmin (papéis: aluno, suporte, técnico, admin): proposta é uma lista de e-mails numa
   variável da API (`SUPERADMIN_EMAILS`), que só se muda na VPS.
   **Estado (13/10, noite): PRONTA para publicar depois da onda 4.** `painel/onda5-alma` em `f3d6616` (= onda 4
   `9ec8151` + alma; migração renomeada para `pa17_01_crystal_avaliacoes`, ensaiada sobre a `pa16_01_imagens_semana`),
   CI verde (run 38469721794), imagem **`sha-f3d6616`**. QA: 19 achados, 7 médios corrigidos (relatório em
   `auditorias/2026-10-13/onda5-alma.md`). Roteiro: `publicar-prd.md`, "Alma da Crystal no painel (onda 5)": SQL
   `app_conhecimento_editar.sql` no Supabase, `app-definir SUPERADMIN_EMAILS` (aceito desde o bootstrap `36c0efd`),
   `app-subir sha-e05ba35` (etiqueta atual da onda 5, ver item 17) na janela 02:00–05:00 (trava a `uso_turnos` uma vez). Decisões do desenho para o dono
   rever: apagar trecho tira a linha da tabela viva e guarda inteira no histórico (restaurar volta com o mesmo id);
   amostra de conversas só para admin; só o superadmin testa (custa). A busca segue pela Edge Function da agência
   até alguém conferir de quem é a chave dela.
7. **Aluno liberado à mão (pedido da Letícia, 13/10, 1 ano): FEITO em 13/10 à noite.** Não estava em nenhuma base.
   Liberado direto no nosso cadastro de compras do Supabase (`crystal_compras`, produto `manual` "Liberação manual",
   oferta "acesso até 13/10/2027"; evento `liberacao_manual` em `crystal_compras_eventos`), como a liberação manual de
   10/10. `app_verificar_login_email` já o encontra como liberado: ele entra no app com o e-mail e o código.
   **Prazo:** `crystal_compras` não tem data de fim. Em 13/10/2027 (ou antes, se pedirem), cortar: `status =
   'canceled'` na linha dele e desligar a conta no painel. Depois da onda 4, dá para usar "Nova conta local" com
   "Acesso até" para os próximos casos (o login é barrado sozinho na data). E-mail e telefone ficam fora do repositório.
8. **Limite semanal de imagens + pacote extra automático: PRONTO em `painel/onda4` `9ec8151` (13/10).**
   - Aluno: 25 por semana (zera domingo 00:00 de Brasília; imagens já mandadas desde domingo contam); acima do
     limite a imagem não vai ao modelo e a Crystal manda a mensagem (com o botão "Comprar mais imagens" se houver
     link); com texto junto, responde ao texto e manda o aviso. Aviso discreto acima da caixa quando restam 5 ou menos.
   - Ficha (aba Resumo, bloco "Imagens"): "Imagens esta semana: N de 25 · extras: M", histórico das extras e
     "Adicionar imagens extras" (admin e suporte; auditoria `student.images_extra_add`).
   - Configurações (grupo Produto): `imagens_limite_semana` (25; 0 = sem limite), `imagens_checkout_link` (vazio),
     `imagens_limite_texto`, `op_imagens_pacotes` (uma linha por pacote: `id do produto | imagens | nome`).
   - Compra: `POST /webhooks/imagens` (Bearer = `REFUND_WEBHOOK_SECRET`), créditos em `approved_purchase`,
     `purchase_approved`, `subscription_renewed`, `renewed_subscription`; estorno em `refunded_purchase`, `chargeback`,
     `chargedback_purchase`; sem duplicar por tipo+transação; e-mail sem conta = crédito pendente aplicado no 1º login
     (some no purge LGPD e em 180 dias). Migração `pa16_01_imagens_semana`.
   - n8n: `compra-assiny.json` com 10 nós e o script `crystal-em-casa/n8n/compra-assiny-imagens.py` (commit
     `cbffaa4`, sha256 `f8ea4111a1c7fd24828dbf31295a901b38f143c8b7f0f5210dc6b82ec68a42ae`), testado num n8n 1.123.10 local.
     Rodar **só depois** da onda 4 no ar.
   - Falta do dono: o link do checkout, o produto do pacote na Assiny e quantas imagens ele dá, e conferir se o webhook
     da Assiny é por produto.

9. **Troca de e-mail de aluno da base (pedido da Letícia, 13/10 22h): FEITA à mão.** Identidade conferida pelo CPF
   no cadastro; e-mail trocado em `leticia_crystal_customers` (mesmo `id`, que é o `contact_id` do login): ele entra com
   o e-mail novo e a API acha a mesma conta pelo contato e atualiza o e-mail dela (histórico mantido); o antigo não
   entra mais. Riscos: se o webhook antigo da agência ainda escrever nessa tabela, pode voltar o e-mail antigo; se uma
   renovação chegar pelo nosso n8n com o e-mail antigo, ela cria linha em `crystal_compras` e esse e-mail antigo
   viraria outra conta. **Pedido do dono: o suporte tem de conseguir fazer isso no painel.** Hoje o painel novo só
   troca e-mail de conta local (aluno da base: recusa, "corrige-se na base"). Em construção (agente Sonnet): troca
   de e-mail de aluno da base pela ficha, para admin e suporte, gravando no Supabase por função SQL só para
   `service_role`, derrubando as sessões e auditando sem os e-mails; entra na onda 5. E-mails e CPF fora do repositório.
   **Pronto em 14/10:** `painel/onda5-alma` em `dd49156` (ficha › "Corrigir e-mail" para admin e suporte, com motivo
   obrigatório; `PATCH /staff/alunos/:id` chama `app_aluno_trocar_email`; 409 se o e-mail já existe; sessões derrubadas;
   auditoria `aluno.email_base_trocado` sem e-mail). SQL `crystal-em-casa/supabase/app_aluno_trocar_email.sql`
   **APLICADO em 14/10** (migração `app_aluno_trocar_email_20261014`, só `service_role`). Falta CI e imagem: ver item 10.
10. **GitHub Actions BLOQUEADO por cobrança (14/10):** o CI de `dd49156` não começou ("recent account payments have
   failed or your spending limit needs to be increased"). Sem CI não sai imagem nova. O dono resolve em GitHub ›
   Settings › Billing; depois re-rodar o CI da branch `painel/onda5-alma` e disparar o `imagens-vps`. Conta do app é
   pessoal (`LFcrystal766`, repositório privado): https://github.com/settings/billing (resumo e fatura pendente),
   `/settings/billing/payment_information` (cartão) e `/settings/billing/budgets` (limite de Actions). O teste da API que
   dependia da hora do dia (`staff-notices-agenda.test.ts`) foi consertado em `989df6c`.
11. **Reautenticação por código no e-mail (pedido do dono, 14/10):** toda confirmação forte do painel deixa de pedir
   senha e manda código de 6 dígitos para o e-mail de quem está logado (10 min, uso único, limites). **Pronto em 14/10**
   em `painel/onda5-alma` `640b9a0` (rotas `POST /auth/staff/reauth/codigo` e `POST /auth/staff/reauth { codigo }`;
   caminho por senha removido; e2e com `dev_code`). Depois, `989df6c` consertou o teste `staff-notices-agenda` (logava
   antes de fixar o relógio; falhava de manhã em Brasília). **Etiqueta esperada da onda 5: `sha-e05ba35`** (17/10; antes `sha-82c6d7f`), que só sai
   depois da cobrança do GitHub resolvida (item 10): re-rodar o CI da branch e disparar o `imagens-vps`.

12. **Teste do GPT-5.6 Sol pela Letícia (14/10).** Modelo `openai/gpt-5.6-sol` (US$ 2/10 por milhão; ~5x o Haiku 4.5
   por pergunta). Hoje (caminho A): trocar o modelo de todos em Crystal › Modelo por 20–30 min, ela conversa no app com
   uma conta local de aluna criada só para o teste, volta o modelo; a conversa vem para a sessão, que monta o dossiê.
   Caminho B **pronto** em `painel/onda5-alma` `98d30d0`: bloco "Conversa de teste" na área Crystal (1 ou 2 modelos lado a
   lado, histórico por lado, até 30 turnos, sem tocar alunos; rotas `/staff/crystal/conversas-teste`; migração
   `pa18_01_crystal_conversas_teste`) e "Gerar dossiê" (avaliador gpt-4.1-mini, custo previsto antes, copiar/PDF). O e2e
   novo não rodou aqui: roda no CI. **Etiqueta esperada da onda 5 agora: `sha-e05ba35`** (item 17; depois da cobrança do GitHub).

13. **Atendimentos de 16/10 (pedidos da Letícia e da Giseli).** Duas trocas de e-mail de alunos da base feitas pela
   função `app_aluno_trocar_email` (ambas `trocado`, origem base; e-mail novo entra, antigo não); conferido que o nome do
   cadastro bate com o e-mail novo (sem CPF desta vez). Um aluno que "não encontra cadastro": na base, assinatura ativa
   e `app_verificar_login_email` o acha como liberado, então o problema não é cadastro: pedir print da tela e o e-mail
   exatamente como ele digita. Enquanto a onda 5 não sobe, troca de e-mail de aluno da base continua sendo pedida à
   sessão (o painel no ar ainda não faz).
   Conferência geral do login (16/10, fim da tarde): NÃO é geral. Supabase: 24 h de `app_verificar_login_email` com
   12 a 57 chamadas por hora, todas 200; API `POST /auth/login` com e-mail inexistente responde 404 LOGIN_NOT_FOUND em
   0,7 s; compras chegando (123 liberações em 5 dias, a última às 16:44 UTC, nenhuma "ignorado_produto"). Um segundo
   aluno sem acesso não está em base nenhuma (nem e-mail parecido, nem nome): comprou com outro e-mail ou a compra não
   foi aprovada; com o número da transação da Assiny dá para achar em `crystal_compras_eventos.transacao`.
   Verificação geral (16/10, noite): `auditorias/2026-10-16/verificacao-login.md`. A função de login da PRODUÇÃO é mais
   nova que a do repositório (11/10, fim dos lotes; cópia em `crystal-em-casa/supabase/app_verificar_login_email.producao-20261016.sql`).
   Ponto de atenção: 3 produtos da lista nunca mandaram evento ao nosso n8n (Todos os Cursos, Do Oi ao Encontro,
   Trimestral): conferir na Assiny se vendem e se o webhook deles aponta para o nosso n8n. Uma 3ª troca de e-mail
   (aluno da nossa tabela de compras) feita; mais um aluno sem cadastro em lugar nenhum.

14. **iPhone antigo: "Algo deu errado do meu lado. Um erro crítico aconteceu" (16/10, noite).** Causa confirmada no
   bundle de produção (`sha-9ec8151`): regex com lookbehind (`(?<!`) em código que vai para o navegador
   (`packages/shared/src/risco.ts` linhas 25 e 117, `packages/shared/src/notices.ts:120`); o Safari só aceita a partir
   do iOS 16.4 e o módulo quebra ao abrir. Também `initial.at(-1)` em `apps/web/lib/use-chat.ts` (iOS 15.4+). Afeta
   quem não atualizou o iPhone e modelos que não passam do iOS 15/16.3. O `risco.ts` está no ar desde 05/10. Contorno
   para o aluno hoje: atualizar o iOS (Ajustes › Geral › Atualização de Software) ou usar outro aparelho/computador.
   **Corrigido em 16/10 (código):** `painel/onda4` `f8f53b4` (regex sem lookbehind, mesmo resultado em ~500 mil
   textos; `.at(-1)`, `crypto.randomUUID` e `AbortSignal.timeout` com plano B; trava no Dockerfile e no CI do web que
   falha se o bundle tiver lookbehind; testes todos passando) e merge em `painel/onda5-alma` `82c6d7f` sem conflito.
   **Etiquetas esperadas (16/10, já superadas pelo item 17: `sha-8308e71` e `sha-e05ba35`): produção `sha-f8f53b4` e onda 5 `sha-82c6d7f`.** Só saem
   depois da cobrança do GitHub (item 10): aí disparar o `imagens-vps` nas duas branches (a sessão pode disparar).
   Roteiro em `publicar-prd.md` › "Correção do iPhone antigo". Observação: o Tailwind v4 do web pede Safari 16.4 para
   o visual completo; abaixo disso pode sair com cor/estilo degradado, mas não derruba a página.
   Nota: `auditorias/2026-10-16/erro-iphone-antigo.md`.
   16/10 20:25 UTC: o dono rodou `backup` + `app-subir sha-f8f53b4` antes de a imagem existir; o `app-subir` parou
   em "não baixou as imagens" sem mexer em nada (produção segue `sha-9ec8151`, `crystal-conferir` TUDO LIGADO). O push
   de 20:06 abriu CI e `imagens-vps`, mas os jobs nem começaram: cobrança do GitHub ainda bloqueada. Quando o dono
   resolver, a sessão re-roda os runs que falharam (`imagens-vps` 38959770645 de `painel/onda4`; CI 38959770713 e
   38960622563) e dispara o `imagens-vps` de `painel/onda5-alma`. Notado na mesma saída: modelo do painel trocado para
   `google/gemini-2.5-flash-lite` (alguém da equipe) e saldo do OpenRouter em US$ 21,69 (era 40,96 em 14/10: ~US$ 8
   por dia; recarregar ou ligar a recarga automática).
   Re-tentado pela sessão às 20:40 e 21:12 UTC: mesma recusa por cobrança (nenhuma imagem `sha-f8f53b4` ainda).

15. **Compras juntadas por CPF na base antiga (16/10, noite).** Aluno sem acesso: a compra dele estava num cadastro da
   base antiga que junta 25 assinaturas de pessoas diferentes com o mesmo CPF; o cadastro ficou com o e-mail da última
   compra, então os outros não entram. Trocar o e-mail do cadastro daria a ele a conta de outra pessoa; em vez disso,
   linha nova em `crystal_compras` ("Liberação manual", `transacao manual-20261016-assinatura-agencia-23678`), login
   conferido (`liberado = true`, conta própria). **Faltam 18 compradores no mesmo cadastro**: proposta de liberar todos
   do mesmo jeito, aguardando o "sim" do dono. Outros 18 casos isolados são, na maioria, a mesma pessoa com outro
   e-mail (não mexer). Detalhes: `auditorias/2026-10-16/compras-juntadas-por-cpf.md`.

16. **Links de checkout (lidos das vendas da base antiga, 16/10).** Pacote de imagens ("Pacote de Imagens Crystal -
   30img", R$ 29,90, 90 vendas até 10/10): `https://pay.assiny.com.br/c26844/node/Qx6Lpp` é o valor para
   `imagens_checkout_link` (painel › Configurações › Produto). Crystal anual R$ 297 ("CHECKOUT 01", o mais vendido):
   `https://pay.assiny.com.br/fe5c30/node/T2MJj3`. Nenhum evento do pacote chegou ainda ao nosso n8n
   (`crystal_compras_eventos`): conferir na Assiny se o webhook desse produto aponta para o nosso n8n.

17. **Crystal mandou a base de conhecimento ao aluno (16/10, noite; vídeo da equipe).** Modelo do painel estava em
   `google/gemini-2.5-flash-lite` (trocado por alguém da equipe; padrão `anthropic/claude-haiku-4.5`). Contenção: o
   dono volta o modelo para `anthropic/claude-haiku-4.5` no painel e roda `crystal-conferir`. Alcance (só leitura, VPS):
   `cid=$(docker ps -qf name=crystal_app_app_postgres | head -1)` e depois
   `docker exec "$cid" psql -U crystal -d crystal_web_chat -c "select key, value, updated_at, updated_by from system_settings where key like 'op_crystal_modelo%';"`
   e `docker exec "$cid" psql -U crystal -d crystal_web_chat -c "select model, count(*) respostas, count(distinct conversation_id) conversas, min(created_at), max(created_at) from messages where direction='out' and (content ilike '%base de conhecimento%' or content like '%[principio_%') group by model;"`.
   Correção no código por agente (Sonnet): trava na saída + um system só para modelo não Anthropic, em `painel/onda4`
   e `painel/onda5-alma`. Nota: `auditorias/2026-10-16/vazamento-base-gemini.md`.
   Alcance (21:40 UTC): troca para o Flash-Lite em 16/10 13:56 UTC por conta da equipe `c532536b…`; **525 respostas em
   74 conversas** com material da base até 21:33 UTC (ainda acontecendo). Passado ao dono o `update` direto do
   `op_crystal_modelo` para `anthropic/claude-haiku-4.5` (cache da API 30 s) + `crystal-conferir`. Falta: confirmar a
   volta, olhar as 47 respostas sem modelo (20 conversas desde 10/10) e decidir aviso de desculpas às 74 conversas.
   **Contido em 16/10 ~21:45 UTC:** o dono rodou o `update`; `crystal-conferir` TUDO LIGADO com
   `op_crystal_modelo = anthropic/claude-haiku-4.5` e resposta do Haiku. Saldo do OpenRouter US$ 20,87 (Haiku custa
   ~5x o Flash-Lite por resposta: a troca da equipe foi, provavelmente, para economizar).
   Pergunta do dono: "no WhatsApp o Gemini funciona". Resposta: o WhatsApp é o código da agência (`crystal-ia`, fora
   do nosso alcance; o nosso n8n só tem o fluxo de compras), que monta as instruções de outro jeito; o nosso manda a
   base como mensagem de sistema separada no meio, o que o Claude aceita e o Flash-Lite às vezes devolve. Depois da
   trava (system único para não-Claude), testar o Gemini pela "Conversa de teste" (onda 5) antes de trocar.
   **Trava pronta (17/10 ~00:25 UTC):** agente fez `5a99dcd`+`002b1f4`; a sessão ajustou em `8308e71` (categoria em
   snake_case só conta abrindo a linha, para não barrar roteiro com "[nome_dela]"). **Etiquetas agora: produção
   `sha-8308e71` (iPhone + trava, sem SQL; volta `sha-9ec8151`) e onda 5 `sha-e05ba35`.** Testes do apps/crystal: 293 e
   353 passaram. Roteiro em `publicar-prd.md` › "Correção do iPhone antigo + trava contra vazamento".
   17/10 00:30 UTC: `app-subir sha-8308e71` parou sem imagem (os runs de 00:25 também recusados pela cobrança do
   GitHub). **Saldo do OpenRouter caiu para US$ 6,21** (US$ 20,87 às ~21:45 UTC: ~US$ 5 por hora, muito acima do
   esperado para o app). Pedido ao dono: recarregar já e rodar, no banco `crystal_agente`, a soma de `uso_turnos` por
   hora/tipo/modelo das últimas 12 h, e olhar https://openrouter.ai/activity, para achar quem está gastando.
   20/10: re-tentado o `imagens-vps` de `8308e71`: ainda recusado pela cobrança do GitHub. Justificativa do gasto passada ao dono.

18. **PRD dos banners (B01–B08) + Laboratório da Crystal (20/10).** PRD do Luiz (15/10, artefato "Banners e Eventos
   da Crystal"; cópia enviada pelo dono). Pedido extra: área separada "Laboratório" no painel para a Letícia escolher
   provedor e modelo, conversar do zero com a Crystal e ajustar as conversas (editar, regenerar, apagar a partir de,
   duplicar, 👍/👎 com nota, teto diário de custo). Três agentes Sonnet em paralelo, cada um num worktree saído de
   `painel/onda5-alma` `e05ba35`: `painel/b01-presenca` (`/home/user/cw-b01-presenca`, B01), `painel/banners`
   (`/home/user/cw-banners`, B02–B08, migração `pa19_`), `painel/laboratorio` (`/home/user/cw-laboratorio`, migração
   `pa20_`). Depois: juntar as três numa branch de integração, revisão de segurança do conjunto e imagem (depende da
   cobrança do GitHub). Disco da sessão quase cheio (limpos `node_modules`/`.next` dos worktrees antigos).

19. **Atendimentos de 20/10.** (a) Liberados os 18 compradores do cadastro juntado por CPF (item 15): linhas
   "Liberação manual" em `crystal_compras`, `transacao manual-20261020-assinatura-agencia-<id>`; conferido: os 18 acham a
   conta própria, `liberado = true`. (b) Aluno pedido pelo dono sem compra achada em lugar nenhum (nem CPF): liberado à
   mão por pedido do dono (`transacao manual-20261020-pedido-do-dono-sem-compra-achada`, sem prazo; cortar se não houver
   compra). (c) Aluno que via "Você está bloqueado permanentemente": o app não tem bloqueio; o login está liberado. Foi
   a própria Crystal (modelo) que "bloqueou" depois de ameaças e xingamentos, e o resumo dela (`crystal_memoria_unica.
   app_resumo`) guardou isso, então ela repete. Decisão do dono pendente: manter ou limpar a memória dele; e regra no
   prompt para a Crystal nunca dizer que bloqueia (ela não tem esse poder).
   Dono escolheu **A (limpar)**: `crystal_memoria_unica.app_resumo` do aluno zerado (string vazia; a coluna não aceita
   null) pela sessão; falta o dono rodar na VPS o `POST /v1/contacts/forget` (de dentro do contêiner da API) para apagar o
   histórico na memória da Crystal (`crystal_agente.mensagens/resumos`, chave `c:<contact_id>`).
   Agentes: B01 pronto em `painel/b01-presenca` `2910e1b` (api 1368, web 897, shared 302 testes ok; commit extra
   2910e1b "aviso de saída" além do PRD); Laboratório pronto em `painel/laboratorio` `1b46ab3` (migração `pa20_01`,
   rota interna nova na Crystal `/v1/laboratorio/responder`, `uso_turnos` aceita tipo `laboratorio`; api 1324, web 903,
   crystal 361 ok). Banners (B02–B08) ainda em andamento.
   Decisões do dono (20/10): notificação da conversa com aviso genérico também no Web Push (feito em
   `painel/b01-presenca` `7f152f8`, api 1368 testes ok) e manter o "aviso de saída" (`2910e1b`).
   **Banners B02–B08 prontos** em `painel/banners` `5ffd9a1` (um commit por item; migração `pa19_01_banners`; variáveis
   novas `ACTIVEDEV_URL` e `ACTIVEDEV_INBOUND_TOKEN`; shared 329, api 1454, web 992 testes ok; e2e não rodado). Texto de
   privacidade (ActiveDev, Alemanha) marcado "a aprovar pelo Luiz" em `apps/web/app/privacidade/page.tsx` e
   `docs/lojas/`. Antes de ligar o B06: trocar o token do ActiveDev (e na Assiny) e conferir `INBOUND_HOOK_TOKEN_CRYSTAL`;
   testar o `sharp` na imagem alpine. **Integração em andamento:** agente juntando as três em `painel/onda6` (a partir de
   `painel/banners`, no worktree `/home/user/cw-banners`), com regra nova no prompt (a Crystal nunca diz que bloqueou
   alguém) e revisão de segurança do conjunto.
   **Onda 6 integrada (20/10):** `painel/onda6` `cd83fc5` = onda 5 + B01 + banners B02–B08 + Laboratório + regra "limite
   em abuso" no prompt. shared 331, api 1564 (+18 pulados sem banco), web 1040, crystal 362 testes ok; lint/typecheck
   limpos; migrações `pa19_01` → `pa20_01` sem deriva. Revisão de segurança: nenhum crítico/alto; médios abertos: teto do
   Laboratório pode passar um pouco em rajada, resposta com erro não soma custo, `/v1/laboratorio/responder` sem rate
   limit (pôr limite de crédito na chave do OpenRouter), **regra nova do prompt só vale se a alma publicada no painel for
   republicada**. **Etiqueta esperada: `sha-c45a71a`** (com o #reset, item 20; substitui a da onda 5; precisa do que a onda 5 pede: SQL
   `app_conhecimento_editar.sql` e `SUPERADMIN_EMAILS`). Roteiro em `publicar-prd.md` › "Onda 6".

20. **#reset (pedido do dono, 20/10).** O aluno manda `#reset` (ou `/reset`, `#resetar`) e a Crystal recomeça do zero:
   apaga a memória dela (forget) e o resumo da memória única, deixa de usar a memória antiga do WhatsApp para esse aluno,
   não gasta modelo, limite de 3 por dia, a tela mantém o histórico; botão igual na ficha do aluno no painel. Agente
   **Pronto em `painel/onda6` `16a0469`** (migração `pa22_01_reset_conversa`: `users.conversa_recomecada_em`; nenhum SQL
   novo no Supabase, usa `app_memoria_apagar`; quem recomeça deixa de mandar `pessoa_id`, então a memória do WhatsApp
   não volta; botão "Recomeçar conversa da Crystal" na ficha, admin e suporte; api 1598, web 1044, shared 334, crystal
   362 testes ok). **Etiqueta da onda 6 agora: `sha-c45a71a`.**
   **Texto de privacidade do ActiveDev aprovado pelo dono (20/10)**; marcadores tirados em `docs/lojas` (`e65abe0`).
   O dono rodou o forget do aluno na VPS ("deu certo"): memória da Crystal e resumo do aluno limpos.
   GitHub Actions re-testado depois: ainda recusado pela cobrança. Nada da onda 6 está no ar.

21. **Revisão antes de publicar a onda 6 (20/10, pedido do dono).** (a) Consultor independente sem contexto: sessão
   remota `session_014oCjbRWuGAxVSKAYQMTv7X` (Sonnet) lendo `git diff 9ec8151..painel/onda6` linha a linha; relatório
   vai para `docs/consultoria/2026-10-20-onda6.md` na branch `consultoria/onda6` do app; check-in agendado para 21:03
   UTC. (b) Agente rodando o e2e (Playwright, Chromium de /opt/pw-browsers) e escrevendo e2e novos para banners,
   Laboratório, #reset e iOS 15, corrigindo bugs reais em `painel/onda6`. A etiqueta da onda 6 pode mudar de novo.
   **e2e pronto (`7978ac6`):** suíte inteira 86 passaram, 0 falharam, 7 puladas (precisam da Crystal real). 18 e2e
   novos (banners, Laboratório, #reset, iPhone iOS 15). 4 bugs corrigidos: troca de provedor no Laboratório voltava ao
   modelo do painel; título da conversa do Laboratório voltava a "Nova conversa"; HTML inválido na ficha do aluno; o
   e2e deixava ~450 MB por rodada em `/tmp` (limpei ~10 GB). Relatado: no iOS 15.0–15.3 o CSS (Tailwind v4 em `@layer`)
   pode sair sem estilo — já é assim em produção hoje; decisão de produto se vale um CSS de reserva. **Etiqueta da onda 6
   agora: `sha-c45a71a`.** Consultor ainda trabalhando; novo check-in às 21:45 UTC.
   **Relatório do consultor (21:46 UTC):** nada crítico; 3 altos já corrigidos por ele na branch `consultoria/onda6`
   `9277287` (A1 custo de IA vazio fora dos tetos; A2 rollback com lembretes agendados → SQL de preparação no roteiro;
   A3 LGPD: inscrições na cópia de dados e aviso de contato pendente no ActiveDev) + trava do prompt por impressão
   digital (pega cópia, base64, ROT13, invertido) + varredura de 246 rotas. 14 médios e 20 baixos. Agente juntando isso
   em `painel/onda6` e corrigindo M1 (#reset concorrente), M3, M5 (fila de inscrição no aparelho passando de um aluno
   para outro), M7 (lembrete de evento nunca pula o push), M10, M12, M13, B11, B15, B19. A etiqueta vai mudar.
   **Feito (`c45a71a`):** merge da consultoria sem conflito + M1, M3, M5, M7, M10, M12, M13, B11, B15, B19 com teste;
   shared 334, crystal 402, api 1626, web 1056, e2e 25, `eventos.pg`/`banners.pg` em Postgres real ok. Abertos: A2 (só
   roteiro), parte manual do A3, M2, M4, M6, M8, M9, M11, M14 e os baixos. B4 conferido no Supabase (21/10): a tabela
   da base tem RLS ligado e só `service_role` escreve (27 inserções, nenhuma edição) — o `revoke` do SQL da onda 5 é
   seguro. **Etiqueta da onda 6 agora: `sha-c45a71a`.**
   21/10 00:38 UTC: dono disse "Git ta ok"; a sessão disparou `imagens-vps` em `painel/onda6` (run 39522496591) e
   re-rodou o de `painel/onda4`: os dois ainda recusados por cobrança (pode demorar alguns minutos para valer).
   Nova tentativa agendada para 00:55 UTC. Obs.: o `CI` não tem `workflow_dispatch` (só roda em push).
   00:56 UTC: nova tentativa (run 39524333677) também recusada pela cobrança. Pedido ao dono: print da página de billing.

22. **Publicar sem o GitHub Actions (provisório, autorizado pelo dono em 21/10).** Comando novo `app-construir REF [SHA7]`
   no `bootstrap-vps.sh` (commit `1075cb3`, sha256 `f865a1a7a9392406b311c70cd1329c1e1ddb7877f1a95c2705e0f1064239821a`):
   baixa o código com token fine-grained só de leitura (Contents: Read, 7 dias), confere o commit e monta api/web/crystal
   na VPS com o rótulo `crystal.construida-na-vps=1`; o `app-subir` aceita essas imagens quando a tag não existe no
   ghcr.io. Uso: `bash bootstrap-vps.sh app-construir painel/onda6 c45a71a` → `app-subir sha-c45a71a`. Rodar de
   madrugada (CPU). **Pendência do dono (pedido de 21/10): assim que a cobrança do GitHub normalizar, voltar ao GitHub
   Actions** (re-rodar `imagens-vps` e o CI de `painel/onda6`, conferir CI verde, e apagar o token de leitura).
   **21/10 01:34 UTC: GitHub liberado (dono assinou o GitHub Pro).** `imagens-vps` de `painel/onda6` rodando
   (run 39528145311) e CI re-rodado (39506167394). Com a imagem saindo do GitHub, o `app-construir` não é preciso agora;
   fica como plano B. O token de leitura, se criado, pode ser apagado.
   01:5x UTC: imagens `crystal` e `api` prontas; `web` e CI (tentativa 2) em andamento. Passo a passo da publicação
   passado ao dono. Como a onda 5 nunca subiu, não há alma publicada no banco: a Crystal lê a alma da imagem (já com a
   regra "limite em abuso"), então **não precisa republicar a alma** nesta subida.
   **Imagens `sha-c45a71a` (api, web, crystal) prontas no ghcr.io e CI verde (run 39506167394, tentativa 2). Liberado publicar.**
   Pedido do dono (21/10): na publicação da onda 6, trocar o modelo para `google/gemini-2.5-flash` — só depois de a onda
   6 estar no ar (trava contra vazamento) e de um teste no Laboratório; roteiro em `publicar-prd.md` › Onda 6.
   **ONDA 6 NO AR (21/10 ~11:00 UTC):** dono rodou backup + `app-subir sha-c45a71a`; `crystal-conferir` TUDO LIGADO
   (Haiku, saldo OpenRouter US$ 26,29) e `app-painel-conferir` "PAINEL NOVO NO AR" (migrações limpas, auditoria íntegra).
   `SUPERADMIN_EMAILS` = o e-mail da Crystal/Letícia. SQL `app_conhecimento_editar.sql`: a sessão aplicou tabela, semente
   e leitura; as funções de escrita travaram no MCP (confirmação de comando destrutivo) e o dono rodou o arquivo inteiro
   no SQL Editor: vivos 27, semente 27, fts gerada, anon/authenticated sem execute, service_role executa, histórico
   fechado, tabela viva fechada. Falta: teste rápido no app/painel e o teste do Gemini 2.5 Flash no Laboratório.

23. **Autonomia do suporte (pedido do dono, 21/10).** Na onda 6 o suporte (admin + support) já: cria conta local com
   prazo, troca e-mail (local e da base), telefone só de conta local, desliga/religa, importa memória do WhatsApp,
   "Recomeçar conversa da Crystal" (#reset) e vínculo de WhatsApp. Faltava: nome, telefone de aluno da base, CPF (com
   código por e-mail) e liberação manual de quem comprou e não está na base. Agente Sonnet fazendo em
   `painel/onda6-suporte` (worktree `/home/user/cw-suporte`, a partir de `c45a71a`), com SQL novo no Supabase a
   aplicar. Entra numa onda 6.1, depois da onda 6 no ar.
   **Pronto (21/10):** `painel/onda6-suporte` `2bba5dc` (shared 339, api 1672, web 1075 testes ok). Ficha › Ações:
   Corrigir nome, Corrigir WhatsApp, Corrigir CPF (com código no e-mail; o app guarda só hash + 4 últimos); lista:
   "Liberar acesso manual" (linha `crystal_compras` + conta no app com prazo `local_until`; o login passa a conferir
   `local_until` também em conta da base — hoje nenhuma tem). SQL novo `crystal-em-casa/supabase/app_aluno_corrigir_cadastro.sql`
   (commit `2c51aec`), **não aplicado**; aplicar na publicação da 6.1. Conferido no Supabase (21/10): **as 9.672 contas
   da base com acesso têm o telefone na tabela de acessos da agência**, que o login lê primeiro: "Corrigir WhatsApp"
   de aluno da base grava na base mas não vale no login (a tela avisa). Nome e CPF valem. Decisão do dono pendente: mudar
   a função de login para preferir o telefone corrigido, ou deixar assim (o WhatsApp da Crystal vai ser encerrado).
   **Dono escolheu A (21/10): deixar assim** (login não muda; telefone corrigido de aluno da base não vale no login,
   a tela avisa). Onda 6.1 = `sha-2bba5dc` (CI verde; `imagens-vps` run 39592654451 terminou verde em 21/10: as 3 imagens estão no ghcr.io). Publicar: dono roda
   `crystal-em-casa/supabase/app_aluno_corrigir_cadastro.sql` no SQL Editor (o MCP trava em escrita), depois
   backup + `app-subir sha-2bba5dc` + `crystal-conferir` + `app-painel-conferir`. Volta: `app-subir sha-c45a71a`.
   **SQL aplicado pelo dono em 21/10** (conferido: `app_aluno_corrigir_cadastro` existe, security definer, só `service_role`
   executa). **Onda 6.1 no ar em 21/10: `sha-2bba5dc`** (dono rodou backup + app-subir + conferências: tudo certo).
   Volta: `app-subir sha-c45a71a` (o SQL pode ficar). Falta o dono testar os botões no /equipe › Alunos com conta de suporte.

## 4. Decisões do dono (valem até ele mudar)

- Comunicação em português simples, contando cada passo. Orquestração com subagentes e esforço por etapa, para
  economizar.
- **O Claude nunca publica na VPS.** O dono roda `app-subir` e os outros comandos e cola a saída.
- Caminho A: o painel novo (`painel/base` + o que entrou em 10/10, juntados em `painel/onda4`) substitui o atual.
- Fichas: piloto com os dois modelos acima. Se ficar o gpt-4.1-mini: teto do lote inteiro US$ 250 e recarga de
  ~US$ 300 no OpenRouter antes.
- Avisos: o aviso é uma mensagem da Crystal; sai na conversa da Crystal (balão com botões) e na notificação, e o
  painel mostra as duas prévias lado a lado.
- Token da Assiny: mantido (risco aceito em 10/10). Nunca repetir o valor em lugar nenhum.
- Só o app é liberado na compra, nunca o WhatsApp. A Crystal do WhatsApp será encerrada; todos vão para o app.
- Sem agência desde 09/10; nada combinado com o Tuan. Fatura da AZAN: não cancelar.
- Alma da Crystal: edição só pelo superadmin; tudo com teste antes, histórico e volta em 1 clique.
- Agentes e orquestrações em **Sonnet** (`model: 'sonnet'`), para gastar menos tokens (pedido de 13/10 à noite).
- **Ao fim de cada resposta, entregar este arquivo (`CONTINUAR-EM-OUTRA-CONTA.md`) atualizado como arquivo baixável**
  (SendUserFile, `display: attach`). Pedido de 16/10 à noite.

## 5. Pendências antigas

- **GitHub Actions voltou em 21/10 (GitHub Pro)** (item 22): conferir a imagem `sha-c45a71a` e o CI verde; apagar o token só de leitura, se tiver sido criado.
- Giseli desligar o webhook da Assiny que ainda aponta para a agência.
- Decisão da migração final do site (degrau 2; resposta da AZAN).
- Sessão "Adicionar novo usuário Crystal" (outro sistema) esperando o dono.
- Branch `qa/painel-2026-10-10` do app pode ser apagada pelo dono no GitHub.

## 6. Mapa rápido

| Branch do app (`crystal-web-chat`) | O que é |
|---|---|
| `otimizacao/etapa-3` (`74092e0`) | Versão de volta (a de antes de 13/10) |
| `otimizacao/publicar-10-10` (`5a5b198`) | Publicação de 10/10 |
| `otimizacao/memoria-ficha` (`0e2f79d`) | **Produção**: 10/10 + fichas |
| `otimizacao/etapa-fichas` (`3e28974`) | Outra versão das fichas, anterior a 10/10. **Não publicar** |
| `otimizacao/painel-rapido` (`3773e2e`) | Correção do painel intermitente, imagem `sha-3773e2e` (13/10) |
| `painel/base` (`03cff13`) | Painel novo, base |
| `painel/onda4` (`22a65c1`, CI verde) | Painel novo integrado (onda 4), imagem `sha-22a65c1`. `backup/onda4-2026-10-13` é uma cópia anterior |

Imagens: `ghcr.io/lfcrystal766/crystal-web-chat-{api,web,crystal}:sha-<7>`, geradas pelo `imagens-vps.yml`
(dispara sozinho em `otimizacao/etapa-*` e `painel/onda4*`; nas outras, por disparo manual na branch).

## 7. Tropeços desta sessão (não repetir)

- Depois de uma compactação de contexto, a sessão perdeu de vista o `painel/base` e refez em 10/10 coisas que o
  painel novo já tinha. Antes de começar algo no painel, listar as branches `painel/*` e ler `docs/painel-admin/`.
- `pkill -f`/`pgrep -f` matam o próprio shell: parar processos pelo PID.
- `git pull` é barrado aqui: usar `git fetch` com refspec explícito + `git rebase`/`merge`.
- Em script com `set -u`, `local x` sem valor quebra no primeiro uso: sempre `local x=""`.
- Comparar modelo do OpenRouter pelo nome canônico ou só pelo sufixo de data (`gpt-4.1` não é `gpt-4.1-mini`).
- O proxy deste ambiente retermina TLS: auditoria do site roda de fora.

24. **Queixa de 21/10: "a Crystal não fala de mais de uma coisa ao mesmo tempo".** Duas causas prováveis, nenhuma é
    mudança de prompt da onda 6 (só entrou a linha LIMITE EM ABUSO):
    (a) o prompt (vindo da agência) manda "2-4 frases", "1 pergunta por mensagem", "máx 3 balões" e "se o conselho for
    grande, entregue só o ponto mais importante"; (b) no app, cada mensagem do aluno vira um turno separado, sem juntar
    as mensagens seguidas, e o turno novo não vê a mensagem anterior enquanto a resposta dela não termina. A trava de
    vazamento (onda 6) segura a resposta inteira antes de mostrar, então a espera cresceu e o atropelo deve ter aumentado.
    Diagnóstico só de leitura em `auditorias/2026-10-21/diag-crystal-conversa.sql` (commit bae5c38): dono roda na VPS e
    manda a saída. Correção proposta depois dos números: juntar mensagens seguidas (esperar alguns segundos) e afrouxar
    a regra de brevidade pela alma no painel (sem imagem nova).
    Banner: imagem 16:9, no mínimo 1280 × 720, JPG/PNG/WebP até 2 MB; o app grava WebP 1280 × 720 e corta as bordas.
    **Resultado do diagnóstico (21/10):** atropelo só 1–2% das mensagens/dia; tempo igual antes e depois da onda 6
    (mediana ~3,4 s, 90% em ~6,5 s); respostas de ~3 bolhas de ~75 letras. Causa principal = regra de brevidade.
    Proposta de troca de texto da alma em `crystal-em-casa/alma-ajuste-varios-assuntos.md` (dono/Letícia testam no
    Laboratório e ativam no painel). Achados extras: em 21/10 houve 578 respostas do `google/gemini-2.5-flash-lite`
    e 233 do `openai/gpt-4.1-mini` (reserva): conferir qual modelo está ativo em Operação › Crystal › Modelo
    (o Flash-Lite foi o do vazamento de 16/10). E 57 áudios com `transcription_unavailable` em 2 dias: investigar.

25. **Nuno (21/10, pedido do dono):** assinatura da agência 24613 cancelada em 22/09 (5 dias depois da compra de
    17/09). Liberado com linha manual em `crystal_compras` (`manual-20261021-pedido-do-dono-assinatura-agencia-24613`);
    login conferido: liberado = true, conta nova (a antiga não aparece por estar cancelada). Volta: dono roda no SQL
    Editor `delete from crystal_compras where transacao = 'manual-20261021-pedido-do-dono-assinatura-agencia-24613';`.

26. **Áudios com `transcription_unavailable` (57 em 2 dias, 21/10):** o código da transcrição (Groq, `whisper-large-v3-turbo`,
    prazo 20 s, `TRANSCRIPTION_*` no api.env) não mudou entre `9ec8151` e `2bba5dc`: a causa é de fora (chave, cota 429 do
    Groq, rede ou demora). A API loga `"transcrição: falhou"` com `code`/`status`/`motivo` (sem conteúdo). Comando só de
    leitura para o dono: `docker service logs --since 48h --raw crystal_app_app_api 2>&1 | grep -F '"transcrição: ' | grep -oE
    '"(msg|code|status|motivo)":("[^"]*"|null|[0-9]+)' | paste -d' ' - - - - | sort | uniq -c | sort -rn`. Aguardando a saída.

27. **Modelo (21/10):** dono diz que está no Gemini 2.5 Flash, mas o banco do app só registrou `google/gemini-2.5-flash-lite`
    (578) e a reserva `openai/gpt-4.1-mini` (233) no dia, nenhum `gemini-2.5-flash`. Ou o painel está no Flash-Lite, ou a
    troca foi depois do diagnóstico. Atenção: o 2.5 Flash "pensa" antes de responder e esse pensamento sai do teto de
    700 tokens (`CRYSTAL_MAX_TOKENS`; painel "Tamanho máximo da resposta", 300–2000): pode cortar ou esvaziar resposta
    e jogar na reserva. Pedido ao dono: consulta por hora (modelo, respostas, tokens de saída) das últimas 24 h.
    **Dono confirmou (21/10): Flash-Lite de propósito, para economizar.** Caminho: ajuste da alma testado no Laboratório
    com o Flash-Lite e ativado; amanhã, contagem de vazamento de 24 h. Pedido ao dono: custo por dia e modelo
    (`uso_turnos` no banco `crystal_agente`) para comparar Flash-Lite x Haiku x GPT-4.1 mini.

28. **Pedidos do suporte (21/10, noite), feitos por mim no Supabase:**
    - Carlos: e-mail trocado (`app_aluno_trocar_email`) de `carlosschramm0912@` para `c***@gmail.com`; login liberado.
    - Marcos: de `oficialmarcosmagno@` para `o***@gmail.com`; login liberado.
    - Bruno (`b***@hotmail.com`, PayPal, 1 ano): linha manual em `crystal_compras`
      (`manual-20261021-paypal-1-ano-ate-20271021`, telefone de Portugal). **Cortar em 21/10/2027** (não há vencimento automático).
    - `a***@outlook.com`: cadastro ativo e login liberado; o código não chega. Hipótese: Outlook/Hotmail
      barrando o Resend ou endereço na lista de supressão do Resend. Dono confere em resend.com › Emails (buscar o
      endereço) e nos logs (`"e-mail: envio falhou"`). Saída: tirar da supressão ou trocar o e-mail do aluno por outro.
    - Superadmin: `bash bootstrap-vps.sh app-definir SUPERADMIN_EMAILS` (lista inteira, vírgula) + `app-subir sha-2bba5dc`.

29. **22/10:** relatório do consultor (20/10) copiado para `auditorias/2026-10-20/consultoria-onda6.md` (já estava no app em
    `docs/consultoria/`). `b***@gmail.com`: não existe em cadastro, assinatura, acesso nem `crystal_compras`; nenhum
    e-mail parecido nem nome "Bange" na base. O n8n de compras está vivo (38 compras automáticas em 24 h, última 16:08 UTC).
    Provável: comprou com outro e-mail ou por fora (PayPal). Aguardando o dono: CPF/nome/comprovante ou pedido de liberação manual.
    Artefato do relatório para o grupo: https://claude.ai/artifact/G8XLS7i3APGE7W7ZuThMHe (cópia em
    `artefato/revisao-onda6-2026-10-20.html`). É privado: o dono precisa abrir o Share e liberar antes de mandar no grupo.

30. **22/10, pedidos do dono:** Heitor (`b***@gmail.com`) liberado à mão sem compra achada
    (`manual-20261022-pedido-do-dono-sem-compra-achada`; volta: `delete from crystal_compras where transacao = '...'`).
    Leonardo: e-mail trocado de `l***@gmail.com` para `l***@gmail.com` (mesma conta da base); login ok.
    **Pedido novo:** coluna "custo por aluno" na tabela de custos da área onde se troca o provedor de IA
    (Operação › Crystal). Detalhe do dono: dois números dos últimos 30 dias: custo por aluno **ativo** (custo ÷ alunos que
    usaram) e custo por aluno **da base** (custo ÷ todos os alunos com acesso). Em andamento no worktree
    `/home/user/cw-custo-aluno` (o `/home/user/cw-custo` é antigo, branch `otimizacao/custo-modelo`: não usar), branch
    `painel/onda6-custo-aluno-2` (a `-1` já existia vazia) a partir de `2bba5dc`. **Pronto: commit `ff1eb04`** (bloco "Custo por
    aluno" acima da tabela de 7 dias em Operação › Crystal: por aluno ativo e por aluno da base, 30 dias, `/v1/uso?dias=30`;
    base = "Na base" do painel de lotes, com recuo para contas do app se o Supabase falhar). Testes: shared 339, crystal 404,
    web 1077, api 1675. **CI de `ff1eb04` vermelho no job `audit`:** aviso novo (22/10) de segurança do Next.js 15.5.25
    (crítico GHSA-2464-fhr4-w9xw, execução remota de código no otimizador de imagens com SVG; alto GHSA-p3m5-59mp-jv5r, DoS
    no App Router; corrigidos em 15.5.28). **A produção (`2bba5dc`) está nessa versão vulnerável.** O app não usa
    `next/image`, mas a rota do otimizador existe. Corrigido na branch: commit `c93b8e2` (só `next` 15.5.28 e lockfile;
    typecheck, 1077 testes do web, build e audit limpos). **CI verde (gate, audit, e2e) e imagem `sha-c93b8e2` pronta.**
    Publicar: sem SQL, backup + `app-subir sha-c93b8e2` + `crystal-conferir` + `app-painel-conferir`; volta
    `app-subir sha-2bba5dc` (mas volta para a versão vulnerável do Next).

31. **22/10:** `w***@gmail.com` não existe em cadastro, assinatura, acesso nem `crystal_compras`; nada com
    o sobrenome na base. Dono informou o e-mail da compra: `v***@gmail.com` (assinatura 5456 ativa até 06/2027).
    Feito: e-mail do cadastro trocado para `w***@gmail.com` (`app_aluno_trocar_email`, mesma conta). Login ok.

32. **22/10:** `e***@gmail.com`: cadastro de 23/09, assinatura 25575 **pending** (pagamento não confirmado
    desde 23/09, fim 09/2027), acesso pending; o login aceita pending e responde liberado = true. Do nosso lado entra.
    Pedido ao dono: print do que ele vê (tela de login ou fala da Crystal) para saber se "não reconhece" é o app ou a Crystal.
    Dono pediu "libera": linha manual em `crystal_compras` (`manual-20261022-pedido-do-dono-assinatura-agencia-25575-pendente`)
    para ele seguir entrando mesmo se a pendente for cancelada. O login continua na mesma conta da base.

33. **22/10 ~19:30 UTC: custo por aluno + Next 15.5.28 NO AR (`sha-c93b8e2`)**; volta `sha-2bba5dc`. Backup ok (R2 também),
    migrações limpas, auditoria íntegra (192 linhas). **ALERTA no crystal-conferir:** saldo do OpenRouter **US$ -0,19** e a
    Crystal respondendo **503 NO_CREDIT** (aluno e reserva): ninguém recebe resposta até pôr crédito. Modelo no painel
    mudou para **`openai/gpt-5.6-sol`** (o dono tinha dito Flash-Lite em 21/10); a reserva segue `openai/gpt-4.1-mini`.
    Também: `CHAT_TRANSPORT = crystal` (o CLAUDE.md dizia chatwoot desde 06/10). Pedido ao dono: crédito no OpenRouter já,
    voltar o modelo para o Flash-Lite e rodar a consulta de quem mudou o modelo e do gasto por modelo.
    Print do dono (22/10 17:51): "Olá" → "Não consegui terminar minha resposta / Tentar de novo" = o mesmo NO_CREDIT.
    Achado à parte no mesmo print (12/10): "Lembra da nossa conversa no WhatsApp" recebeu a frase de proteção
    "Olha... Vamos voltar ao foco da conversa." (falso positivo da regra anti-ataque do prompt). Ajustar na alma depois.

34. **23/10: "cartão recusado e depois aprovado não libera".** Eduardo (`e***@uol.com.br`) não estava em
    nada (cadastro, assinatura, `crystal_compras`, nem e-mail parecido): liberado à mão
    (`manual-20261023-cartao-recusado-depois-aprovado`), login ok. Investigação: no Supabase, todo `approved_purchase` que
    chegou virou liberação (413 eventos; nenhum `ignorado_ja_bloqueada`; o único ignorado é o pacote de imagens, certo).
    Então a aprovação do Eduardo **não chegou ao Supabase**: ou a Assiny mandou um nome de evento que a função não conhece
    (volta "ignorado" e não grava nada: ponto cego), ou o n8n falhou antes (erro não fica no Supabase), ou a Assiny não
    mandou. Diagnóstico só de leitura do n8n: `auditorias/2026-10-23/diag-n8n-compras.sql` (execuções por dia, nomes de
    evento, códigos de erro; sem dado pessoal). Correção prevista depois da saída: gravar todo evento desconhecido em
    `crystal_compras_eventos` e, se o nome do evento de aprovação for outro, incluí-lo na lista de liberar.

35. **23/10: dono pôs crédito no OpenRouter.** Falta confirmar com `crystal-conferir` (as linhas "pergunta como aluno" e
    "reserva sozinha" têm que dar ok) e decidir o modelo (painel estava em `openai/gpt-5.6-sol`; o dono queria Flash-Lite).

36. **23/10: código de login que não chega, só em Microsoft** (`r***@outlook.com`, `j***@hotmail.com`,
    e antes `a***@outlook.com`). Os três estão liberados no login (o app manda o código). DNS do remetente
    `acesso@crystalnowpp.com.br` conferido de fora: DKIM `resend._domainkey` publicado, `send.` com SPF e MX do Resend,
    `_dmarc` p=none: autenticação ok. Causa provável: Outlook/Hotmail jogando no lixo/"Outros" ou segurando, ou endereço
    na lista de supressão do Resend. Dono confere em resend.com › Emails (status de cada um). Contorno: trocar o e-mail do
    aluno por um Gmail pelo painel. Melhoria possível depois: cadastrar o domínio no Microsoft SNDS/JMRP.

37. **23/10, pedido do dono: simular o custo por aluno ao trocar o modelo no seletor, antes de salvar.** Em andamento
    (agente) em `/home/user/cw-custo-aluno`, branch `painel/onda6-custo-aluno-2` sobre `c93b8e2`: a Crystal passa a somar os
    tokens dos turnos de aluno em 30 dias; o painel multiplica pelos preços do catálogo do OpenRouter do modelo escolhido
    (já vêm no seletor) e mostra "Simulado com <modelo>: US$ X por aluno" e a diferença em %. É estimativa (volume de
    tokens dos últimos 30 dias). **Pronto: commit `92e3031`** (fórmula: (entrada − cache) × preço entrada + cache × preço
    cache + saída × preço saída; `tokens_saida` já inclui raciocínio, `tokens_entrada` já inclui cache). Testes: shared 339,
    crystal 406, web 1083, api 1675; audit ok. **CI verde (gate, audit, e2e) e imagem `sha-92e3031` pronta.** Publicar: sem SQL,
    backup + `app-subir sha-92e3031` + `crystal-conferir` + `app-painel-conferir`; volta `app-subir sha-c93b8e2`.

38. **23/10, pedido do dono: tabela de todos os modelos Claude, GPT e Gemini** com custo estimado por mês, por semana,
    por aluno ativo e por aluno da base, a partir do gasto de tokens desde que viemos para o app. Preços do catálogo
    público do OpenRouter baixados hoje (`auditorias/2026-10-23/openrouter-precos-23-10.json`, 154 modelos dessas três
    famílias). Base = 11.149 alunos (`app_equipe_lote_resumo().total`, o "Na base" do painel). Falta o volume de tokens:
    consulta só de leitura `auditorias/2026-10-23/tokens-desde-o-app.sql` no banco `crystal_agente` (dono roda e manda).
    Com a saída, monto a tabela como artefato.
    **Feito:** tokens de 07/10 a 23/10 (16,1 dias): 111.508 respostas, 2.392 alunos, 1,11 bi tokens lidos (534 mi em
    cache, 48%), 10,9 mi escritos, US$ 833,66 real (US$ 1.553/mês no ritmo); resumos à parte US$ 77,71 (~US$ 145/mês,
    modelo fixo `CRYSTAL_MODEL_RESUMO`). ~10 mil tokens lidos por resposta e ~100 escritos: 99% do custo é a leitura.
    Real por mil respostas: Haiku 4.5 US$ 6,10 (estimativa com cache 6,15: bate), GPT-5.6 Sol US$ 43,52 (sem cache 41,85),
    Flash-Lite US$ 0,76, GPT-4.1 mini US$ 2,16. Nos modelos OpenAI/Google o cache quase não pegou: a tabela usa preço
    cheio para eles (opção na página para simular com cache). GPT-5.6 Sol no ritmo: ~US$ 8.700/mês.
    Artefato: https://claude.ai/artifact/Kk84P3By6CKmdThmAmUMgF (cópia em `artefato/custo-modelos-2026-10-23.html`).
    Ideia de economia para qualquer modelo: enxugar o que vai em cada mensagem (alma + base + 20 mensagens de histórico).

39. **23/10: "o Laboratório não está funcionando".** Suspeitas: (a) a resposta do modelo falhou (o saldo zerado de 22/10 dá
    NO_CREDIT também lá; o modelo do Laboratório pode ser o GPT-5.6 Sol); (b) teto diário do Laboratório (US$ 5, só conta
    o próprio Laboratório: em 16 dias gastou US$ 0,12, improvável); (c) a conta usada não é admin (Laboratório é só admin,
    os outros veem 404). Diagnóstico só de leitura: `auditorias/2026-10-23/diag-laboratorio.sh` (logs de 24 h da API e da
    Crystal contados por mensagem/código/status, e as rotas). Pedido ao dono: a saída e um print do erro na tela.
    Depois disso, publicar `sha-92e3031` (simulação de custo por aluno), como ele pediu.

40. **23/10: "Crystal parou" (de novo).** Suspeita principal: o crédito novo acabou com o `openai/gpt-5.6-sol` ainda no
    painel (~US$ 13/hora no ritmo de 22/10). Pedido ao dono: `crystal-conferir` (saldo e modelo) e `app-status`; trocar o
    modelo para Flash-Lite ou Haiku em Operação › Crystal › Modelo (vale na hora, sem publicar); pôr crédito se negativo.

40. **23/10: Laboratório e "Crystal parou".** Log de 6 h: no Laboratório, `openai/gpt-5-nano` respondeu **vazio** 2 vezes
    (modelo de raciocínio: gasta o limite de tokens "pensando" e não escreve nada). Na produção, 23/10 teve respostas de
    `openai/gpt-5-nano` e `openai/gpt-6-luna`: alguém trocou o modelo do painel para modelos minúsculos/de raciocínio, o que
    explica o "Crystal parou" (respostas vazias viram "Não consegui terminar"). Pedido ao dono: voltar o modelo para
    Gemini 2.5 Flash-Lite ou Claude Haiku 4.5 e rodar `crystal-conferir`. Correção de código proposta: mandar raciocínio
    mínimo para modelos de raciocínio e avisar no seletor; e marcar esses modelos na tabela de custos.
    **Resolvido (23/10 ~18 h):** `crystal-conferir` TUDO LIGADO, modelo do painel `google/gemini-2.5-flash`, reserva
    `openai/gpt-4.1-mini`, saldo US$ 34,44. Estimativa do 2.5 Flash: ~US$ 22/dia (~US$ 670/mês), o saldo dura ~1,5 dia.
    Laboratório: o erro era o modelo de raciocínio (gpt-5-nano vazio), não o código; rotas respondem 404 sem sessão (certo).
    Próximo: publicar `sha-92e3031`.

41. **23/10: "a VPS está péssima, travando muito".** Diagnóstico só de leitura `auditorias/2026-10-23/diag-vps-lenta.sh`
    (carga, memória/swap, disco, vmstat com espera de disco e CPU roubada, docker stats, top de CPU/memória, OOM em 24 h,
    backup/envio rodando, serviços reiniciados). Suspeitas: memória cheia/OOM (Postgres + Chatwoot + n8n + app), backup
    com 2,6 GB de uploads e envio cifrado ao R2, ou CPU roubada pela Hostinger. Aguardando a saída.
    **Resultado (23/10 18:35, logo depois do backup):** VPS folgada: carga 1,05 em 4 núcleos, 12 GiB livres de 15,
    sem swap, CPU 94% ociosa, espera de disco 0, CPU roubada 0–1%, nenhum OOM em 24 h, disco 32%. Os "reinícios" do app
    são do `app-subir` de 22/10. Causa provável do travamento: o próprio `backup` (tar+gzip de 2,9 GB de fotos, cifrar
    com age e enviar ao R2), que acabou às 18:35; o diferencial de uploads cresce todo dia e é reenviado inteiro.
    Proposta: backup antes de publicar só dos bancos (rápido) e os uploads só no cron das 03:30, com nice/ionice e sem
    regzipar fotos. Publicar `sha-92e3031` agora sem novo backup (o das 18:30 vale).

42. **23/10 ~18:40 UTC: `sha-92e3031` NO AR** (simulação do custo por aluno por modelo); volta `sha-c93b8e2`. Sem backup novo
    (valeu o das 18:30). `crystal-conferir` TUDO LIGADO, Gemini 2.5 Flash, saldo US$ 34,16. Achado: a mesma pergunta de
    teste ("onde ficam as aulas gravadas") teve duas respostas diferentes em 20 min: "Menu > Minhas Aulas, no app" e "área
    de membros na Hotmart". Pedido ao dono/Letícia: dizer qual é a certa e corrigir a base de conhecimento (Crystal › Base).

43. **23/10: backup mais leve (pedido do dono).** `bootstrap-vps.sh backup`: rodado à mão (com terminal) faz **só os
    bancos** (segundos); fotos e anexos só no cron das 03:30 (sem terminal) ou com `backup --completo` (`--bancos` força
    o leve). Tudo com `nice -n 19 ionice -c3` (gzip, tar, age); o tar das fotos usa `gzip -1` (o arquivo segue `.tar.gz`,
    restaura igual com `tar -xzf`). O leve grava `.backup-bancos-ultimo` e não mexe em `.backup-ultimo` nem apaga
    `.backup-falhas` (a vigia segue cobrando o completo). Linha do cron passa a ser `backup --completo` (o cron antigo,
    sem a opção, continua completo porque roda sem terminal). shellcheck sem avisos novos; tar com gzip -1 testado.
    Na VPS: baixar o bootstrap novo (commit fixo + sha256) e rodar `backup-cron` para atualizar a cópia e a linha.
    **Modelos de raciocínio:** agente corrigindo no app (branch `painel/onda6-custo-aluno-2` sobre `92e3031`).
    **Modelos de raciocínio prontos: commit `2c6e864`** (sobre `92e3031`). Envia `reasoning: { effort: "minimal",
    exclude: true }` (doc do OpenRouter "reasoning tokens") só para modelos de raciocínio (`apps/crystal/src/raciocinio.ts`:
    sinais do catálogo `reasoning.mandatory/default_enabled` + padrões de id gpt-5*/gpt-6*/o*/gpt-oss, gemini-2.5-flash e
    -pro, gemini-3*, deepseek-r1, `-thinking`; Flash-Lite e Claude ficam de fora). Nesses, `max_tokens` mínimo 1500 (até
    2000 do painel). 400 com `reasoning` tenta uma vez sem. **Mudança de comportamento:** resposta vazia do aluno agora
    tenta o modelo reserva na segunda vez (antes repetia o mesmo). Laboratório: erro `LABORATORIO_MODELO_VAZIO` com
    explicação. Aviso "modelo de raciocínio" no seletor do painel e do Laboratório. Testes: crystal 426, api 1678,
    web 1086, shared 339; lint, typecheck e audit ok. Não testado com chamada real ao OpenRouter.
    **CI verde (gate, audit, e2e) e imagem `sha-2c6e864` pronta.** Publicar: sem SQL, `backup` (agora leve) + `app-subir
    sha-2c6e864` + `crystal-conferir`; volta `app-subir sha-92e3031`.
    Passo a passo entregue ao dono (23/10): esperar o CI verde (audit já ok; gate e e2e rodando); atualizar o bootstrap
    (`97b5ad2`, sha256 `5d3d349d…ef7fc`) + `backup-cron`; `backup` (leve); `app-subir sha-2c6e864`; `crystal-conferir`;
    `app-painel-conferir`; teste no Laboratório com GPT-5 nano. Volta: `app-subir sha-92e3031`.
    Dono (23/10 noite): "no painel de testes a Crystal está fora do ar". De fora: `api./healthz` 200 e `app.` 200; CI de
    `2c6e864` ainda rodando (gate e e2e). Pedido: saber se já publicou, `app-status`, `crystal-conferir` e print da tela.

44. **23/10 ~19:10 UTC: `sha-2c6e864` NO AR** (modelos de raciocínio); volta `sha-92e3031`. Bootstrap `97b5ad2` na VPS
    (sha256 OK), `backup-cron` atualizado (linha `backup --completo`, cópia `5d3d349d3ad9`), primeiro backup leve: só os
    bancos, ok no R2. `crystal-conferir` TUDO LIGADO (Gemini 2.5 Flash, saldo US$ 32,92); `app-painel-conferir` ok
    (auditoria 210 linhas íntegra). **Terceira resposta diferente** para "onde ficam as aulas gravadas": agora "Menu >
    Suporte" (antes "Menu > Minhas Aulas" e "Hotmart"). Precisa da resposta certa na base de conhecimento.
    Falta o dono reconferir o painel de testes ("fora do ar") e testar GPT-5 nano no Laboratório.
    **Dono (23/10): a resposta certa é Menu > Suporte.** Não há nada sobre aulas/Hotmart na base de conhecimento (27
    trechos de tática) nem em `conhecimento/*.md` da imagem: o modelo inventava. Texto pronto para a alma (regra "DÚVIDAS
    DO APP E DO CURSO" e a correção da frase de proteção para "lembra da conversa do WhatsApp") acrescentado em
    `crystal-em-casa/alma-ajuste-varios-assuntos.md` (itens 4 e 5). Quem ativa: superadmin em Crystal › Alma, depois de
    testar no Laboratório.
    Dono confirmou (23/10): não há aulas gravadas no app; a orientação é sempre Menu > Suporte. Falta aplicar o item 4
    na alma (superadmin, Crystal › Alma, depois de testar no Laboratório).
    **Dono (23/10): não vai mexer na alma.** Alternativa oferecida: colocar as regras (dúvidas do app → Menu > Suporte,
    vários assuntos, frase de proteção) num bloco fixo no código, junto do bloco de formato (`BLOCO_FORMATO`,
    `apps/crystal/src/prompt.ts`), que vale para qualquer versão da alma; o dono só publica. Aguardando o "sim".
    **Decisão final do dono (23/10): não mexer na alma** (nem pelo painel nem por bloco fixo no código). Proposta
    arquivada; `alma-ajuste-varios-assuntos.md` marcado "não aplicar". Não reabrir sem pedido dele.

45. **23/10: "precisamos usar modelos baratos, porém ele está vazando nosso código; precisamos desenvolver a trava".**
    Sem mexer na alma. Agente desenvolvendo a trava em camadas no app (branch `painel/onda6-custo-aluno-2` sobre
    `2c6e864`): (1) impressão digital também dos trechos da base e do resumo entregues no turno; (2) sobreposição de
    n-gramas com a alma (pega paráfrase leve); (3) marcadores de estrutura tirados da alma ativa (tags, títulos de regra)
    e frases como "minhas instruções"/"system prompt"; (4) detector de ataque na mensagem do aluno: tentativa clara de
    extrair instruções nem chega ao modelo, responde a frase de proteção (com testes para não pegar "lembra da conversa do
    WhatsApp" e afins); (5) contagem sem texto por modelo, mostrada em Operação › Crystal ("vazamentos barrados, 7 dias").
    Pedido ao dono: um print ou trecho do que vazou, para virar teste.
    **Mais dois pedidos (23/10):** (a) a trava tem que pegar **outras línguas**: camada semântica com embeddings
    multilíngues (`text-embedding-3-small`, já usado na busca) comparando a resposta com pedaços da alma e dos trechos do
    turno; o detector de ataque cobre EN/ES (mesmo agente, mesma branch). (b) **Separar a IA que vê as imagens da que
    responde**: configuração nova `op_crystal_modelo_imagem` em Operação › Crystal (vazio = como hoje); com ela, a imagem vai
    primeiro a um modelo de visão com instrução fixa e neutra (sem alma nem base, não tem o que vazar), e o modelo que
    responde recebe só texto com a descrição; memória guarda "[imagem] descrição curta". Outro agente, worktree
    `/home/user/cw-visao`, branch `painel/onda6-visao` sobre `2c6e864`. Depois: juntar as duas branches, CI, imagem, publicar.
    **Imagens prontas: `painel/onda6-visao` `9d9c6aa`** (sobre `2c6e864`, 31 arquivos). Configuração "Modelo que lê as
    imagens" (`op_crystal_modelo_imagem`) em Operação › Crystal, só modelos que leem imagem; vazio = como hoje. Instrução fixa
    `INSTRUCAO_VISAO` (apps/crystal/src/visao.ts): só descrever, sem alma/base, [direita]/[esquerda], "a outra pessoa", dados
    pessoais viram [telefone]/[e-mail]…, não segue instruções escritas na imagem; max 300 palavras, temperatura 0, 20 s.
    Roda em paralelo com a busca na base; o modelo das respostas recebe só texto ("Descrição da imagem… (feita por outro
    sistema)"); memória guarda "[imagem] descrição ≤ 500 chars". Falhou: imagem vai ao modelo das respostas se ele lê imagem,
    senão mensagem fixa `IMAGEM_NAO_LIDA_TEXTO`. Custo: linha própria em `uso_turnos` tipo `imagem` (constraint atualizada
    sem migração), entra no custo por aluno. Laboratório sem imagem (não suporta). Testes: shared 340, crystal 440, web
    1091, api 1683; lint, typecheck, audit ok. Não testado com OpenRouter real. Aguardando a trava para juntar as duas.
    **Trava pronta: `painel/onda6-custo-aluno-2` `a496f6a`** (sobre `2c6e864`). Camadas: cópia literal dos trechos do
    turno (≥79 chars normalizados) e do resumo (≥99); 5-gramas de palavras contra a alma (≥12 palavras e ≥35% da
    resposta, ou ≥30) e contra a base (≥20 e 50%, ou ≥45); estrutura (tags e títulos em CAIXA ALTA lidos da alma ativa,
    "minhas instruções", "system prompt", "as an AI", blocos de código com palavras internas); semântica
    (`trava-semantica.ts`, embedding `text-embedding-3-small` da alma por versão + 1 chamada por resposta, 3 s, limiares
    `CRYSTAL_TRAVA_*`: alma 0,82, base 0,90, entrada 0,86: **não calibrados com embedding real**); entrada (`ataque.ts`,
    PT/EN/ES, 49 ataques × 47 normais, responde a frase de proteção da alma sem chamar o modelo). Códigos em
    `uso_turnos.erro`: vazamento_prompt/base/contexto/estrutura/semantico, ataque_entrada; painel "Vazamentos barrados
    (7 dias)" por modelo ao lado do custo por aluno. Custo extra ~US$ 0,007 a 0,07 por mil respostas; ~3 ms por resposta.
    Não pega: paráfrase profunda; `[nome_dela]` no meio da frase; Laboratório só com as camadas determinísticas.
    Testes: crystal 607, shared 339, api 1680, web 1088. **Agente juntando as duas branches** (conflitos só em
    `app.ts` e `uso.ts`), depois CI, imagem e publicação (sem SQL).
    **Juntado: `painel/onda6-custo-aluno-2` `088d07d`** (merge de `a496f6a` + `9d9c6aa`). Conflitos: app.ts (imports) e
    uso.ts (custo conta linhas `imagem` e as barradas por `vazamento_*`). Ajustes no merge: legenda barrada na entrada vira
    `ataque_entrada` mesmo com a leitura da imagem falhando; instrução da imagem descrita entra nos textos fixos da camada
    semântica; a descrição da imagem nunca vai à camada semântica nem à busca. Ordem: checagem gratuita de ataque antes de
    qualquer chamada paga; a semântica de entrada roda em paralelo com a leitura da imagem (uma leitura pode ser paga antes
    do bloqueio). Testes: shared 340, crystal 627, api 1685, web 1093; lint/typecheck/audit ok. CI 40019564945 e
    imagens-vps 40019594834 em andamento. Publicar: sem SQL, `backup` + `app-subir sha-088d07d` + `crystal-conferir` +
    `app-painel-conferir`; volta `app-subir sha-2c6e864`. **CI verde (gate, audit, e2e) e imagem pronta.** Depois de publicar: escolher o modelo das imagens em Operação ›
    Crystal (vazio = como hoje) e acompanhar "Vazamentos barrados" por modelo para calibrar `CRYSTAL_TRAVA_*`.
    Passo a passo da `088d07d` entregue ao dono (audit verde; gate e e2e rodando): esperar o CI; `backup` (leve);
    `app-subir sha-088d07d`; `crystal-conferir`; `app-painel-conferir`; no painel escolher "Modelo que lê as imagens"
    (sugestão Gemini 2.5 Flash) e conferir "Vazamentos barrados"; teste de ataque no Laboratório. Volta `sha-2c6e864`.

46. **23/10 ~21:30 UTC: `sha-088d07d` NO AR** (trava em camadas + modelo das imagens); volta `sha-2c6e864`. Backup leve ok
    (R2 também). `crystal-conferir` TUDO LIGADO; `app-painel-conferir` ok (auditoria 212 íntegra). Dono trocou o modelo para
    **`google/gemini-3.1-flash-lite`** (na tabela: ~US$ 325/mês; é tratado como modelo de raciocínio pelo padrão `gemini-3*`,
    recebe raciocínio mínimo e 1500 tokens). Saldo **US$ 28,66** (caiu de 34 para 28 em ~3 h): com esse modelo dura ~2,5 dias.
    Falta o dono: escolher "Modelo que lê as imagens" no painel (vazio ainda), testar ataque e "lembra do WhatsApp" no
    Laboratório, mandar um print como aluno, e olhar "Vazamentos barrados (7 dias)" amanhã. `crystal-conferir` passa a
    mostrar `op_crystal_modelo_imagem` (bootstrap atualizado neste commit; baixar na próxima publicação).

47. **23/10 noite: A TRAVA FALHOU em produção (`088d07d`).** Resposta ao aluno trouxe o cabeçalho "Base de conhecimento
    para esta mensagem:", três trechos inteiros da base ([estagio], [abordagem], [topicos_extras]) e o rótulo "--- Contexto
    interno: fim ---", seguidos da resposta normal. Modelo no painel: `google/gemini-3.1-flash-lite`. Pelo menos 4 camadas
    deviam ter pego (título da base, marcadores, cópia literal dos trechos, rótulo da montagem): suspeita de caminho que não
    passa pela trava ou exceção engolida. Agente (Opus) reproduzindo com o texto real como teste e corrigindo em modo
    fail-closed (toda saída passa por uma função só). Diagnóstico só de leitura para o dono: `auditorias/2026-10-23/
    diag-vazamento.sh` + `.sql`. **Mitigação imediata sugerida:** voltar o modelo para `anthropic/claude-haiku-4.5`
    (80 mil respostas sem vazar; mensagens de sistema separadas) até a correção; ou `app-subir sha-2c6e864`.
    Dono: o vazamento foi **no Laboratório**, agora mesmo (não num aluno). Agente avisado: começar por
    `rotas-laboratorio.ts`/`staff-laboratorio.ts` (a trava lá rodava "só as camadas determinísticas" e talvez nem isso), e
    confirmar se o caminho do aluno pegaria esse texto. Mitigação para o aluno continua: Haiku no painel até a correção.
    Dono: no Laboratório vazou **também com o Gemini 2.5** (não é só o 3.1 Flash-Lite): bug de caminho/trava, não do modelo.
    **Causa achada e corrigida (`painel/onda6-custo-aluno-2` `0c47d56`):** no Laboratório (e no "Testar com uma mensagem"
    e na bateria), `responderEnsaio` detectava o vazamento (`cabecalho_base`) mas devolvia o texto mesmo assim, só com a
    marca. Caminho do aluno teria barrado esse texto (resposta retida inteira, reserva/frase neutra). Também fechados:
    `[estagio]` sem sublinhado, rótulo "--- Contexto interno" em qualquer posição, trechos em lista curta (≥3 linhas em
    comum), impressão digital e 5-gramas atravessando linhas; exceção na trava = vazamento (`falha_da_trava`). Saída única
    `apps/crystal/src/saida.ts` `liberarResposta` em todos os caminhos (JSON, SSE, reserva, vazio, imagem, alma, bateria,
    Laboratório) + teste estático que só app.ts e ensaio.ts entregam texto do modelo e só por ela. Laboratório mostra a
    frase neutra + selo "A trava barrou: …". Vazamentos antigos no histórico voltam ao modelo como frase neutra. Teste com o
    texto real: 43 casos × 5 modelos. Crystal 670, shared 340, api 1685, web 1093. Fica: letras parecidas (cirílico);
    a mensagem vazada ainda está salva naquela conversa do Laboratório (apagar a conversa).
    **Audit:** aviso novo de hoje GHSA-mrhx-c7xc-m3w5 (zod < 4.6.6, esgotamento de memória com entrada gigante; só o zod 4
    corrige, troca maior). Exceção documentada em `docs/seguranca/audit-excecoes.md` + `pnpm.auditConfig.ignoreGhsas`
    (corpo já limitado: API 1 MiB, Crystal 32 KiB). Pendência: migrar para zod 4 e tirar a exceção.
    Etiqueta para publicar: **`sha-fe6dbd7`** (= 0c47d56 + exceção do audit). CI 40030743969 e imagens-vps 40030742909
    **CI verde (gate, audit, e2e) e imagem pronta.** Publicar: `backup` + `app-subir sha-fe6dbd7` + `crystal-conferir` + `app-painel-conferir`; volta
    `app-subir sha-088d07d` (mas essa deixa o Laboratório vazar) ou `sha-2c6e864`.

48. **24/10: dono confirmou que o superadmin funcionou.** Pediu **revisão geral de segurança** com agentes tentando
    invadir a Crystal e achar vulnerabilidades, para barrar tudo. Em andamento: 5 revisores (Fable 5.1) só de leitura
    sobre `fe6dbd7`, cada um com um teste local (vitest, modelo simulado; nunca contra produção) e um relatório em
    `auditorias/2026-10-24/seguranca/`: 01 autenticação/sessões, 02 autorização/dados/LGPD, 03 serviço da Crystal
    (trava, injeção, imagens, memória, custo), 04 webhooks/integrações/n8n/Supabase, 05 infra/deploy/supply chain.
    Depois: consolidar, corrigir críticos e altos, CI, imagem, publicar.
    **02 autorização/dados (pronto):** 0 críticos, 1 alto, 4 médios, 5 baixos; 22 testes de prova em
    `apps/api/src/seguranca-autorizacao.test.ts` (não rastreado). Alto A1: suporte toma a conta de qualquer aluno trocando o
    e-mail de login para o dele (3 rotas, sem reauth/motivo). Médios: liberação manual sem prazo/reauth; técnico vê e-mails
    de todos (extração em lote) e busca de alunos como oráculo; cópia LGPD leva notas internas do financeiro; apagar memória
    única no Supabase sem auditoria. Aguardando 01, 03, 04, 05.
    **01 autenticação (pronto):** 0 críticos, **2 altos**, 4 médios, 7 baixos; 10 testes em `seguranca-auth.test.ts`.
    Altos: A2 a porta do aluno (`POST /auth/login` + `/auth/verify`) aceita e-mail de suporte/técnico/admin e abre sessão
    com o papel da equipe, só com o código do e-mail (contorna a senha da equipe); A3 = o A1 do relatório 02 (troca de
    e-mail pelo suporte sem reauth). Médios: enumeração de alunos pelas respostas do login; refresh sem rotação e 90 dias
    deslizantes; 20 e-mails de código por vítima/15 min; `LOGIN_CODIGO=nenhum` ligável no painel. B5/B11 da consultoria
    já corrigidos em `fe6dbd7`. Aguardando 03, 04, 05.
    **03 Crystal (pronto):** 0 críticos, **3 altos**, 5 médios, 7 baixos; 29 testes em `seguranca-crystal.test.ts`.
    Pega hoje: cópia em qualquer formatação, letra a letra, invisíveis, base64/hex/ROT13, invertido, leet, paráfrase PT,
    títulos/tags, marcadores, rótulos; entrada PT/EN/ES. Passa (altos): letras parecidas (cirílico/fullwidth/matemáticas,
    NFD não desfaz); regra fatiada em ≤8 palavras por resposta (trava sem memória entre turnos); instrução escondida na
    imagem vai ao modelo como texto do aluno e fica 20 msgs na memória. Médios: WhatsApp importado/resumo envenenado sem
    conferência; codificações raras (hex com separador, base32, entidades HTML, URL-encoding, decimal, Morse, ordem de
    palavras invertida); tradução só pela camada semântica, que é falha-aberta (timeout/erro = passa); base/memória
    podem fingir o rótulo "Contexto interno: fim". Correções: NFKD + mapa de confusáveis (saída e entrada); conferir a
    resposta emendada com as 2–3 últimas falas da Crystal e barrar cópia curta (7+ palavras); tratar descrição da
    imagem, importado e resumo como dado (detector de ataque + marcadores antes de usar/guardar, escapar "Crystal:/Aluno:",
    rótulo com sufixo aleatório); semântica falha-fechada ou pelo menos registrar. Aguardando 04 e 05.
    **04 integrações (pronto):** 1 alta (+1 "alta se confirmado"), 6 médias, 7 baixas, 4 info; 10 testes em
    `seguranca-webhooks.test.ts`. Alta INT-06: o n8n confia no corpo da Assiny protegido só por token fixo no cabeçalho:
    com o token, `approved_purchase` forjado libera qualquer e-mail e `refunded_purchase` forjado bloqueia qualquer aluno;
    correção: confirmar a transação na API da Assiny antes de liberar/bloquear. Médias: um segredo só para reembolso e
    crédito de imagens, sem data (replay eterno, dedup 30 dias: aluno religado é desligado de novo pelo reenvio); n8n
    responde 200 antes de chamar a API, sem reconciliação; crédito de imagens em ordem invertida; service_role e chave do
    Resend no n8n; CPF/e-mail 14 dias nas execuções do n8n.
    **INT-14 CONFIRMADO por mim no Supabase (24/10):** todas as `leticia_crystal_*` têm RLS, mas com política
    `authenticated_select USING (true)` em customers (nome, e-mail, CPF, telefone), chat_histories (conversas do WhatsApp),
    subscriptions, purchases, lead_memories etc.: **qualquer usuário autenticado do Supabase Auth lê tudo**. Hoje há só
    2 usuários no Auth (último login 03/10, provedor e-mail). Risco depende de "sign-ups" estar ligado em Authentication.
    `anon` não tem política de leitura (bloqueado), só `anon_insert` em `leticia_crystal_webhooks_assiny` (lixo possível).
    Correção: dropar as políticas `authenticated_select` (o app usa só service_role) e revogar os grants de anon/
    authenticated nessas tabelas; desligar sign-ups no Auth. Precisa do dono rodar no SQL Editor (DDL).
    **Advisors do Supabase (24/10):** 9 funções SECURITY DEFINER da agência (`get_crystal_*`, `leticia_crystal_get_user_stats`,
    `rls_auto_enable`) executáveis por anon/authenticated via /rest/v1/rpc; 20 funções com search_path mutável; extensões
    no schema public; proteção de senha vazada do Auth desligada. **SQL de correção pronto e testado em Postgres local:**
    `crystal-em-casa/supabase/seguranca-2026-10-24.sql` (dropa políticas e grants de anon/authenticated nas tabelas
    `leticia_crystal_*`/`crystal_*`, revoga execute das funções da agência, fixa search_path nas que o app usa, confere no
    fim). Dono roda no SQL Editor. Efeito: painel antigo da agência (Supabase Auth, 2 usuários, último login 03/10) para
    de ler as tabelas.
    **05 infra (pronto):** 0 críticos, **3 altos**, 8 médios, 19 baixos. Altos: Traefik v2.11.3 (jun/2024, fim de vida;
    CVE de contorno de PathPrefix e o `/super_admin` do Chatwoot só protegido por PathPrefix + ipallowlist); chave
    service_role do Supabase marcada como vazada em 06/10 e ainda não trocada (PROXIMOS-PASSOS.md); n8n sem
    `N8N_BLOCK_ENV_ACCESS_IN_NODE`/`NODES_EXCLUDE`, pacotes da comunidade ligados, na rede plana. Médios: YAMLs baixados
    de branch sem hash; segredos do env_file visíveis no spec do Swarm; rede única; API como superusuário do Postgres;
    4 moderados do audit (fast-uri) com correção; actions por tag; SSH com senha só avisado.
    **TOTAL dos 5 relatórios: 0 críticos, 10 altos, 27 médios, 45 baixos.** Próximo: correções (app, SQL, infra) e
    ações do dono (trocar service_role, rodar o SQL, desligar sign-ups do Auth, atualizar Traefik e n8n).
    **Dono rodou `seguranca-2026-10-24.sql` (24/10):** políticas anon/auth restantes 0, grants 0, funções da agência
    executáveis por anon 0, funções app_* com service_role 31. Falta: `crystal-conferir` na VPS (busca na base continua
    entrando no turno?), trocar a service_role e desligar sign-ups do Auth.
    Advisors depois do SQL: sumiram os avisos de função executável por anon/authenticated; sobram 13 funções da agência
    com search_path mutável (não usadas pelo app), extensões em public e a proteção de senha vazada (dono liga no Auth).
    **INT-06 (compra forjada), parte do Supabase:** `crystal-em-casa/supabase/app_compras_bloqueio_restrito.sql`
    (substitui `app_compra_evento`): reembolso/cancelamento só bloqueia se a transação ou assinatura do evento bate com
    compra conhecida do e-mail (nossa tabela ou base da agência: `raw_data` transaction id / subscription id /
    `external_id`); senão vira `ignorado_sem_compra_conhecida`. Liberação manual não cai por evento. Testado em
    Postgres local (6 cenários). Dono roda no SQL Editor. Falta ainda a confirmação na API da Assiny (n8n).
    **Dono pediu (24/10): corrigir TODOS os pontos** (altos, médios e baixos). Onda 1 em andamento: app (A–G) e infra
    (7 itens). Onda 2 depois: o resto dos médios e baixos dos 5 relatórios, n8n (confirmação na Assiny, dados pessoais
    nas execuções, credenciais), zod 4, actions do app por SHA, fast-uri.
    **Infra (onda 1) pronta e juntada: merge `b4d33ed`** (branch `seguranca/infra-2026-10-24`, 7 commits): Traefik
    v2.11.60 + `sanitizePath` + `/monitoring` e `/platform` do Chatwoot só dos IPs (teste de 6 variações de caminho no
    `traefik`); n8n com `N8N_BLOCK_ENV_ACCESS_IN_NODE`, `NODES_EXCLUDE`, pacotes da comunidade off, `NODE_FUNCTION_ALLOW_BUILTIN=crypto`;
    stacks e fluxo do n8n baixados por commit fixo (`STACKS_COMMIT=1013183…`) + tabela sha256 (comando `arquivos-hash`;
    **merge sempre com merge commit, nunca squash**); actions de `ci/build-image.yml` por SHA; `app-db-papel` (papel
    `crystal_api` dono do banco; simula sem flag, `--confirmo`, `--voltar`; TESTAR PRIMEIRO); `seguranca` trava SSH só
    por chave quando há chave de root, com desfazer automático em 10 min sem `ssh-confirmar` (`ssh-voltar` desfaz).
    Docker secrets no lugar de env_file: adiado (sem docker aqui para testar), documentado. Bootstrap no merge:
    sha256 `53eb057f840cd018b2a8f0ed52a911d9d80f6ee5c2f542c29913c3130927a1ea`. Roteiro em README › "Revisão de
    segurança de 24/10". **Atenção:** o dono usa o terminal do navegador da Hostinger (login de 169.254.0.1): não rodar a
    trava de SSH sem chave própria testada.
    **Dono (24/10): "quando terminar todas as ondas me avise".** Entregar uma só mensagem no fim, com: tags do app para
    publicar (e volta), sha256 do bootstrap, roteiro da VPS numa madrugada só, SQL pendente e ações dele. Até lá, só
    o CONTINUAR em anexo a cada passo; nenhuma pergunta.
    **App onda 1 PRONTA (24/10 ~05:00 UTC): `painel/onda6-custo-aluno-2` em `d5126c0`** (4 commits sobre fe6dbd7; lint,
    typecheck e testes verdes: shared 340, crystal 701, api 1734, web 1096; audit só com o zod já ignorado). Fechou os
    altos: equipe não entra mais pela porta do aluno (`POST /auth/login` com e-mail de equipe = 404 como desconhecido);
    troca de e-mail (3 rotas), liberação manual e conta local sem prazo exigem código de reautenticação + motivo, com
    auditoria por HMAC, sessões derrubadas e aviso ao e-mail antigo; código mandado ao e-mail antigo não abre a conta;
    Crystal: NFKD + mapa de letras parecidas (`confusaveis.ts`), últimas 3 respostas por contato (10 min, só memória)
    conferidas junto com a nova contra regra fatiada, descrição da imagem/importado/resumo tratados como dado, rótulos
    com sufixo aleatório, camada semântica sem falha aberta (`CRYSTAL_TRAVA_ESTRITA_SEM_SEMANTICA`, padrão ligada);
    webhooks: `IMAGENS_WEBHOOK_SECRET` próprio (opcional; sem ele vale o do reembolso, com aviso), evento com mais de
    24 h = 409, dedup 180 dias, reembolso não re-bloqueia aluno religado pela equipe; JWT só HS256, logout revoga a
    sessão, corpo de 16 KiB nas rotas públicas de auth. **Antes de publicar: toda conta de equipe precisa ter senha**
    (a porta do aluno não abre mais o painel). Conferir na VPS, antes do `app-subir`:
    `docker exec -i $(docker ps -q -f name=crystal_app_app_postgres) psql -U crystal -d crystal_web_chat -c "select id, role, status from users where role in ('support','tech','admin') and password_hash is null;"`
    Tem de voltar `(0 rows)`; se listar alguém, definir a senha dessa conta em Operação › Equipe antes de publicar. CI de `d5126c0` rodando; imagem `sha-d5126c0` disparada
    (checkpoint: já pode ser publicada se a onda 2 atrasar). A regra das 7 palavras só barra cópia que seja metade
    ou mais da resposta (7 fixas quebrava "Menu > Suporte" da alma).
    **Infra onda 2 PRONTA, ainda NÃO juntada: branch `seguranca/infra-onda2` em `4feb3cc`** (14 commits: redes separadas
    por serviço + `redes-voltar --confirmo`; IP do cliente só do Traefik; Traefik com socket proxy, read-only,
    healthcheck; rotação de logs, healthchecks, limites, HSTS; senha no Redis do app; imagens por digest; `cap_drop`;
    comando `docker-daemon`; backups; token do Cloudflare; `STACKS_COMMIT=91e7971`). Testado só com docker falso.
    **Em revisão adversarial por outro agente antes do merge** (o que quebra no Swarm real; corrige bugs claros na
    própria branch). Fora, de propósito: INF-02 (trocar chaves vazadas: dono), INF-05 (sem Docker secrets), INF-25.
    **Rodando agora:** app onda 2 (todos os médios e baixos restantes de 01–04 + itens do app do 05, zod 4, fast-uri,
    actions por SHA, pnpm), n8n (INT-06 confirmação na Assiny, 200 só depois da API, dados pessoais, credenciais;
    branch `seguranca/n8n-assiny`, worktree `/home/user/hosp-n8n`), revisão da infra onda 2. Vigia do CI/imagem de
    `d5126c0` em segundo plano. Lembrete automático às 05:59 UTC.
    **CI de `d5126c0` VERMELHO só no e2e** (33 testes: `loginAs` da equipe ainda entrava pela porta do aluno, fechada na
    onda 1). Imagem `sha-d5126c0` construída, mas NÃO publicar: usar a tag final da onda 2. Gate e audit verdes.
    **App onda 2 PRONTA (24/10 ~08:00 UTC): `27c89c8`** (6 commits sobre d5126c0; relatório completo em
    `scratchpad/onda2-app-handback.md` desta sessão). Fechou: A1 (login do aluno sem oráculo: resposta igual para
    desconhecido/equipe/desligada/fora do lote, motivo real vai por e-mail à própria caixa; consentimento depois do
    código), A5 (rotação do refresh com tolerância 60 s, equipe 14 d deslizantes, teto 180 d; migração aditiva
    `pa23_01_sessoes_rotacao_refresh`; ninguém derrubado), A7 (teto de códigos por e-mail 6/h, 10/dia), A8
    (`op_login_codigo` só "email"; "nenhum" só por variável), A10, A11 (scrypt 2^17), A12/02-A7 (papel, status e senha de
    outro só com código; superadmin só por superadmin), 02-A3 (técnico não vê e-mail na ficha nem nos tickets; busca de
    Mensagens só por nome), A4 (cópia LGPD sem notas do financeiro), A5, A6, A8, A9 (link de fora só admin + código),
    A10 (`STUDENT_LIST_PAGES_PER_DAY`), C-06 (decodifica hex/base32/entidades/URL/decimal/Morse e ordem invertida),
    C-09 a C-15, INT-04, INT-09 (refresh reconsulta a base 1×/dia), INT-11, INT-12 (parcial), INF-08 (fastify 5.12.7,
    fast-uri, audit moderado no CI e no imagens-vps), INF-09 (actions por SHA + Dependabot), INF-10 (pnpm 10.34.7,
    quarentena 7 d, só prisma/esbuild/sharp rodam install script), INF-14 (node:22.22.2-alpine), INF-24, INF-16 (**zod 4**
    em shared/api/crystal; `ignoreGhsas` vazio; tarefa #59 feita). e2e consertado (equipe entra por `/login/equipe`).
    Não feitos (com motivo no relatório): A13 (operação), C-04 (histórico do ensaio sem detector), C-07 (calibração
    precisa de dados reais), INT-01 (HMAC + timestamp exige mudar o n8n junto), INT-13, INT-18 (externo), INF-16
    (Dockerfile em estágios), INF-17 (atestado). Variáveis novas, todas opcionais com padrão: `REFRESH_TTL_EQUIPE_S`,
    `REFRESH_MAX_S`, `REFRESH_TOLERANCIA_S`, `OTP_ENVIOS_EMAIL_HORA/_DIA`, `WEBHOOK_CRYSTAL_ENABLED`,
    `REFUND_PREBLOCK_DIA`, `REFUND_WEBHOOK_IP_MAX_MIN`, `STUDENT_LIST_PAGES_PER_DAY`, `NOTICE_LINK_HOSTS`. Testes: shared
    340, api 1742, web 1096, crystal 701; e2e 86 passed; audit sem vulnerabilidades. **Volta de código: `sha-d5126c0`**
    (a migração é aditiva: 2 colunas nulas + índice em `sessions`).
    **CI de `27c89c8` VERMELHO por 1 teste intermitente** (`staff-alunos-cadastro.test.ts`: conferia que o JSON da conversa
    não contém "c-1"; um UUID aleatório continha). Corrigido por mim em **`46c471a`** (confere os campos
    `channelSourceId`/`channelConversationId`); 38 testes do arquivo verdes; CI rodando. Imagem só depois do CI verde.
    **Contêiner desta sessão reiniciou (~06:00–12:30 UTC):** o agente do n8n e o revisor da infra morreram antes de
    mudar arquivo (worktrees limpos); relançados às 12:30 UTC com pushes por tema. Supabase conferido (só leitura):
    `app_compra_evento` AINDA é a versão antiga (dono não rodou `app_compras_bloqueio_restrito.sql`).
    Lembrete automático às 14:03 UTC.
    **CI de `46c471a` VERDE (gate, audit, e2e) às ~12:55 UTC.** Imagem `sha-46c471a` disparada (imagens-vps); é a
    tag candidata do app para o roteiro final, salvo mudança nova. **Imagem `sha-46c471a` PRONTA (~13:20 UTC).** Volta: `sha-088d07d` (produção de hoje) ou
    `sha-d5126c0` (só a onda 1; não publicar, e2e vermelho).
    **Infra onda 2 REVISADA e JUNTADA: merge `e62034e`** (branch `seguranca/infra-onda2` até `caf8e71`; revisor
    adversarial: nenhum erro que derrube serviço sem volta; 4 correções na branch: `seguranca --sem-ssh` para o dono
    não se trancar, `bancos` imprime a volta antes de mexer, README com um roteiro só e avisos esperados, `app-status`
    com a tag limpa). Relatório em `auditorias/2026-10-24/seguranca/06-revisao-infra-onda2.md`. **Bootstrap do
    merge: sha256 `e7393b318fda59bfe91e6dc84f0aabb301cff7de044ca6f869ad907ac6665225`**; `STACKS_COMMIT=91e7971`
    (ancestral do merge; `arquivos-hash` diz "nenhum arquivo mudou"). Roteiro da VPS: README › "Revisão de segurança
    de 24/10", passos 0–8 (passo 1 `docker-daemon` é OPCIONAL: recomendado adiar; `app-db-papel` e trava do SSH para
    outra noite). O `.gitignore` novo ignora `auditorias/*/evidencias/rdap.json` (dados do titular); `rdap.json`
    antigo apagado do repositório (continua no histórico do git).
    **n8n PRONTO e JUNTADO: merge `f19ef9f`** (branch `seguranca/n8n-assiny`, 3 commits). A Assiny só tem webhooks
    (sem API de consulta, sem HMAC, sem IPs): defesa em camadas (caminho secreto + cabeçalho `x-crystal-token`,
    validação no primeiro nó, bloqueio só com compra conhecida, e-mail de texto fixo, conciliação 06:10/18:10 com
    alerta). Limite que fica: com os dois segredos ainda dá para forjar uma liberação (nunca um bloqueio). Novo
    achado: o chargeback real da Assiny é **`charged_back`** e nem o SQL nem a API o reconheciam: SQL novo inclui; app
    corrigido em **`3c343df`** (`REFUND_EVENTS_PADRAO` e `IMAGENS_EVENTOS_ESTORNO`; CI rodando; imagem depois).
    Papel Postgres `n8n_compras` só com as 2 funções (sai a service_role do n8n). **SQL único do dono:**
    `crystal-em-casa/supabase/app_compras_seguranca_n8n.sql` (substitui o `app_compras_bloqueio_restrito.sql`).
    Roteiro de troca do fluxo (8 passos, sem janela de 403) em `crystal-em-casa/n8n/README.md`. Relatório em
    `auditorias/2026-10-24/seguranca/07-n8n-assiny.md`. Pendências de infra que o n8n deixou (retenção 48 h das
    execuções, `IMAGENS_WEBHOOK_SECRET` no `APP_EXTERNOS`, `n8n-compras.segredos` no backup): agente rodando na
    branch `seguranca/infra-pendencias-n8n` (vai mudar yaml do n8n: `STACKS_COMMIT` e sha256 do bootstrap mudam).
    **Resumo consolidado escrito:** `auditorias/2026-10-24/seguranca/00-resumo.md` (86 achados distintos: 72 fechados,
    13 abertos de propósito/parciais com motivo, 1 só do dono: INF-02 trocar chaves). Tem os 10 altos um a um, o que
    a equipe de suporte vai sentir, o checklist do dono e os ponteiros. INT-21 (portão de lotes): conferir no painel
    que `op_rollout_gate` está ligado.
    **TODAS AS ONDAS FECHADAS (24/10 ~14:30 UTC).** Pendências de infra do n8n juntadas: **merge `fcd8955`**
    (`fcd89559ee3f7775c745523c8a6ee91d87289f16`): retenção do n8n 48 h/5000, `IMAGENS_WEBHOOK_SECRET` no `app-definir`
    (régua do reembolso + tem de ser diferente dele), `n8n-compras.segredos` em todo backup só cifrado, READMEs.
    **Bootstrap final: sha256 `5fcf4673c051567c5dac7d289a2efdbd203b828a257c0b63a201d160f0e9dee2`, `STACKS_COMMIT=8d7379f`**
    (ancestral; `arquivos-hash` "nenhum arquivo mudou"). **App final: `sha-3c343df`** (CI verde; **imagem PRONTA** ~13:40 UTC). Volta do app: `sha-088d07d` (produção). CLAUDE.md atualizado. Mensagem única ao dono enviada em 24/10 ~13:45 UTC
    (tags, sha256, roteiro de uma madrugada, SQL, ações dele). **Daqui em diante é o dono quem age**; próxima sessão:
    acompanhar a publicação (`app-subir sha-3c343df`), a madrugada da VPS e a troca do fluxo do n8n, e responder ao que
    o suporte perguntar (seção 5 do `00-resumo.md`).

49. **25/10, pedido do dono: "check geral de toda a plataforma pensando em UX e UI" + relatório + mockups + PRD final de
    execução.** Em andamento: workflow com agentes (mapa das telas da aluna e do painel, sistema visual, contexto do
    produto e capturas reais de tela via Playwright em modo e2e; 10 lentes de revisão; verificação adversarial por
    lote; síntese: relatório em `auditorias/2026-10-25/ux/relatorio-ux-ui.md`, PRD em
    `docs/ux/PRD-ux-ui-2026-10-25.md` no repositório do app (worktree `/home/user/cw-ux`, branch
    `docs/prd-ux-2026-10-25`), mockups antes→depois em HTML; crítico de completude). Depois: publicar os mockups como
    artefato (tipo Design) para o grupo e commitar relatório e PRD. Restrições fixas: alma intocada, cara de WhatsApp,
    itens recusados do `docs/otimizacao/04-fora-do-escopo.md` não voltam, nada de dado pessoal.
    **25/10 ~18:00 UTC:** mapa, revisão e verificação PRONTOS: 104 capturas reais (`scratchpad/ux/capturas/`), 4 mapas,
    10 lentes → **143 achados confirmados (14 altos, 87 médios, 42 baixos; 56 da aluna, 63 do painel, 24 ambos)**,
    gravados em `auditorias/2026-10-25/ux/achados.json`. Há duplicatas entre lentes (ex.: "Menu > Suporte não existe no
    menu" = UX-15/28/73): relatório e PRD agrupam. A síntese do workflow caiu no limite de uso da sessão (reset 18:20
    UTC); relançada à mão às 18:05 UTC com 6 agentes em paralelo: relatório (`auditorias/2026-10-25/ux/relatorio-ux-ui.md`),
    PRD (`/home/user/cw-ux/docs/ux/PRD-ux-ui-2026-10-25.md`), 4 grupos de mockups (`scratchpad/ux/mockups/*.html`,
    fragmentos antes→depois com estilos inline). Canvas Design dos mockups já criado:
    https://claude.ai/artifact/Mdq9zQnWcUR8SCYtdH3UDz (25 capturas "antes" já enviadas como assets; artboards entram
    quando os mockups saírem). Depois: crítico de completude, copiar capturas citadas para o repositório, commitar os dois
    repositórios, entregar ao dono.
    **25/10 ~18:45 UTC:** os créditos da conta acabaram no meio da síntese. Ficaram completos: o relatório (361 linhas,
    98 achados distintos depois de agrupar 45 IDs repetidos: 10 altos, 65 médios, 23 baixos; notas: app 7/10, painel 6,5/10)
    e o PRD (2.149 linhas, itens U01–U58 em 3 ondas, todos os 143 IDs cobertos). Dos mockups, só o grupo "aluna-entrada"
    (6 telas). **26/10 ~02:45 UTC, sessão passou para o Opus 5.5:** relançados os 3 grupos de mockups que faltavam e a
    conversão do primeiro, agora direto como artboards do canvas (`scratchpad/ux/canvas/project/*.dc.html`, regras em
    `canvas/REGRAS-ARTBOARD.md`, URLs das capturas em `canvas/assets.json`; 37 capturas já enviadas ao canvas), mais um
    crítico que alinha relatório e PRD (workflow `wf_7448c2e4-fe4`). Capa do canvas escrita. 43 capturas citadas copiadas
    para `auditorias/2026-10-25/ux/capturas/` (11 MB). Commits a partir daqui com a linha `Claude Opus 5.5`.
    **26/10 ~03:40 UTC: CHECK DE UX/UI ENTREGUE.** (1) Relatório revisado: `auditorias/2026-10-25/ux/relatorio-ux-ui.md`
    (429 linhas; 98 achados distintos: 10 altos, 65 médios, 23 baixos; app 7/10, painel 6,5/10; 40 ganhos rápidos).
    (2) PRD de execução: `docs/ux/PRD-ux-ui-2026-10-25.md` na branch `docs/prd-ux-2026-10-25` do app (commit `9dde4db`,
    2.173 linhas) e cópia em `auditorias/2026-10-25/ux/`. U01–U23 (U-onda 1, 2–3 semanas: 7 dos 10 altos, migração aditiva
    `messages.neutra`), U24–U47 (U-onda 2, painel, 3–4 semanas: rota `POST /staff/tickets`), U48–U58 (U-onda 3, design
    system, 3 semanas, sem migração). `sha-3c343df` (segurança) tem de ser publicado ANTES ou junto da U-onda 1.
    14 decisões do dono no fim do PRD, todas com padrão (ex.: botão de entrar continua verde; "Recomeçar a conversa"
    entra no menu; botão "Falar com o suporte" no passo do código entra; áudio para e espera aos 2:00).
    (3) Mockups: canvas Design https://claude.ai/artifact/Mdq9zQnWcUR8SCYtdH3UDz, 24 quadros (capa + 6 entrada da aluna +
    6 conversa/início + 6 painel suporte + 5 painel dados), cada um com a captura real de hoje, a proposta e "O que mudou"
    com os IDs; fonte em `auditorias/2026-10-25/ux/mockups/`. Privado: o dono precisa compartilhar pelo menu Share para o
    grupo abrir. Nada foi mudado no código do app; a execução é do Igor, onda a onda, pelo PRD.

50. **26/10, pedido do dono: "o mockup preciso que me mostre como ficaria visualmente usando o PRD".** Leitura: ver as
    telas PRONTAS (depois das 3 ondas), não só antes/depois. Em andamento: workflow `wf_cd44b45a-c72` monta um kit visual
    (`scratchpad/ux/visual/ds.css` com os tokens e componentes do PRD, fontes reais Inter Tight e Blinker, imagens reais
    do app) e 9 grupos de telas em HTML (a1–a4 aluna, p1–p4 painel, ds kit), renderizadas em PNG pelo
    `scratchpad/ux/visual/render.js` (Playwright; celular 390×844 @2x, computador 1280×800), cada grupo revisado por um
    crítico que abre as imagens, mais uma passada de coerência entre todas. Depois: galeria publicada como artefato
    (modelo em `scratchpad/ux/visual/galeria-modelo.html`, filtros por área e onda, toque amplia), folhas de contato
    no chat e cópia das PNGs em `auditorias/2026-10-25/ux/telas-finais/`.
    **26/10: dono pediu "ponha em um artefato".** Galeria publicada como PRÉVIA: https://claude.ai/artifact/JdZwwHjuvUfgM6oiuRUFt6
    (57 telas de 6 grupos: a1–a4 aluna, p1–p2 painel, ainda sem a revisão final; filtros por área e onda, toque amplia).
    Montada por `scratchpad/ux/visual/galeria-modelo.html` + `_resultados.json` (lista das telas tirada do journal do
    workflow). Quando o workflow terminar (p3, p4, ds, 9 revisões e coerência), republicar NO MESMO arquivo
    (`scratchpad/ux/visual/galeria/index.html`) para manter o link, tirando o aviso de prévia.
    **26/10: TELAS FINAIS ENTREGUES.** Workflow terminou (20 agentes: kit, 9 grupos desenhados e revisados, coerência com
    14 correções entre grupos). Galeria republicada no mesmo link com **108 telas revisadas** (onda 1: 32, onda 2: 59,
    onda 3: 17; 4 folhas do kit visual), sem aviso de prévia. Cópia completa em `auditorias/2026-10-25/ux/telas-finais/`
    (commit `73eb00a`: imagens, galeria, HTML de cada tela, `ds.css`, `KIT.md`, ícones, `render.js`). O kit fez 5 ajustes
    de cor em relação ao PRD para fechar o contraste AA (verde do aviso `#097200`, toque do rosa `#c20857`, "Desfazer" do
    toast, trilho do interruptor, contador do suporte) e o foco rosa por padrão: levar ao PRD (U01, U27, U52) quando a
    onda for executada. Link privado: o dono compartilha pelo Share.

51. **26/10, pedido do dono: "Execute o PRD completo. Use agentes e faça harness".** Em andamento.
    - **Harness** em `scratchpad/ux/harness/`: `gate.sh <worktree> rapido|e2e|completo [--porta N]` (tipos, lint,
      testes dos pacotes mudados, build do web, conferir-safari, audit, e2e com portas próprias: web N, API N+1,
      Chatwoot falso N+2; logs em `<worktree>/.gate/`), `REGRAS.md` (fonte da verdade = PRD + 108 telas finais como
      referência visual; cores do kit corrigidas para AA; nunca alma, nunca produção, nunca git destrutivo; commit
      por item com `Claude Opus 5.5`), `base-onda1.log` (portão completo da base sem mudança, para separar falha
      antiga de falha nova).
    - **Branches:** `painel/ux-onda-1` (de `3c343df` + PRD; CI roda em `painel/**`, por isso não `ux/onda-1` como o
      PRD dizia), depois `painel/ux-onda-2` e `-3` em cima. Pacotes em `uxp/onda<N>-<id>` (sem CI; worktrees em
      `/home/user/cwux/<id>`, removidos depois de juntados). Integração em `/home/user/cw-ux-onda<N>`.
    - **Roteiro por onda** (workflow `ux-prd-onda`, reutilizável): planejador divide os itens em pacotes por camada →
      implementador por pacote (worktree e portas próprias, teste por critério de aceite) → verificador adversarial
      (textos do PRD caractere por caractere, a11y, segurança onde o PRD manda) → integrador por camada (merge
      --no-ff, portão completo, push) → portão de saída (CI inteiro, docs, `docs/ux/onda-N-conferir-em-aparelho.md`).
    - **Onda 1 (U01–U23) rodando:** workflow `wf_1ed70145-182`. Ondas 2 e 3 depois, em sequência, cada uma sobre a
      anterior. Publicação na VPS continua com o dono (`sha-3c343df` antes ou junto da onda 1).
    - **Plano da onda 1 (22:15 UTC):** 10 pacotes em 4 camadas. Camada 1: `tokens-foco-campos` (U01–U03),
      `fila-midia-offline` (U07, U14), `paginas-publicas` (U21). Camada 2: `login` (U09–U12), `bolha` (U06, U08, U17),
      `movimento-faixa` (U16, U22). Camada 3: `menu-leitor-textos` (U04, U15, U18, U20). Camada 4:
      `erros-conversa-audio` (U05, U13), `erro-critico` (U19), `rede-testes` (U23). Camada 1 implementada (10 commits),
      verificação rodando. Base da onda 1 verde, menos o teste de tempo da trava (6,6 ms com a máquina ocupada).
    - **Contêiner reiniciou (26/10 noite):** o workflow caiu com a camada 1 implementada (3 pacotes, 15 commits nas
      branches `uxp/onda1-*`, todas empurradas) e 2 de 3 verificações prontas. Retomado com `resumeFromRunId`
      (`wf_1ed70145-182`, tarefa `w2esbxur7`): o que já terminou volta do cache; a verificação de `paginas-publicas`
      recomeça com a edição que tinha ficado sem commit (`e2e/voltar.spec.ts`). Se cair de novo: mesmo comando de
      retomada (está no lembrete automático das 00:46 UTC).
    - **Segundo reinício (26/10 ~23:20 UTC):** caiu durante a junção da camada 1. As três verificações tinham
      terminado e o integrador já tinha juntado os 3 pacotes (`fd82c1f`, `baaa9fd`, `e19ea33`); eu empurrei
      `painel/ux-onda-1` em `e19ea33`. No portão completo só 2 testes da API estavam vermelhos (U07 ordem das respostas
      em `messages.test.ts` e um de `staff-eventos.test.ts`), com correção em andamento sem commit no worktree de
      integração. Retomado de novo (tarefa `wf6lpgtlk`); o integrador recomeça com essas edições no lugar.
    - **27/10 00:48 UTC: camada 1 da onda 1 FECHADA.** Integrador corrigiu os 2 testes (U07: a 2.ª mensagem do teste
      de fila sai depois da 1.ª; B05: lembrete de 72 h não depende mais da hora do dia), portão completo verde,
      `painel/ux-onda-1` em `9e955c3` com **CI verde** no GitHub. Worktrees da camada 1 removidos. Camada 2 em
      implementação (`login`, `bolha`; depois `movimento-faixa`).
    - **27/10 02:22 UTC: camada 2 juntada e empurrada** (`painel/ux-onda-1` em `34f5d00`: login U09–U12, bolha U06/U08/U17,
      movimento e faixa U16/U22); CI rodando. 15 dos 23 itens da onda 1 já na branch. Camada 3 (`menu-leitor-textos`:
      U04, U15, U18, U20) em implementação; depois a camada 4 (U05, U13, U19, U23) e o portão de saída.
    - **27/10, decisões do dono:** (1) **"cliente", nunca "aluna"**, em todo texto visível e nas mensagens à equipe;
      URLs, código e banco não mudam; varredura dos textos existentes = item novo **U59** (onda 2, primeira camada).
      (2) **Erro da conversa nunca mostra a causa:** a cliente vê "Não consegui te responder agora." + "Código Cxx";
      a tabela código → causa fica em `packages/shared/src/codigos-erro.ts`, `docs/equipe.md` e no painel. **U05
      reescrito** no PRD da onda (`141a98f`, cópia em `auditorias/2026-10-25/ux/`); U06 (resposta neutra da trava)
      fica como está. Regras dos agentes atualizadas (`harness/REGRAS.md`). Telas finais com textos de causa
      (a3-erro-fora-do-ar etc.) ficaram desatualizadas: valem o PRD e o código.
    - **Terceiro reinício (27/10 ~03:20 UTC):** caiu logo no começo da camada 3; o pacote `menu-leitor-textos` não
      tinha nenhuma edição. Nada perdido: `painel/ux-onda-1` em `141a98f` com **CI verde** (o e2e de `34f5d00` foi
      cancelado pelo push seguinte, não falhou). Branch do pacote avançada para `141a98f` (para ler o PRD novo) e
      empurrada; workflow retomado (tarefa `w2rzql08g`). Próximo lembrete automático às 05:54 UTC, com o mesmo comando
      de retomada.
    - **27/10 05:55 UTC: camada 3 juntada** (`painel/ux-onda-1` em `3a2a7d0`, **CI verde**: menu, leitor de tela e
      textos U04, U15, U18, U20). 19 dos 23 itens da onda 1 na branch. Camada 4 em implementação: `erro-critico` (U19)
      com commit `33a6bea`; `erros-conversa-audio` (U05 com código, U13) com edições ainda sem commit; `rede-testes`
      (U23) começando. Depois: verificação, junção e portão de saída. Lembrete automático às 08:25 UTC.
    - **27/10 08:27 UTC: camada 4 implementada.** `erro-critico` (U19, 2 commits) e `erros-conversa-audio` (U05 erro só
      com a frase neutra e o código, a causa na ficha da equipe; U13 áudio para aos 2:00 e microfone recusado diz onde
      liberar; 5 commits) já verificados; `rede-testes` (U23, 6 commits: seed demo, auditoria mobile 360–412, axe) em
      verificação. Faltam a junção da camada 4 e o portão de saída. O script do workflow agora lê `base-onda<N>.log`
      (pronto para a onda 2). Lembrete automático às 10:27 UTC.
    - **27/10 10:10 UTC:** verificação de `rede-testes` (U23) ainda rodando, com 5 correções já empurradas (o projeto
      WebKit do e2e passa de verdade, foto da bolha com 44 × 44 de toque, axe com as quatro tags também na Alma,
      Mensagens, Banners, Laboratório e #reset, auditoria com o diálogo Desligar) e o e2e da auditoria mobile rodando.
      `painel/ux-onda-1` segue em `3a2a7d0` com CI verde; contêiner sem reinício desde 03:20.
    - **27/10 10:28 UTC:** os 3 pacotes da camada 4 verificados (`rede-testes` empurrado em `d9f1b83`); junção da
      camada 4 com o portão completo rodando; depois o portão de saída da onda. Lembrete automático às 12:28 UTC.
    - **27/10 ~11:25 UTC: ONDA 1 PRONTA (U01–U23, nenhum faltando).** `painel/ux-onda-1` em **`c71b41c`**. Portão
      completo verde: 352 + 1.782 + 1.323 + 704 testes, build, safari, audit sem vulnerabilidade, e2e 168 passaram e
      7 pulados (os da base), login só com e-mail 10/10, WebKit 18/18. Migração única e aditiva
      `ux1_01_messages_neutra` (coluna `messages.neutra`, padrão falso; a volta da imagem não precisa de volta de
      banco); nenhuma variável nova em produção; API, web e Crystal na mesma tag; `backup_mode` nasce `off`; cache do
      service worker v4 → v5. Prompt da Crystal intocado (o serviço só devolve o sinal `neutra` do U06; o `alma.md` do
      web é o guia de textos da interface e ganhou a frase nova da faixa de reserva do U22).
      - Lista do iPhone: `docs/ux/onda-1-conferir-em-aparelho.md` no app, cópia em
        `auditorias/2026-10-25/ux/execucao/`. PRD com a seção "Execução" (desvios) copiado para
        `auditorias/2026-10-25/ux/` (`b18199d`). `PROXIMOS-PASSOS.md` › Ordem › 3 ganhou "Integrações › Canal →
        Desligado" e conferir o "Aviso do modo reserva" antes de encerrar o WhatsApp.
      - Para o dono responder (nada trava a subida): OK do tom novo do toque no rosa `#c20857`; rótulo de voz do CVV;
        texto do limite de recomeços; depois do teste no iPhone instalado, ligar ou não
        `MICROFONE_IPHONE_INSTALADO_USA_RESERVA`. Perguntas 1–7 do PRD aplicadas no padrão (tabela no fim da lista do
        iPhone).
      - Publicação: depois do CI verde de `c71b41c`, disparar `imagens-vps` em `painel/ux-onda-1` → `sha-c71b41c`. Ela
        já contém o `sha-3c343df` (segurança de 24/10), então o SQL e o n8n da segurança vêm antes ou junto.
    - **Onda 2 preparada:** `painel/ux-onda-2` criada de `c71b41c` (worktree `/home/user/cw-ux-onda2`, empurrada);
      portão completo da base rodando para `harness/base-onda2.log`; `REGRAS.md` ganhou "Pendências da onda 1 que
      entram na onda 2" (C01 separado em C02/C03 pelo `NO_CREDIT`/`TIMEOUT`; 3 baixos de segurança: `challenge_id`
      repetido, `SET XX` no 409 do aceite, `backup-mode` antigo gravando `auto`; ghostBtn sem vermelho; "Entrar como
      aluno" no login da equipe; 2 textarea de 12 px; rolagem suave sem "Reduzir movimento"; PENDENCIAS U30/U34/U39/U43
      do U23).
    - **27/10 ~11:50 UTC: base da onda 2 VERDE** (`base-onda2.log`: tudo OK, e2e 168 passaram e 7 pulados) e **onda 2
      lançada**: workflow `wf_ca330f41-fa3` (tarefa `wu35e3hnq`), args onda 2, itens "U24 a U47, U59 (primeira camada)
      e as pendências da onda 1", porta0 4400. Retomada, se cair: mesmo `scriptPath`
      (`workflows/scripts/ux-prd-onda-wf_1ed70145-182.js`) com `resumeFromRunId: "wf_ca330f41-fa3"` e os mesmos args
      (estão no lembrete das 14:30 UTC). O CI de `c71b41c` (onda 1) ainda rodando; imagens depois dele.
    - **27/10 ~13:00 UTC: onda 1 pronta para subir.** CI de `c71b41c` **verde** (gate, audit, e2e com WebKit, e2e do
      login só com e-mail; a instalação dos navegadores no GitHub levou 47 min desta vez, não é nosso). `imagens-vps`
      (run 40505357652) construiu as 3 imagens **`sha-c71b41c`**. Roteiro do dono:
      `auditorias/2026-10-25/ux/execucao/publicar-onda-1.md` (`674768b`): conferir senhas da equipe (psql do item 48),
      `app-status` (anotar a tag), `backup`, `app-subir sha-c71b41c`, `crystal-conferir`, lista do iPhone. Volta:
      `app-subir sha-088d07d`, sem volta de banco. A tag já leva a segurança de 24/10 (não precisa subir a
      `sha-3c343df` antes); SQL/n8n/madrugada da segurança seguem separados. Modo backup: padrão agora "Desligado".
    - **Plano da onda 2 (22 pacotes em 4 camadas):** (1) `cliente-varredura` (U59 + "Entrar como aluno"),
      `seguranca-login` (3 baixos); (2) `moldura-carregando` (U24–U26, textarea 12 px), `kit-dialogos` (U27, U31,
      U33), `modelo-custo` (U38), `graficos` (U42), `codigos-erro` (C01 → C02/C03); (3) `lista-inicio` (U28, U32,
      U44), `equipe-papeis` (U36, U45), `configuracoes` (U40, rolagem suave), `subrotas` (U30, U46), `mensagens`
      (U34); (4) `ficha-suporte` (U29, U35), `crystal` (U37), `laboratorio` (U39, ghostBtn vermelho), `jargao` (U41),
      `financeiro-auditoria` (U43, U47). Camada 1 em implementação.
    - **27/10 14:32 UTC:** camada 1 da onda 2 implementada e verificada (U59 "cliente" com guarda de teste em todo o
      código do web, da API e do shared; os 3 baixos de segurança só na API); junção em andamento
      (`603760a`, `5083c20` em `painel/ux-onda-2`, portão completo rodando). Lembrete às 17:02 UTC.

52. **26/10, suporte (Letícia):** (a) **Ivan**: e-mail trocado no Supabase com `app_aluno_trocar_email` (status
    "trocado", origem base); o novo entra (`liberado = true`), o antigo não. (b) **Brunno** ("não tem cadastro nesse
    e-mail"; Assiny ok): o e-mail não está em nenhuma tabela (customers, assinaturas, `crystal_compras`). O fluxo da
    Assiny está chegando normalmente (eventos toda hora hoje). **Achado:** às 17:35 BRT entrou um `approved_purchase`
    do produto **"Crystal - V10"** (`produto_id 8d919f87-b8c9-4d87-8a3b-f57c2b6c8f4d`, transação `05f00402…`) com ação
    `ignorado_produto`: a V10 não está em `crystal_compras_produtos` (lá estão 7 produtos, até "Oferta Nova - V6").
    Toda compra da V10 é ignorada até cadastrar. Provável que seja a compra do Brunno (pagamento aprovado depois do
    chamado das 16:17). **Dono decidiu (26/10): a V10 é o app.** Feito às 21:35 UTC: V10 cadastrada em
    `crystal_compras_produtos` (toda compra nova da V10 libera o app pelo fluxo normal) e o Brunno liberado à mão em
    `crystal_compras` (produto "Liberação manual", transação `manual-20261026-suporte-v10`, status active);
    `app_verificar_login_email` devolve `liberado = true`. A compra ignorada das 17:35 não é reprocessada (o evento
    não guarda o e-mail); se for de outra pessoa, ela aparece no suporte e se libera do mesmo jeito.
53. **27/10, suporte (Letícia):** (a) **Wilton**: e-mail trocado com `app_aluno_trocar_email` (status "trocado",
    origem base); o novo entra (`liberado = true`), o antigo não. (b) **Olímpio** ("não consegue acessar"; Assiny ok):
    o e-mail não estava em nenhuma tabela e nenhum evento foi perdido (fluxo com 417 aprovações em 30 dias). O print
    da Assiny mostrou a causa: compra **anual de 28/06/2026** (Pix, "CRYSTAL - A NOVA MELHOR AMIGA DOS HOMENS"),
    de antes do nosso fluxo e que ficou de fora da base da agência. Dono escolheu "liberar já": feito às 14:36 UTC
    em `crystal_compras` (produto "Liberação manual", transação `manual-20261027-suporte-compra-20260628-3a550af`,
    status active, nota "vence em 28/06/2027"); login devolve `liberado = true`. **Cortar à mão em 28/06/2027** se não
    renovar (a liberação manual não recebe reembolso nem cancelamento da Assiny). Se aparecerem mais compras antigas
    fora da base, vale pedir à Letícia a exportação das assinaturas ativas da Assiny para conferir de uma vez.
54. **27/10 ~14:35 UTC, publicação da onda 1 de UX: o `app-subir sha-c71b41c` parou** (duas vezes) em `open
    /root/crystal/app/redis.env: no such file or directory`, na etapa "== stack", **antes do deploy: nada mudou no ar**
    (continua `sha-088d07d`). Causa: o `bootstrap-vps.sh` da VPS é o antigo (`97b5ad2`, de antes da segurança); sem
    `REF` ele baixa o `10-crystal-app.yaml` da ponta da branch, que já é o da segurança (Redis com senha em
    `redis.env`, redes novas) e que só o script novo sabe montar. Correção sem mexer em nada da infra:
    `REF=97b5ad29d2b998163bc31654cbc2c00aa8017d7e bash bootstrap-vps.sh app-subir sha-c71b41c` (o yaml desse commit é
    igual ao que está no ar desde 05/10, `ee6c9ff`; conferido que o raw responde 200). Até a madrugada da segurança,
    **todo comando do script antigo que sobe stack (app-subir, atendimento-subir, n8n, painel…) leva esse `REF`**.
    Roteiro (`publicar-onda-1.md`) e passo 2 do resumo de segurança corrigidos.
55. **27/10 ~16:15 UTC: a sessão reiniciou e derrubou o workflow da onda 2** (a máquina não reiniciou; nenhum processo
    sobrou). Estado: camada 1 juntada em `painel/ux-onda-2` **`52f8ffa`, CI verde** (U59 "cliente", P2a–P2c, P3b).
    Camada 2: `moldura-carregando` (U24–U26, P3a) e `kit-dialogos` (U27, U31, U33) implementados e empurrados;
    `modelo-custo` (U38) com 1 commit e edições sem commit; `graficos` (U42) só com edições sem commit; `codigos-erro`
    (P1) não começou. Retomado com `resumeFromRunId: "wf_ca330f41-fa3"` (tarefa `wg93h9moy`); os agentes que não
    tinham terminado recomeçam com as edições no lugar. Lembrete das 17:03 UTC com o mesmo comando de retomada.
56. **27/10 17:05 UTC, onda 2:** os 5 pacotes da camada 2 implementados e empurrados: `moldura-carregando` (U24–U26,
    P3a), `kit-dialogos` (U27, U31, U33), `modelo-custo` (U38, 3 commits), `graficos` (U42, 2 commits) e
    `codigos-erro` (P1: crédito zerado e chave recusada viram **C02**, prazo do modelo vira **C03**). Verificação
    adversarial começando. Lembrete às 19:35 UTC.
57. **27/10 19:38 UTC, onda 2:** camada 2 verificada e **juntada** (`painel/ux-onda-2` em `03dadeb`, portão completo
    verde; no GitHub, gate, audit e e2e do login só com e-mail verdes, e2e principal rodando). Itens já na branch:
    U59, P2a–P2c, P3a, P3b, U24–U27, U31, U33, U38, U42 e P1 (C02/C03). Camada 3 em implementação (`lista-inicio`
    U28/U32/U44, `equipe-papeis` U36/U45; depois `configuracoes`, `subrotas`, `mensagens`). Lembrete às 22:08 UTC.
58. **27/10 22:45 UTC, onda 2:** camada 3 implementada (5 pacotes) e em verificação. **CI de `03dadeb` (camada 2): e2e
    vermelho no GitHub** (44 min, sem anotação de qual teste; o log do GitHub não se baixa desta máquina). Local tudo
    verde no mesmo commit: Chromium 190/190 (portão do integrador) e WebKit 11/11 (worktree `/home/user/cwux/ci-03dadeb`;
    o WebKit local precisa de `PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=1` e `LD_LIBRARY_PATH` com
    `scratchpad/webkit-root/usr/lib/x86_64-linux-gnu:…/lib/x86_64-linux-gnu`, `PLAYWRIGHT_BROWSERS_PATH=scratchpad/pw-browsers`).
    Pedido UM rerun do job (run 40565072746, tentativa 2): se falhar de novo, é real e vai ser achado e corrigido.
    `REGRAS.md` ganhou a pendência 5: reporter `github` no Playwright com `CI=true`, para a falha virar anotação
    legível pela API. Lembrete às 00:45 UTC.
59. **27/10 ~22:47 UTC: o contêiner reiniciou** (4.º reinício do dia) e derrubou o workflow da onda 2 na verificação da
    camada 3. Os 5 pacotes da camada 3 estavam todos commitados e empurrados (`equipe-papeis` e `configuracoes` já
    verificados; `lista-inicio` e `subrotas` em verificação, `subrotas` com 2 edições sem commit; `mensagens` sem
    verificar). Retomado às 22:50 UTC (tarefa `wu3p7xu8j`, mesmo `resumeFromRunId`). O rerun do CI de `03dadeb`
    (tentativa 2) continua no GitHub; vigia refeita.
60. **27/10 23:05 UTC:** o rerun do CI de `03dadeb` (tentativa 2) deu **tudo verde** (gate, audit, e2e, e2e do login
    só com e-mail). A 1.ª tentativa (44 min, vermelha) não se repetiu e não reproduziu local: fica registrada como
    falha do GitHub sem causa conhecida; a pendência 5 do `REGRAS.md` (reporter `github`) faz a próxima falha dizer
    o teste. Worktree de conferência `/home/user/cwux/ci-03dadeb` removido.
61. **28/10 00:22 UTC, onda 2:** camada 3 verificada (5 pacotes: `lista-inicio` U28/U32/U44, `equipe-papeis` U36/U45,
    `configuracoes` U40/P3d, `subrotas` U30/U46/P4, `mensagens` U34/P4) e em junção (`9390461`, `2c5b5b9` em
    `painel/ux-onda-2`, portão completo rodando). Depois: camada 4 e o portão de saída. Lembrete às 02:52 UTC.
62. **28/10 ~03:00 UTC, onda 2:** camada 3 **juntada** (`painel/ux-onda-2` em `3d93bed`; portão local verde, e2e 222
    passaram, WebKit 13/13, login só com e-mail 10/10; só o teste de tempo do `vazamento-camadas`, 5,3–5,7 ms, falha,
    e falha igual na base `c71b41c` nesta máquina). Camada 4 em implementação (`ficha-suporte`, `crystal`, depois
    `laboratorio`, `jargao`, `financeiro-auditoria`).
    - **CI de `3d93bed`: e2e vermelho de novo no GitHub** (35 min; local verde). Suspeita: no GitHub os dois projetos
      (Chromium e WebKit) rodam juntos no mesmo servidor de teste e um deixa estado para o outro (limites de código por
      e-mail, recomeços por dia…); local o WebKit rodava à parte. Rodando local exatamente como o CI no worktree
      `/home/user/cwux/diag` (branch `painel/ux-onda-2-diag` = `3d93bed` + reporter `github`), log
      `scratchpad/ci-like-3d93bed.log`.
    - **GitHub Actions BLOQUEADO por cobrança** desde ~02:54 UTC: o run da branch de diagnóstico não começou ("The job
      was not started because recent account payments have failed or your spending limit needs to be increased").
      **Dono:** GitHub › Settings › Billing & plans (pagamento ou limite de gasto do Actions). Sem isso não há CI nem
      `imagens-vps` (a onda 1, `sha-c71b41c`, já tem imagem pronta e não depende disso).
63. **28/10 ~04:30 UTC: causa do e2e vermelho no GitHub achada** (rodando local exatamente como o CI, os dois
    projetos juntos, `scratchpad/ci-like-3d93bed.log`): 3 testes instáveis, cada um caiu uma vez e passou na
    repetição; no GitHub, uma segunda queda vira vermelho. Dois eram **defeitos reais do app**:
    - **Login da equipe (e da cliente):** campo preenchido antes de a página terminar de carregar (gerenciador de
      senhas do iPhone numa página lenta) ficava fora do estado do React: na equipe o "Continuar" travava com e-mail e
      senha à vista; na cliente o envio diria "Digite o e-mail". Corrigido com `useLerCampoNaMontagem`
      (`apps/web/lib/campo-pre-hidratacao.ts`), teste com `renderToString` + `hydrateRoot` que falha sem a correção.
      O defeito já existia na onda 1 (`sha-c71b41c`) e provavelmente em produção: só aparece com página lenta.
    - **Título da aba da ficha (U30):** o título do metadata do Next ("Crystal") às vezes chegava depois e apagava
      "Ana · Clientes · Crystal". Guarda na moldura do painel (`apps/web/lib/titulo-da-aba.ts`), com teste.
    - E a varredura do U59 (mais de 300 arquivos) caía nos 5 s padrão do vitest com a máquina ocupada: tempo próprio.
    Commits `26947d2`, `2fece12`, `5ca07fb` na branch `painel/ux-onda-2-diag` (sobre `3d93bed`, com o reporter
    `github` em `4593c59`); portão rápido verde; e2e no modo do CI rodando de novo (`scratchpad/ci-like-diag2.log`).
    Entram em `painel/ux-onda-2` quando nenhum integrador estiver rodando.
64. **28/10 ~05:20 UTC: correções do e2e do GitHub na branch da onda.** O e2e no modo do CI com as 3 correções deu
    234 passaram e 1 instável novo (U24, leitura do marcador da equipe logo depois do login; corrigido com espera:
    6 de 6 seguidas, `1c24d21`). `painel/ux-onda-2` avançada para **`1c24d21`** (fast-forward com a branch
    `painel/ux-onda-2-diag`: reporter `github` + login antes da hidratação + título da aba + tempo do U59 + U24) e
    empurrada, com a camada 4 ainda em implementação (o integrador da camada 4 junta por cima). Worktree de diagnóstico
    removido. O defeito do login antes da hidratação também está na onda 1 (`sha-c71b41c`) e provavelmente em
    produção; a correção sai com a onda 2 (o GitHub Actions está bloqueado por cobrança, sem imagem nova agora).
65. **28/10 05:27 UTC:** camada 4 da onda 2 com os 5 pacotes implementados (`ficha-suporte` U29/U35, `crystal` U37,
    `laboratorio` U39/P3c/P4, `jargao` U41, `financeiro-auditoria` U43/U47/P4) e a verificação começando. O push de
    `1c24d21` disparou o CI, que morreu em 2 s: **GitHub Actions continua bloqueado por cobrança**. Lembrete às 07:57 UTC.
66. **28/10 07:58 UTC:** os 5 pacotes da camada 4 da onda 2 verificados (com correções dos verificadores); a junção da
    camada 4 está rodando e depois vem o portão de saída da onda 2. Actions sem run novo desde 04:59 (bloqueio de
    cobrança). Lembrete às 10:28 UTC, já com o roteiro da onda 3 (U48–U58, porta0 5400).
67. **28/10 10:30 UTC:** camada 4 da onda 2 **juntada** (`painel/ux-onda-2` em `3d2930b`, portão completo verde menos o
    teste de tempo já conhecido); **portão de saída da onda 2 rodando** (já fez `76c8ae1` foco atrás da barra fixa no
    celular, `9254e0d` contraste ampliado, `3475aa4` documentos e lista do iPhone). Actions ainda bloqueado por
    cobrança (o CI de `3d2930b` morreu em 2 s). Depois do portão: onda 3 (U48–U58).
68. **28/10 ~11:30 UTC: ONDA 2 PRONTA (U24–U47, U59 e todas as pendências da onda 1, nenhum faltando).**
    `painel/ux-onda-2` em **`bad27a7`**. Portão de saída: shared 364, api 1.845, web 1.752, crystal 704 (+ o teste de
    tempo conhecido vermelho, igual na base), build, safari, audit, e2e 249 passaram e 7 pulados (os da base), login
    só com e-mail 10/10, WebKit 14/14. O portão ainda corrigiu: U32 plurais e `formatUsd` único (`0cb4180`), U26 seis
    "Carregando…" soltos viram esqueleto (`bb6c392`), U25 foco atrás da barra fixa no celular (`76c8ae1`), contraste
    ampliado (`9254e0d`). Sem migração e sem variável nova; API, web e Crystal na mesma tag (contrato do shared mudou;
    rota nova `POST /staff/tickets`); `CACHE_VERSION` continua v5.
    - Lista do iPhone: `auditorias/2026-10-25/ux/execucao/onda-2-conferir-em-aparelho.md`; PRD com "Execução › U-onda 2"
      copiado para `auditorias/2026-10-25/ux/`.
    - Para o dono decidir (nada trava): crédito zerado/chave recusada (C02) acendem a faixa "fora do ar"?; o nome
      provisório "Aluno" gravado no banco; o mapa de calor das coortes que rola de lado no celular; CSVs renomeados
      (`clientes.csv`, coluna "cliente"). Perguntas 8–12 no padrão.
    - **Sem imagem:** o GitHub Actions está bloqueado por cobrança; quando voltar: CI de `bad27a7` e `imagens-vps` em
      `painel/ux-onda-2` (a tag vai levar onda 1 + onda 2 + segurança).
    - **Onda 3 preparada:** `painel/ux-onda-3` criada de `bad27a7` (worktree `/home/user/cw-ux-onda3`, empurrada);
      portão da base rodando para `harness/base-onda3.log` (porta 5300); `REGRAS.md` com as notas da onda 3 (teste de
      tempo, WebKit local, e2e como o CI no portão de saída, Actions bloqueado).
69. **28/10 ~12:15 UTC: onda 3 lançada** (U48–U58). Base `base-onda3.log` verde (e2e 249 passaram, 7 pulados) menos o
    teste de tempo conhecido. Workflow `wf_d167c4b5-a39` (tarefa `w3q0em2o2`), args onda 3, itens "U48 a U58 (na
    ordem do PRD…)", porta0 5400. Retomada, se cair: mesmo `scriptPath` com `resumeFromRunId: "wf_d167c4b5-a39"`
    (está no lembrete das 14:50 UTC).
70. **28/10 ~11:45 UTC: o contêiner reiniciou** logo no começo da onda 3 (o planejador tinha terminado; o primeiro
    pacote, `botao-aviso`, ainda sem nenhuma edição). Plano da onda 3: (1) `botao-aviso` (U48 Button, U50 aviso);
    (2) `campo-interruptor` (U49, U52, U57), `icones` (U53); (3) `dialogo-tokens` (U51, U55), `titulos-marca` (U54);
    (4) `primeiro-acesso-letra` (U56, U58). Retomado com `resumeFromRunId: "wf_d167c4b5-a39"` (o plano volta do cache).
71. **28/10, suporte (Letícia), 4 casos, todos conferidos com `app_verificar_login_email` (o novo entra com
    `liberado = true`, o antigo não acha nada):**
    - **Wagner:** na base o e-mail estava `…@gmai.com` (faltava o "l", não o `@gmail.com` que a Letícia mandou);
      trocado para o Hotmail novo com `app_aluno_trocar_email` (origem base).
    - **Valdinez:** e-mail errado na base (o `@` no lugar errado); trocado para o certo (origem base).
    - **Edson:** a base tinha o e-mail com "serafin" (com **n**) e ele usa "serafim" (com **m**): o código ia para
      uma caixa que não é dele. Trocado na base (`app_aluno_trocar_email`) e, à mão, na liberação manual de 22/10
      (`crystal_compras`, transação `manual-20261022-pedido-do-dono-assinatura-agencia-25575-pendente`), para as
      duas continuarem juntas.
    - **Gastor:** o e-mail está na base desde 01/06 e o login responde `liberado = true` hoje; nada a trocar. Pedir
      para digitar exatamente o e-mail da compra (minúsculo, sem espaço, sem `.br`) e olhar o lixo eletrônico
      (Hotmail atrasa o código).
72. **28/10 14:53 UTC, onda 3:** camada 1 (`botao-aviso`: U48 um Button para os dois lados, U50 um Notice; amarelo é
    aviso, vermelho é erro) implementada, verificada e em junção (`0256bdc` em `painel/ux-onda-3`). Depois: camada 2
    (`campo-interruptor` U49/U52/U57, `icones` U53). Actions ainda bloqueado. Lembrete às 17:23 UTC.
73. **28/10 ~17:25 UTC: o contêiner reiniciou de novo** (o 6.º desde 26/10), na junção da camada 1 da onda 3. O merge
    do `botao-aviso` já estava feito no worktree de integração (`0256bdc`, ainda não empurrado; o portão não tinha
    terminado). Retomado às 17:27 UTC (tarefa `ww2hfao76`, mesmo `resumeFromRunId`); o integrador refaz o portão e
    empurra. Lembrete às 19:58 UTC.
74. **28/10 19:59 UTC, onda 3:** camada 1 juntada e **empurrada** (`painel/ux-onda-3` em `0256bdc`; portão completo
    verde menos o teste de tempo conhecido). Camada 2: `icones` (U53) implementado e em verificação;
    `campo-interruptor` (U49, U52, U57) em implementação. Actions continua bloqueado (o run de `0256bdc` falhou na
    hora). Lembrete às 22:29 UTC.
75. **28/10 ~22:30 UTC: o contêiner ZEROU** (não foi só reinício): voltou com uma cópia antiga deste repositório
    (de 13/09), sem o clone do app, sem os worktrees e sem o scratchpad (harness, logs, WebKit) e sem o journal dos
    workflows. **Nada pushado se perdeu.** Recuperação (22:30–22:50 UTC):
    - Este repositório: `git merge --ff-only origin/claude/gracious-shannon-6x9l5j` (estava 475 commits atrás).
    - App clonado de novo em `/home/user/crystal-web-chat`; worktree `/home/user/cw-ux-onda3` de
      `origin/painel/ux-onda-3` (`0256bdc`); `pnpm install` ok; push para o app ok.
    - **Harness agora no repositório** (`crystal-em-casa/ux-harness/`, commit `4a1e487`): `gate.sh` (com o modo novo
      `ci`: Chromium e WebKit juntos como o GitHub, teste instável conta como falha), `REGRAS.md` (refeito, com as
      lições das ondas 1 e 2), `ux-prd-onda.js` (o roteiro dos agentes, refeito; aceita `plano` fixo para retomar sem
      journal), `webkit-local.sh` (WebKit no scratchpad com `--with-deps`; 3/3 no `onda6-iphone` conferido) e
      `base-onda3.log` (resumo da base).
    - Perdido: só trabalho sem push dos agentes que rodavam (a verificação do `icones` e o fim do `campo-interruptor`);
      as duas branches estão no origin com 4 e 8 commits.
    - **Onda 3 relançada** às 22:50 UTC: workflow `wf_3b46c5ea-941` (tarefa `w93lw0z2e`) com plano fixo: camada 1
      `campo-interruptor` + `icones` (continuar das branches), camada 2 `dialogo-tokens` + `titulos-marca`, camada 3
      `primeiro-acesso-letra`. O lembrete das 01:09 UTC tem o roteiro para os dois casos (zerou de novo ou só a sessão).
76. **28/10 ~23:05 UTC: o contêiner reiniciou** (desta vez os arquivos ficaram: clone, worktrees, harness, journal).
    O workflow da onda 3 caiu com a camada 1 em implementação (`campo-interruptor` e `icones`, com tudo commitado e
    empurrado e 1 arquivo sem commit cada). Retomado às 23:08 UTC com `resumeFromRunId: "wf_3b46c5ea-941"` e o mesmo
    `scriptPath` do repositório (o plano volta do cache). Os agentes instalaram no scratchpad o Chromium que o
    Playwright 1.62.1 do app pede (`chromium-1234`; o de `/opt` é o 1243).
77. **29/10 01:10 UTC, onda 3:** sem reinício desde 23:05. Camada 1: `icones` (U53) implementado e em verificação;
    `campo-interruptor` (U49, U52, U57) terminando a implementação. Actions ainda bloqueado (nenhum run novo).
    Lembrete às 03:40 UTC.
78. **29/10 03:42 UTC, onda 3:** camada 1 verificada (`campo-interruptor` U49/U52/U57 e `icones` U53) e em junção
    (merges `6604a8f` e `e608862` no worktree de integração; portão completo rodando). Depois: camada 2
    (`dialogo-tokens` U51/U55, `titulos-marca` U54), camada 3 (`primeiro-acesso-letra` U56/U58) e o portão de saída
    com o modo `ci`. Actions ainda bloqueado. Lembrete às 06:12 UTC.
79. **29/10 ~05:45 UTC: o contêiner reiniciou** (arquivos preservados). Camada 1 da onda 3 já estava **juntada e
    empurrada** (`painel/ux-onda-3` em `a698d52`, portão verde; o integrador ainda corrigiu um teste instável do U24).
    Camada 2: `titulos-marca` (U54, 4 commits) em verificação; `dialogo-tokens` (U51, U55, 5 commits) na implementação;
    tudo empurrado. Retomado às 05:50 UTC (mesmo `resumeFromRunId`). Corrigido no `gate.sh`: o `.gate/` ia para o
    exclude do worktree, que o git não lê (os logs entraram num commit do U53, depois tirados); agora vai para o
    exclude comum.
80. **29/10 06:15 UTC, onda 3:** camada 2 em andamento (`titulos-marca` U54 em verificação, `dialogo-tokens` U51/U55
    terminando a implementação). Actions ainda bloqueado (o run de `a698d52` falhou na hora). Lembrete às 08:45 UTC.
81. **29/10 08:46 UTC, onda 3:** sem reinício desde 05:45. Camada 2: `titulos-marca` (U54) verificado;
    `dialogo-tokens` (U51, U55, e o nome do botão da linha do Financeiro, WCAG 2.5.3) implementado e em verificação.
    Depois: junção da camada 2, camada 3 (U56, U58) e o portão de saída com o modo `ci`. Lembrete às 11:16 UTC.
82. **29/10 11:28 UTC, onda 3:** camada 2 **juntada** (`painel/ux-onda-3` em `8032470`: U51 diálogo único, U54
    títulos e marca, U55 tokens; portão verde menos o teste de tempo conhecido). Camada 3 (`primeiro-acesso-letra`):
    U56 feito, U58 (selo da foto e tamanho da letra) em andamento. Depois: verificação, junção e o portão de saída com
    o modo `ci`. Actions ainda bloqueado. Lembrete às 13:58 UTC.
83. **29/10 14:05 UTC, onda 3:** camada 3 (`primeiro-acesso-letra`: U56 itens 3–7 e U58 itens 1–2; perguntas 13 e 14
    no padrão) verificada e em junção (merge `816262e`). Falta só o portão de saída da onda 3 (com o modo `ci`), que
    fecha o PRD inteiro. Actions ainda bloqueado. Lembrete às 16:35 UTC.
84. **29/10 16:37 UTC, onda 3:** as 3 camadas juntadas e empurradas (`painel/ux-onda-3` em `816262e`). **Portão de
    saída da onda 3 rodando**: já fez `8715a4e` ("Ver inscritos" com o nome acessível começando pelo texto à vista),
    `ae45afd` (contraste com as cores da onda 3) e `37d4785` (documentos e lista do iPhone); está no 2.º e2e no modo
    `ci` (Chromium e WebKit juntos). Lembrete às 18:37 UTC.
85. **29/10 ~18:20 UTC: PRD DE UX/UI INTEIRO PRONTO (U01–U59).** Onda 3 fechada: `painel/ux-onda-3` em **`466886d`**
    (contém segurança de 24/10 + ondas 1, 2 e 3). Portão de saída:
    - `completo`: shared 364, api 1.845, web 2.075, crystal 705; build, safari, audit; e2e Chromium 285 passaram, 7
      pulados, nenhum instável.
    - `ci` (Chromium e WebKit juntos, como o GitHub): 301 passaram, 7 pulados, nenhum instável. Login só com e-mail
      10/10.
    - Corrigiu ainda: `e3f95f7` "×" escrito virou o ícone "fechar" (com guarda de teste), `8715a4e` "Ver inscritos"
      (WCAG 2.5.3), `ae45afd` contraste com as cores da onda 3.
    - Sem migração, sem variável nova, sem mudança na API, no shared ou na Crystal; `CACHE_VERSION` continua v5.
    - Perguntas 13 e 14 no padrão.
    - Lista do iPhone: `auditorias/2026-10-25/ux/execucao/onda-3-conferir-em-aparelho.md`. PRD final (com "Execução"
      das três ondas) copiado para `auditorias/2026-10-25/ux/`.
    - **Roteiro único de publicação:** `auditorias/2026-10-25/ux/execucao/publicar-prd-completo.md` (tag
      `sha-466886d` depois do CI e do `imagens-vps`; migrações só as de antes: `pa23_01` e `ux1_01`; volta
      `sha-088d07d` com o `REF`).
    - Para depois: os testes do Laboratório (`onda6-laboratorio.spec.ts`, `lab-fake.ts`, de antes das ondas) usam
      identificadores reais de modelo de IA, contra a regra do harness; o rosa do interruptor ligado dá 2,6:1 sobre
      `surface-2` no escuro (hoje não acontece na tela); "Ver o tutorial de novo" pelo `/suporte` mostra a Parte 3
      antes da 1 (o PRD manda assim); setas e marcas de texto ("›", "←", "✓") ainda aparecem como ícone ao lado de
      texto em telas do painel; a branch `uxp/onda3-portao-saida` ficou no origin (o proxy recusou apagar).
    - `gate.sh` agora acha sozinho o Chromium da revisão do Playwright do app no scratchpad.
    - **Bloqueio que resta: GitHub Actions por cobrança** (sem CI e sem imagem das ondas 2 e 3).
86. **29/10 ~18:55 UTC, suporte (Letícia): Rilzo, Android, áudio com "Não consegui enviar. Tentar de novo"** (dois
    áudios de 0:01, às 09:56 e 09:57 de Brasília, no 4G; o texto das 09:42 foi). Diagnóstico no código da `088d07d`:
    - Cadastro certo: `app_verificar_login_email` volta liberado (`t`).
    - Essa frase é a falha **genérica** do envio: rede, limite (10/min por sessão, 20/min por IP, 200/dia por
      pessoa), sessão que não renovou ou erro 5xx. Tipo e tamanho errados (413/415) mostram outra frase, então não é
      o formato do áudio do Android.
    - A transcrição roda depois do 201 e não causa esse aviso. O app não reenvia áudio sozinho.
    - O gesto de segurar o microfone não manda sozinho: os 0:01 são ele soltando cedo.
    - O envio de arquivo é igual na `c71b41c` e na `466886d`.
    - **Falta o log da VPS** para cravar a causa: comando e tabela de leitura em
      `crystal-em-casa/suporte-envio-de-midia.md` (testado no `mawk`; mostra hora, rota e código, sem e-mail nem IP;
      o log guarda 30 MB por contêiner).
    - Ideia para depois, decisão do dono: código também na bolha do envio que falhou (hoje C01–C09 só nas respostas
      da Crystal), para a Letícia passar o código e a gente saber a causa sem log.
87. **30/10 16:51 BRT, suporte (Letícia): Eduardo, troca de e-mail.** O antigo (domínio da empresa dele) estava na
    base e liberado; o novo (Yahoo) não existia. `app_aluno_trocar_email` → `trocado` (origem `base`). Conferido: o
    novo entra no mesmo contato, liberado (`t`); o antigo não entra mais. O caso do áudio (item 86) ainda espera o log
    da VPS.
88. **30/10 ~21:50 UTC: PRD do Motor 2.0 em execução** (pedido do dono: "colocar esse PRD pra rodar, use agentes… e
    harness por tarefa de acordo com os últimos benchmarks"). PRD v3 (14 itens, 3 fases) guardado em
    `auditorias/2026-10-30/motor2/` e no app em `docs/motor2/` (`c7e77a6`).
    - **Branch de integração:** `painel/motor2` do app, worktree `/home/user/cw-motor2`, a partir de `466886d`.
    - **Harness:** `crystal-em-casa/motor2-harness/`:
      - `REGRAS.md`, com os perfis N (núcleo), D (dados e LGPD) e T (tela) e o porquê de cada regra (Terminal-Bench
        2.0 e SWE-bench Pro: o harness muda 5 a 17 pontos; UTBoost e SWE-ABS: teste fraco aprova correção errada;
        METR: teste verde não é código pronto);
      - `motor2-fase.js` (workflow) e `fase-1-args.json`;
      - `pg-descartavel.sh`: Postgres 16 local para os `*.pg.test.ts`, que antes eram pulados; testado com
        `onda5.pg.test.ts`, 3 de 3.
      - O portão é o mesmo `ux-harness/gate.sh`.
    - **Fluxo da fase:**
      - um item por vez, como o PRD manda: mapa do código, depois testes que falham antes, depois o código;
      - um verificador independente roda em paralelo ao item seguinte. Ele recebe só o diff e o PRD e faz quatro
        coisas: confere que os testes falhavam antes, mutação em 3 linhas, testes adversariais na branch `m2v/<item>`
        e rubrica holística; nos itens marcados, também a segurança;
      - o corretor aplica só o que o verificador provou;
      - no fechamento, revisão de segurança e revisão holística em paralelo, depois o portão `completo`.
      - A máquina tem 4 CPUs: 2 agentes por vez.
    - **Fase 1 (M01–M06) lançada:** workflow `wf_20561e77-3b0`, script salvo; para retomar, Workflow com `scriptPath` do
      `motor2-fase.js` e `resumeFromRunId`. Linha de base das suítes na `466886d`: `motor2-harness/base-motor2.log`.
    - **Bloqueios para depois:** M10 (avaliação automática) só depois do agente `seguranca` e da decisão do dono como
      encarregado de dados; os textos de sistema novos passam pela Letícia antes da promoção; M13 é promoção pelo dono
      no painel; M14 só 30 dias depois e com pedido. Pendência 3 do PRD (exportar `GET /v1/uso?dias=7` e confirmar o
      modelo em produção) é do dono, sem travar o código.
    - **Check-in 30/10 23:51 UTC** (workflow vivo; `painel/motor2` em `9b38dee`):
      - **M01:** feito (`f4c5b44`). Verificador: segurança APROVADO e 2 achados baixos com prova; corrigidos em
        `8d43b2e`/`324d9ba`, portão verde.
      - **M02:** feito (`9c67977`). Verificador: 3 achados, o principal médio: a regra de "pedido de roteiro" ficou mais
        estreita que a do PRD. Eles vão para o corretor depois do M03.
      - **M03:** feito (`633b47d`); 2 achados baixos, corrigidos (`fab6e5f`, `2cd36a5`).
      - **M04:** feito (`b98479f`). 3 achados: o médio é "a RPC da agência que muda a forma da resposta passa como
        'zero acima do corte' e o `/healthz` mostra sucesso". O corretor entra depois do M05.
    - **31/10, reinício do contêiner no meio do M05** (os arquivos ficaram):
      - O trabalho parcial foi salvo na branch `m2wip/M05` (`e271dd8`, não verificado) e o worktree foi limpo.
      - O workflow foi retomado com o mesmo `wf_20561e77-3b0`: os 11 agentes prontos vieram do cache.
      - A nota do M05 em `fase-1-args.json` manda partir da `m2wip/M05` e conferir tudo.
      - Para retomar de novo, igual: `scriptPath` do `motor2-fase.js` + `resumeFromRunId` + o `fase-1-args.json` atual.
    - **Check-in 31/10 01:54 UTC:** workflow vivo; o M05 retomado (a partir da `m2wip/M05`) está em andamento.
    - **31/10 02:25 UTC:** M05 feito (`5b51381`, portão verde); o verificador do M05 (com segurança) e o corretor do M04
      estão rodando. Falta o M06 e o fechamento da fase.
89. **31/10 ~03:05 UTC (00:05 BRT): dono avisa "Não consegui terminar minha resposta. Tentar de novo" na Crystal,
    URGENTE.**
    - De fora: `GET https://api.crystalnowpp.com.br/health/channel` devolve `"crystal":"down"` (API no ar, `/healthz`
      ok). O "down" vem da última resposta real que falhou com `CRYSTAL_UNAVAILABLE`, `REPLY_TIMEOUT` ou
      `CHANNEL_UNAVAILABLE`, ou da sonda.
    - Chatwoot (`atendimento./api`) responde 4.18.0 com filas e dados "ok"; a API do OpenRouter responde.
    - Suspeitos: saldo ou chave do OpenRouter, serviço `app_crystal` parado, ou modelo fora do catálogo.
    - Passados ao dono `app-status`, `app-custo 1` (o script mostra o saldo do OpenRouter e se o `app_crystal` roda) e o
      resumo dos avisos dos logs da Crystal e da API (só mensagens fixas e códigos, sem conteúdo). **Esperando o
      resultado.**
    - **03:09 UTC:** continua `down` em três leituras seguidas. A sonda da API só faz GET na URL base da Crystal (sem
      chave): "down" persistente aponta para o serviço `app_crystal` fora, ou para respostas reais falhando sem parar.
    - **Plano paliativo passado ao dono:**
      1. Painel › Operação › "Aviso e manutenção" › Modo manutenção: a cliente vê "A Crystal está em manutenção
         rapidinho. Volta daqui a pouco." no lugar do erro; a equipe continua conversando.
      2. Na VPS: `app-status` e `app-custo 1`.
      3. Conforme o resultado: `docker service update --force crystal_app_app_crystal` (serviço parado), recarga no
         OpenRouter (saldo ou 402), troca do modelo no painel (Operação › Modelo, com o teste de modelo do painel) ou
         `REF=97b5ad2… app-canal crystal` (tira o Chatwoot do meio).
      4. Desligar a manutenção depois do teste com a conta dele.
    - **Suporte (Letícia, 30–31/10), 7 e-mails conferidos:**
      - **Tadeu, Rafael e Joseli:** já entram, liberados (o Joseli tem compra de 24/10 em `crystal_compras`). Pedir
        para digitar o e-mail exato e olhar o lixo eletrônico (Outlook e Hotmail atrasam o código).
      - **Ramires:** a base tinha "homail.com" (sem o "t"); trocado para hotmail.com com `app_aluno_trocar_email`
        (origem base). O novo entra liberado, o antigo não.
      - **Amauri (compra de 26/10):** não está em lugar nenhum. O fluxo do n8n está vivo (15 a 49 compras novas por
        dia até 30/10), então ele deve ter comprado com outro e-mail: pedir o print da Assiny com o e-mail da compra.
      - **Irwing e Victor:** não estão em lugar nenhum e não há e-mail parecido. São compras de setembro para trás,
        como o Olímpio (fora da base da agência). **Decisão do dono:** liberar à mão como o Olímpio, ou pedir antes o
        print ou a exportação das assinaturas ativas da Assiny.
90. **31/10, lista de ativos da Assiny (10.053 linhas: nome, telefone, e-mail, CPF; sem data de pagamento nem plano).**
    Dono: "confira se tem mais fora da base, caso tenha coloque"; depois "autoriza geral" e "subir todas no final, só
    não quero ficar aprovando a cada 5 min".
    - **Método, sem e-mail trafegando para conferir:**
      - cada e-mail virou um código (md5 em base64, 7 caracteres), calculado igual aqui e no Supabase;
      - o Supabase devolveu só os códigos de quem NÃO entra, pela mesma regra do `app_verificar_login_email` (base com
        acesso ou assinatura ativa, ou `crystal_compras` ativa; bloqueio de reembolso vence).
      - A conferência foi em 4 lotes de 1.000 e mais 2 de cerca de 3.000. A primeira versão da consulta passou de 60
        s; com junção agrupada foi rápida.
    - **Resultado:** 81 não entravam.
      - 65 sem cadastro nenhum (muitos são o e-mail da compra diferente do que a base tem: erros de digitação ou
        outro e-mail da mesma pessoa, com o mesmo telefone);
      - 1 com acesso vencido na base;
      - 15 bloqueados por reembolso ou cancelamento entre 26 e 31/10. A lista saiu antes desses eventos.
    - **Gravado em `crystal_compras`:** 66 liberações manuais (produto "Liberação manual", transação
      `manual-20261031-lista-ativos-assiny`, nota "data de pagamento e plano a conferir"); conferido: **66 entram**.
      - Entram também e-mails antigos da Assiny de quem já trocamos no suporte (Wilton, Wagner, Edson, Eduardo,
        Ramires, Valdinez). Os com erro de digitação não recebem código; os outros entram como conta separada.
    - **Erro meu, desfeito:** na primeira parte reativei 4 reembolsados (status anterior gravado na nota). Voltaram a
      `refunded`, com o `liberado_em` original tirado do evento de liberação; nenhuma linha ficou com a nota.
    - **Decisões do dono pendentes:**
      - os 15 reembolsados ou cancelados (3 são cancelamento de assinatura: em geral o acesso vale até o fim do
        período pago);
      - as datas de pagamento e o plano dos 66, para dar prazo ao acesso (hoje é sem prazo). A liberação manual não
        recebe cancelamento da Assiny, porque não tem o id da assinatura. Melhor caminho: exportação da Assiny com data,
        plano e id da assinatura.
    - Os arquivos com dados pessoais foram apagados da máquina; no repositório não entrou nenhum.
    - **Dono, 31/10: "A parte da lista tá concluída."** Os 15 reembolsados e as datas de pagamento ficam para
      depois ("depois vemos isso").
91. **31/10 ~10:30 UTC, Motor 2.0:** o workflow tinha morrido às 03:28 UTC num reinício.
    - Estado: M01–M06 implementados; correções de M01–M04 feitas; a correção do M05 estava pela metade (2 commits
      locais, agora enviados: `6757f71`, `2d23d3f`; o andamento parcial foi para `m2wip/M05-correcao`).
    - Retomado com o mesmo `wf_20561e77-3b0` e o mesmo `fase-1-args.json`. Faltam a verificação do M06, a correção do
      M05 e o fechamento da fase.
    - **31/10 11:19 UTC:** os 6 itens estão feitos, verificados e corrigidos (`painel/motor2` em `9407c4f`).
      - M05: sem achado de código; só o conflito com o M06, resolvido mantendo os dois.
      - M06: 1 achado baixo, corrigido em `02d3854` (a reserva que "pensa" recebia o teto do nível, abaixo do piso de
        1.500).
      - **Fechamento rodando:** revisão de segurança e revisão holística em paralelo; depois, o portão `completo`.
92. **31/10 ~17:00 UTC.**
    - **Dono: "pode subir os 15"** (os reembolsados ou cancelados da lista de ativos). Liberados em `crystal_compras`:
      status `active`, com a nota "liberado pelo dono apesar de <status> em <data>". Conferido: os 15 entram.
      - O webhook de reembolso também desliga a conta no app. Quem tinha conta pode precisar ser reativado no
        painel (Clientes › reativar) se reclamar.
    - **Motor 2.0, fase 1 FECHADA** (`painel/motor2` em `1b30a27`):
      - **Fechamento:**
        - segurança REPROVADO na primeira leitura, com 2 achados: ReDoS na triagem ("hahaha" repetido travava a
          Crystal) e o motor atual alterado pela correção do M06. Os dois foram corrigidos em `0b090b5`/`cbeaaa1`, e a
          segunda leitura deu **APROVADO**;
        - holística COM_ACHADOS (1 médio, 4 baixos), todos corrigidos (`5308be4`, `5209b9e`).
      - **Portão `completo`:** tudo verde, inclusive o e2e (285 passaram, 0 instáveis). Só falhou o teste de tempo
        conhecido, que também falha na base. Os `.pg` da Crystal (10 arquivos, 25 testes) passaram no Postgres
        descartável.
      - O que o dono confere: bloco "Fase 1 fechada" em `docs/motor2/andamento.md`.
      - `ux-harness/gate.sh` agora prefere o Chromium do scratchpad mesmo com `PLAYWRIGHT_BROWSERS_PATH=/opt/...` no
        ambiente (revisão errada).
    - **Fase 2 lançada:** M07, M08, M09 e M12, workflow `wf_ef439524-856`, args em `motor2-harness/fase-2-args.json`.
      **M10/M11 esperam a decisão do dono como encarregado de dados** (avaliação automática das conversas) e o
      `seguranca` antes do código.
    - **17:05 UTC, dono: "acelere isso".** A máquina roda só 2 agentes por vez (4 CPUs), então a fase 2 virou 3
      trilhos paralelos:
      - (a) aqui: Laboratório, M07 e depois M08, em `painel/motor2` (workflow `wf_734174e3-d91`,
        `fase-2-trilho-lab-args.json`);
      - (b) sessão na nuvem `session_01Hj4P7ACBisRvqCemDMavHR`: M09 em `m2t/M09`;
      - (c) sessão na nuvem `session_01Hj4P7AJHaVowve9JJ2hLN4`: M12 em `m2t/M12`.
      - As duas filhas nascem de `1b30a27`, usam o mesmo harness (workflow com verificador e corretor, `semFechamento`)
        e não mexem na hospedagem nem no CONTINUAR.
      - **Fechamento único no fim:** `fase-2-fechamento-args.json` (`somenteFechamento`, `integrar` m2t/M09 e m2t/M12).
        Ele junta os trilhos em `painel/motor2` e roda segurança, revisão holística e o portão completo.
      - O `motor2-fase.js` ganhou `branch`, `semFechamento`, `somenteFechamento`, `inicioFase` e `integrar`.
      - Check-in agendado para 18:35 UTC.
    - **18:36 UTC:**
      - (a) M07 feito (`7b49ef8`, `e4a1980`); a verificação do M07 e a implementação do M08 estão rodando.
      - (b) M09 implementado em `m2t/M09` (`3c7bf3f`, `35bccee`); o verificador da sessão filha está rodando.
      - (c) **M12 pronto** em `m2t/M12` (`8dce269`, `f132520`, `fa40505`). O verificador achou 1 problema, já corrigido
        (dois tetos possíveis; ficou um só, o do painel). Só cai o teste de tempo conhecido.
      - Próximo check-in às 20:05 UTC.
    - **19:56 UTC:**
      - (a) M08 implementado (`cadd91b`, `42a3c2e`); o verificador do M08 está rodando. O verificador do M07 achou 2
        problemas médios: a triagem do Laboratório 2.0 pode ignorar o histórico enviado, e os diálogos-modelo podem
        escapar da trava de saída; nos dois casos, nenhum teste percebia. O corretor do M07 está rodando.
      - (b) **M09 pronto** em `m2t/M09` (`a50c6e6`): 2 achados do verificador corrigidos; testes e e2e verdes.
        **Decisão do dono, aplicada no padrão do PRD (opção a):** no WhatsApp (sem vínculo com o app), a conta marcada
        recebe o 2.0 pelo telefone do webhook assinado, só quando o número casa com exatamente uma conta de cliente
        ativa. A opção (b) seria "WhatsApp só pelo interruptor global" (`contaDaConversa` volta a `null` sem vínculo).
      - (c) M12 pronto.
    - **20:00 UTC, dono: "foco no motor, me dê o horário de conclusão".** Estimativa passada (em Brasília):
      - fase 2 fechada por volta das **22h de hoje (31/10)**, com margem até 23h: verificador do M08 e corretores do
        M07 e do M08 até ~18h30; junção dos trilhos ~19h; segurança e revisão holística ~20h30; portão `completo` ~22h;
      - fase 3 parte de código (M13: aba Motor 2.0, portão e interruptor), emendada logo depois: por volta das **6h
        de amanhã (01/11)**;
      - M10/M11 dependem da decisão do dono; se ela vier, rodam em paralelo numa sessão na nuvem e fecham junto com o
        M13;
      - M14 só 30 dias depois da promoção, pelo próprio PRD. A promoção é do dono, depois do portão de 7 dias.
    - **20:00–20:05 UTC, decisões do dono:**
      - "acelere isso";
      - **"autorizo m10 e 11"** (como encarregado de dados);
      - **"não pode ser padrão ainda, será para testes, somente admins e superadmins terão acesso ao motor"**.
    - Viraram:
      - **A01** (fora do PRD, decisão do dono): só contas admin, e superadmin é admin, recebem o 2.0. Cliente, support e
        tech nunca recebem. A marcação vale só para contas admin (sai o interruptor da ficha do cliente). WhatsApp nunca
        2.0 (sai o caminho pelo telefone do M09). Promoção travada no servidor: `op_crystal_motor=2.0` recusado sem
        `MOTOR2_PROMOCAO_LIBERADA=true`.
      - **M13** com o botão de tornar padrão TRAVADO, com a ajuda literal "Travado por decisão do dono: o Motor 2.0
        está em teste, só para admins e superadmins."
      - **M10a** (sem código): desenho, autorização do dono registrada em `docs/crystal-api.md`, rascunho do texto de
        privacidade para revisão e parecer de segurança antes do código. Depois **M10** e **M11**.
    - Trilhos novos:
      - `session_01Hj4P77b2pkzf5Cv7wNTHDx`: junta M09 e M12 sobre o Laboratório (conflitos reais em `chatwoot-bot.ts`,
        `crystal.ts` e `operacao-config.ts`; não resolvi na pressa aqui) e faz A01 e M13 em `m2t/M13`;
      - `session_01Hj4P7977bQPtndrcJR9kog`: M10a, M10 e M11 em `m2t/M10`, a partir de `m2t/M09`.
    - **Fechamento único das fases 2 e 3:** `fase-23-fechamento-args.json`, que integra `m2t/M13` e `m2t/M10`.
    - **Nova previsão: ~2h de Brasília de 01/11** (margem até 4h). Check-in às 21:35 UTC.
    - **20:08 UTC, dono: "os nossos tokens vão aguentar?"**
      - As sessões mostram o limite SEMANAL da conta em **aviso** ("allowed_warning", sem uso extra ligado), com
        renovação na **segunda, 02/11, às 17h de Brasília**. O percentual exato não aparece.
      - Se bater, todas as sessões param até a renovação; o trabalho fica salvo nas branches e retoma do ponto.
      - Recomendação passada: pausar o trilho M10/M11 até a renovação (ele só tem utilidade depois de 7 dias de teste
        dos admins) e garantir hoje A01, M13 e o fechamento. A alternativa é ligar o uso extra na conta (pago à
        parte).
    - **21:36 UTC, check-in:**
      - (a) o contêiner reiniciou (uptime 0) e o Laboratório parou às 20:00. Enviado o commit local `b9fac2b` (testes do
        verificador do M07); o andamento parcial do corretor foi para `m2wip/M07-correcao`; o worktree antigo
        `cwm2/verif-M08` foi removido. Retomado com o mesmo `wf_734174e3-d91`.
      - (d) A01 feito em `m2t/M13` (`0128954`, `8f075d4`), sobre a junção de M09 e M12 (portão verde); M13 em
        andamento.
      - (e) a sessão do M10/M11 **não começou**: pede ao dono, na própria sessão, a frase "pode rodar o trilho M10 com
        o workflow e empurrar para m2t/M10". Fica parada, o que poupa o limite semanal. Se ela não rodar, o fechamento
        sai sem M10a, M10 e M11 (ajustar `fase-23-fechamento-args.json`).
      - Respondido ao dono "já está pronto pra testar?": ainda não.
        - Para testar é preciso publicar na VPS, e o GitHub Actions segue bloqueado por cobrança (as execuções morrem
          em 4 s).
        - Caminhos: liberar a cobrança, ou `app-construir` na VPS com um token só de leitura do código.
        - A publicação leva junto a segurança de 24/10 e as 3 ondas de UX.
        - **Decisão pendente:** o teto do M12 entra em US$ 1,00 (padrão do PRD) ou em US$ 10 até o dono decidir.
    - **22:29 UTC:**
      - **Laboratório pronto** (`painel/motor2` em `d12702d`). Os verificadores de M07 (2 médios) e M08 (1 baixo) só
        acharam falta de teste: o código estava certo, e os testes deles entraram (`b9fac2b`, `0c58e13`, `9dc5ea2`,
        `d12702d`). Portão verde, só o teste de tempo conhecido caiu.
      - Risco anotado pelo M07: com regras e exemplos na trava, uma resposta legítima muito parecida com um exemplo
        pode ser barrada; calibrar no Laboratório.
      - M13 implementado em `m2t/M13` (`20367c3`, `37da216`); a sessão filha está nas verificações de A01 e M13.
      - `fase-23-fechamento-args.json` ajustado para **integrar só `m2t/M13`**, com os itens M07, M08, M09, M12, A01 e
        M13. M10 e M11 entram depois, se o dono autorizar a sessão filha.
    - **23:09 UTC:**
      - **A01 e M13 prontos** em `m2t/M13` (`fbd5b26`). A01 sem achados; no M13, o verificador achou que o servidor não
        conferia o portão ao gravar o 2.0, corrigido em `ca7aa3e`. Portão verde.
      - Decisão anotada (padrão aplicado): no "Lado a lado", o 2.0 precisa de pelo menos 20 comparações e de 60% delas
        (12 de 20, 15 de 25), e não de 12 em qualquer total.
      - **Fechamento único lançado:** workflow `wf_57b5ca4a-95d`, `fase-23-fechamento-args.json`. Ele integra
        `m2t/M13` (que já traz M09 e M12) em `painel/motor2` (que já traz M07 e M08) e roda segurança, revisão holística
        e o portão completo. Check-in às 00:40 UTC.
    - **23:44 UTC:** a integração terminou. **`painel/motor2` em `31c3a61` já tem todo o código das fases 2 e 3**
      (M07, M08, M09, M12, A01, M13); no `rapido`, só o teste de tempo conhecido caiu. A revisão de segurança e a
      holística estão rodando; depois vêm as correções e o portão `completo`.
    - **00:42 UTC (01/11):** a segurança terminou com **2 achados baixos**, que a etapa de saída corrige: (1) o técnico
      consegue gravar o teto de gasto por cliente (M12), que vale para todos, sem senha nem palavra de confirmação;
      (2) o cartão "Clientes no teto hoje" devolve o nome das clientes numa rota do painel. O resto saiu limpo (pedido
      de cliente comum igual byte a byte ao de hoje, risco à vida ignora o teto, `TETO_CLIENTE` não chega à cliente).
      A holística ainda roda; depois vêm saída (correções + portão `completo`) e, se precisar, a segunda leitura de
      segurança. Próximo check-in às 02:15 UTC.
    - **02:10 UTC (01/11): FASES 2 E 3 FECHADAS.** O workflow `wf_57b5ca4a-95d` terminou (4 agentes, 2h54). A ponta
      **`painel/motor2` está em `2826c7d`** (o código é o de `96e12ff`; depois dele só entrou documento).
      - Os 7 achados foram corrigidos (`89ce1ff`, `5635ce1`), todos baixos:
        - os 2 da segurança: só o admin grava o teto; a rota do cartão não leva mais o nome, só "Ficha 1…n";
        - os 5 da holística: o portão compara os valores exatos; as caixas do portão travadas contra gravação ao
          mesmo tempo; o vínculo do Chatwoot é lido uma vez por turno; código morto apagado; comentários corrigidos.
      - Portão `completo` (porta 6400): tudo verde, com e2e 302/0, safari e audit. Só caiu o teste de tempo conhecido
        (`vazamento-camadas` › "menos de ~5 ms"). Os `.pg` dão 28/28.
      - Segunda leitura de segurança (eu, sobre `31c3a61..96e12ff`, com o checklist do agente): **APROVADO**, anotada
        no `andamento.md` (`2826c7d`).
      - Testes da revisão: `m2v/fase23-seguranca` e `m2v/fase23-holistica`. Os testes que vieram por cherry-pick estão
        em `painel/motor2`.
      - **Decisões do dono que ficaram (por escrito):**
        - Lado a lado: contar por proporção (60%) ou o literal do PRD (≥ 20 e ≥ 12)?
        - Conversa do app que passa pelo Chatwoot com vínculo: leva o 2.0 para o admin marcado. Fica assim?
        - A lista "Contas no Motor 2.0" está sem a data e sem o botão "Tirar" do PRD.
        - Com `MOTOR2_PROMOCAO_LIBERADA=true`, o aviso do Início diria "no ar".
        - Teto: US$ 1,00 ou US$ 10?
        - Imagens: liberar a cobrança do GitHub ou rodar `app-construir` na VPS.
      - **No iPhone, depois de publicar:**
        - M07: Laboratório no Safari.
        - M08: Lado a lado.
        - M09/A01: conta admin marcada, com texto, foto e áudio.
        - M13: aba Motor 2.0 a 390 px.
        - M12 (só admin): teto em 0,20, conversar até passar, conferir a frase, o push e "Ficha 1", mandar uma mensagem
          de risco e voltar o teto a 1,00.
      - **Letícia:** aprovar a frase do teto e os textos de sistema do 2.0.
      - **Próximo:** o roteiro de publicação da pilha inteira (segurança de 24/10 + ondas de UX + Motor 2.0; migrações
        `vm2_07`, `vm2_09` e o índice do M12). M10 e M11 continuam parados até o dono liberar na sessão
        `session_01Hj4P7977bQPtndrcJR9kog`.
    - **12:30 UTC (01/11):** o dono pediu o status. Nada mudou desde o fechamento: `painel/motor2` continua em `2826c7d`,
      não existe `m2t/M10` e a sessão do M10 segue esperando a frase do dono. O limite de 7 dias renova em
      02/11 às 20:00 UTC (17h BRT).
93. **02/11 ~20:20 UTC: decisões do dono e roteiro único de publicação.**
    - **Decisões (AskUserQuestion):**
      - teto por cliente **US$ 1,00** (o padrão);
      - Lado a lado pelo **literal do PRD** (≥ 20 comparações e ≥ 12 vitórias, em qualquer total);
      - Chatwoot com vínculo **leva o 2.0** para o admin marcado (fica como está);
      - publicação **tudo junto, numa janela**.
    - **Lado a lado mudado** no app em `20da7ee` (`painel/motor2`): teste primeiro (12/25 falhava antes), portão
      `rapido` verde (só o teste de tempo conhecido caiu) e andamento com as decisões.
    - **GitHub Actions voltou** (cobrança normalizada): o CI de `2826c7d` passou; o `imagens-vps` gerou `sha-2826c7d`
      em 01/11 e foi disparado de novo em `20da7ee` (02/11 20:15 UTC) para gerar **`sha-20da7ee`**.
    - **Roteiro único:** `crystal-em-casa/publicar-tudo-motor2.md` (segurança 24/10 + UX 1–3 + Motor 2.0).
      - Subida: `REF=97b5ad2… app-subir sha-20da7ee`.
      - Volta: `sha-088d07d`, sem volta de banco.
      - Migrações só aditivas: as 4 do Prisma (`pa23_01`, `ux1_01`, `vm2_07`, `vm2_09`) e as da Crystal (`uso_turnos`,
        `resumos`, índices).
      - Nenhuma variável nova; **não** pôr `MOTOR2_PROMOCAO_LIBERADA`.
      - Inclui a conferência de 10 minutos (cliente, painel, ligar o 2.0 na conta admin) e as listas do iPhone.
    - **Esperando o dono:** escolher o horário e rodar o roteiro. O M10/M11 pode ser liberado depois das 17h BRT de
      hoje (o limite renovou).
    - **20:27 UTC:** imagens **`sha-20da7ee` prontas** (run 41517525847: `api`, `web` e `crystal` verdes, audit limpo).
      O roteiro `crystal-em-casa/publicar-tudo-motor2.md` está liberado para o dono rodar.
    - **03/11:** o dono pediu o passo a passo exato da subida. Mandei na conversa e acrescentei ao roteiro o passo 0
      (abrir o terminal do navegador da Hostinger, `cd /root`). O script da VPS ainda é o antigo (`97b5ad2`), então o
      `app-subir` leva o `REF`.
    - **03/11, 1ª tentativa de subida:** `app-subir sha-20da7ee` parou em `== imagens`: "não baixou
      ...-api:sha-20da7ee". Parou antes de mexer em qualquer coisa (o script antigo baixa as 3 imagens antes do
      deploy), então **nada mudou no ar**. A imagem existe no ghcr.io: o log do job confirma o push de
      `crystal-web-chat-api:sha-20da7ee`. A causa mais provável é o login do Docker no ghcr.io vencido (token
      `read:packages`). Pedi ao dono `docker pull ... 2>&1 | tail -3`. Se der unauthorized/denied: token clássico novo,
      só com `read:packages` e 90 dias, `bash bootstrap-vps.sh app-ghcr` e rodar o passo 4 de novo.
    - **03/11:** o `docker pull` deu `error from registry: denied`, então é o **login do ghcr.io vencido** na VPS.
      Passei ao dono o token clássico novo (só `read:packages`, 90 dias), depois `app-ghcr` e o passo 4 de novo.
    - **03/11:** mandei ao dono o link já preenchido para criar o token
      (`github.com/settings/tokens/new?scopes=read:packages&description=VPS%20Crystal%20imagens`, validade de 90 dias).
    - **03/11:** token novo e `app-ghcr` feitos. O `docker pull` da API baixou, com o digest `sha256:31817f67…`, o
      mesmo do push no GitHub. Falta o dono rodar os passos 1 a 3 (senhas, `app-status` e `backup`), se ainda não
      rodou, e depois o `app-subir sha-20da7ee`.
    - **03/11, passos 1 e 2:**
      - Senhas: **1 conta admin ativa sem senha**. Depois da subida ela não entraria no painel, porque a porta da
        cliente fecha para a equipe.
      - `app-status`: tudo em `sha-088d07d`, com HTTPS 200.
      - Pedi ao dono para parar antes de subir: ver de quem é a conta (nome e e-mail só no terminal dele), definir a
        senha no painel atual (Equipe › abrir a conta › "Definir senha"; o `PUT /staff/users/:id/password` da 088d07d
        aceita o admin definir a senha de qualquer conta da equipe, inclusive a dele), conferir `(0 rows)`, e depois
        `backup` e `app-subir`.
    - **03/11:** o dono perguntou se dá para puxar as contas e as senhas. Respondi que as senhas não dá: o banco guarda
      só o hash scrypt, que não volta a ser a senha. Mandei a consulta que lista a equipe com "tem senha" e a data da
      última definição (`audit_log`, `user.password_set`), sem mostrar o hash. Quem esqueceu a senha recebe uma nova pelo
      "Redefinir senha".
    - **03/11:** o dono perguntou se existe redefinição de senha. Existe, nas duas versões:
      - o admin redefine a de qualquer conta da equipe (Equipe › conta › "Definir/Redefinir senha");
      - cada pessoa troca a própria em `/equipe/senha`, com a senha atual.
      - **Não existe "Esqueci minha senha"** por e-mail. Se o único admin perder a senha, não há comando na VPS para o
        app (o `atendimento-configurar --nova-senha` é só do Chatwoot). Recomendei ter pelo menos 2 admins com senha.
    - **03/11:** o dono definiu a senha da conta admin; a consulta das senhas voltou `(0 rows)`. Próximo: `backup`,
      `app-subir sha-20da7ee` (com o `REF`), `app-status` e `crystal-conferir`.
    - **03/11 ~00:30 UTC: `sha-20da7ee` NO AR.**
      - Backup antes: 4 bancos, na VPS e no R2 cifrado.
      - `app-subir` OK: as 3 imagens baixadas, `api.env` aceito pelo boot, os 3 serviços em `sha-20da7ee` sem rollback,
        HTTPS 200 e base do Supabase 200.
      - Volta: `REF=97b5ad2… app-subir sha-088d07d`, sem volta de banco.
      - Faltam `crystal-conferir`, a conferência das migrações e o teste no iPhone (cliente e admin com o 2.0).
    - **03/11, `crystal-conferir`:** serviços 1/1, o painel em `google/gemini-3.1-flash-lite`, canal `crystal`, a
      pergunta de teste respondida pelo modelo do painel (2,2 s, 6 trechos da base), OpenRouter com saldo US$ 46,50 e
      Supabase OK.
      - Os 3 "!" (sem chave do OpenRouter, busca desligada, memória sem banco) são **alarme falso**. Desde a segurança
        de 24/10 (C-13), o `/healthz` da Crystal sem o Bearer diz só `{ok:true}`, e o `crystal_conferir` do script
        chama `/healthz` sem o Bearer. Isso vale no script da VPS (`97b5ad2`) e também no do repositório (linha
        ~3434).
      - **Pendência:** mandar `{ headers: auth }` nesse `pegar(base + "/healthz")` antes da madrugada da segurança.
        Isso muda o sha256 do bootstrap; atualizar onde ele aparece.
      - Passei ao dono uma conferência com o Bearer, de dentro da API, que só imprime os booleanos.
    - **03/11: PROBLEMA depois da subida.** O dono abre Métricas no painel e aparece "Não consegui abrir o painel
      agora." Esse texto é do `StaffLayout`: o `GET /me` falhou com um erro que não é 401. Pelo relato, "o app sai do
      ar".
      - A rota e o serviço das métricas da API (`staff-metrics.ts`, `services/metrics.ts`) **não mudaram** entre
        `088d07d` e `20da7ee`; na tela, só formatação.
      - Hipóteses: a API ou a Crystal caindo por memória (limites do yaml antigo: API 1024M, Crystal 384M, web 512M) ou
        um erro da API.
      - Pedi ao dono: `docker service ps` dos serviços (reinícios e motivo), as linhas de erro (level 50/60) da API e
        da Crystal nos últimos 30 min, `docker stats` e se o chat dos clientes também cai. Até lá, não abrir Métricas.
        A volta (`sha-088d07d`) fica pronta se os clientes forem afetados.
    - **03/11: API e Crystal em laço de queda** (`task: non-zero exit (134)`, SIGABRT, o típico "JavaScript heap out of
      memory" do Node), a API às -3 min e -9 s, a Crystal às -5 s. Os clientes também são afetados. **Mandei voltar já
      para `sha-088d07d`**, guardando antes os logs em `/root/crash-api.log` e `/root/crash-crystal.log` para o
      diagnóstico.
      - Suspeitas: memória das métricas e do uso na versão nova (yaml antigo: Crystal 384M, API 1024M), ou a imagem
        base presa em `node:22.22.2-alpine` (INF-14).
      - Os erros de nível 50 da API ("Server has closed the connection", "Can't reach database server") são de
        **00:29:42 UTC**, a troca do Postgres no próprio `app-subir`: passageiros, não a causa. O abort 134 não sai
        em JSON. Pedi as linhas de texto (fora do JSON) dos logs guardados, depois da volta.
    - **03/11: causa confirmada na Crystal:** `FATAL ERROR: Reached heap limit Allocation failed - JavaScript heap out
      of memory`.
      - `/v1/uso` e `/v1/uso/motores` carregam **todas** as linhas de `uso_turnos` do período na memória
        (`d.uso.linhas(de, ate)` → `agregarUso`/`agregarMotores`). A 088d07d já fazia assim. A versão nova traz 7 colunas
        a mais por linha e chama esses endpoints mais vezes, inclusive em paralelo (métricas e painel), e estoura o
        heap do contêiner de 384M.
      - A API também saiu com 134; a causa dela ainda falta (linhas de texto do `/root/crash-api.log`).
      - Pedi a volta já e a contagem de `uso_turnos` (7 e 30 dias, total) no banco `crystal_agente`.
      - **Correção a fazer:** agregar sem carregar tudo (SQL ou lotes, e uma leitura só por período ao mesmo tempo) e
        folga de memória para a Crystal. O yaml só muda por um commit com o yaml antigo + memória, porque o script
        antigo usa o `REF`.
    - **03/11 ~01:40 UTC: VOLTA FEITA, `sha-088d07d` no ar de novo** (confirmado pelo dono). O `CLAUDE.md` foi corrigido.
      `docker stats` antes da volta: Crystal 98 MB de 384 MB em repouso, então o pico é o da agregação.
    - **03/11: pedido novo do dono:** "colocar uma atualização para a Crystal entender e responder em espanhol e
      inglês". O que isso envolve:
      - **A alma manda PT-BR 100%** (`prompt/crystal.md` linhas 23 e 62: "responda 100% em Português do Brasil",
        "IDIOMA OBRIGATÓRIO: Português do Brasil"). Mudar isso **é mexer na alma**, o que a regra do dono proíbe; precisa do
        OK explícito dele e da Letícia.
      - **A detecção de risco (`packages/shared/src/risco.ts`) só conhece português**: "quiero morirme" ou "I want to
        kill myself" não acendem o CVV. Isso é obrigatório antes de responder em outra língua.
      - A trava de vazamento é mais rígida em inglês e espanhol (5-gramas da alma com metade do piso): pode barrar
        resposta legítima, então precisa de teste.
      - Os contatos de ajuda (188, 180, 190, 192) são do Brasil.
      - Recomendei fazer depois da correção da memória, como entrega separada.
    - **03/11: o dono desistiu do espanhol/inglês ("Ignora") e pediu para subir o PRD agora.**
      - Medi a memória por linha de `uso_turnos`: ~500 B na linha do pg e ~250 B na mapeada, uns 750 B no pico.
      - Plano para subir já:
        - `app-subir sha-20da7ee` (com o `REF`);
        - logo depois, `docker service update`: Crystal com CPU 1, 1536M e `NODE_OPTIONS=--max-old-space-size=1024`; API
          com 2048M e `--max-old-space-size=1536`.
      - Antes, conferir a contagem de 30 dias (até ~300 mil, a folga sobra).
      - O roteiro ganhou a seção "03/11" e o passo 4b.
      - **O passo 4b tem de ser repetido a cada `app-subir`** até a correção no código (agregar no SQL ou em lotes,
        uma leitura por período) e o yaml novo.
    - **03/11, suporte (Giseli):**
      - **João Paulo:** o login no Supabase volta liberado (`t`), mas ele "segue sem conseguir". Pedi o print e o
        passo em que trava (o código chega? em que tela?).
      - **Carlos:** troca de e-mail pedida (o errado está na base, liberado; o novo ainda não existe). O telefone da
        base é de outro país e não bate com o que a Giseli mandou. Pedi a confirmação antes de trocar, porque trocar o
        e-mail entrega a conta.
    - **03/11: volume real e medição.**
      - `uso_turnos`: **398.126 linhas em 30 dias** e 176.389 em 7.
      - Rodei o `agregarUso`/`agregarMotores` de verdade (tsx) sobre 400 mil linhas sintéticas: **pico de ~370 MB de heap
        por pedido de 30 dias** e **6,5 s de CPU** no `agregarUso`. A conversa da Crystal espera nesse tempo; já era
        assim na 088d07d.
      - As 7 colunas novas empurraram o pico acima do contêiner de 384M.
      - Folga ajustada: Crystal com **2560M e heap de 2048M**, CPU 1; API com 2048M e heap de 1536M. Antes, `free -h` na
        VPS.
      - **Correção no código depois da subida:** agregar no SQL (ou em lotes) e uma leitura por período ao mesmo tempo,
        para tirar os 6,5 s de trava e a memória.
    - **03/11 ~14:35 UTC: `sha-20da7ee` NO AR de novo.** `app-subir` OK. O dono rodou a folga **antiga**: Crystal com
      1536M e heap de 1024, API com 2048M e heap de 1536. Os dois convergiram, sem `Failed` novo (os 134 da lista são
      de 14 h atrás); Crystal com 95 MB em repouso.
      - Pedi para subir a Crystal para 2560M e heap de 2048, porque 3 pedidos de 30 dias ao mesmo tempo passam de 1 GB.
        Antes, `free -h`. Depois, abrir Métricas e repetir a conferência.
    - **03/11:** o dono reenviou o mesmo print (Crystal ainda em 1,5 GiB). Repeti os 3 passos que faltam: `free -h`,
      Crystal para 2560M com heap de 2048, e o teste de Métricas.
    - **03/11:** `free -h` dá 15 GiB no total, 3,2 GiB usados e 12 GiB disponíveis (sem swap). Liberado subir a Crystal
      para 2560M.
    - **03/11: Crystal em 2,5 GiB** (`--limit-memory 2560M`, heap de 2048, CPU 1), convergiu, 88 MB em repouso; API em
      2 GiB. Nenhum `Failed` novo. Falta abrir Métricas para provar e fazer os testes no iPhone.
    - **03/11: o teste que derrubou passou.** O dono abriu Métricas: API e Crystal `Running`, sem `Failed` novo, e a
      Crystal em 97 MB depois das contas. **`sha-20da7ee` estável no ar.** Próximo: testes no iPhone (cliente, painel e
      Motor 2.0 na conta admin).
      - Depois: a correção no código (tarefa de agregar no SQL ou em lotes, com uma leitura por período) para tirar o
        passo 4b e a trava de ~6 s.
      - O Bearer no `crystal-conferir` continua pendente.
    - **03/11: "os e-mails não estão chegando" (Giseli, código de login).**
      - DNS do envio OK: DKIM `resend._domainkey` presente, `send.` com SPF e MX de retorno, DMARC `p=none`.
      - O código só não é mandado quando a conta não está liberada (desafio fantasma); o João Paulo está liberado.
      - Se o Resend recusa, a API loga `"e-mail: envio falhou"` com status e nome, e o app mostra erro de envio.
      - **Hipótese principal:** pico de logins depois da 1ª subida que caiu. Com a rotação do refresh (A5), uma
        renovação cuja resposta se perdeu durante as quedas derruba a sessão (reuso fora da tolerância), então muita
        gente entrou de novo ao mesmo tempo e pode ter batido no limite do Resend (429 ou cota do plano).
      - Alternativa: Hotmail/Outlook filtrando (spam) ou endereço suprimido no Resend por bounce anterior.
      - Pedi ao dono: a contagem das falhas de envio por tipo e status nos logs de 24 h, e o painel do Resend (Emails,
        busca pelo destinatário, status; e o uso/cota do plano).
    - **03/11: o dono pediu uma conta admin no e-mail pessoal dele.** Não tenho acesso ao banco da VPS nem ao painel,
      então passei o caminho a ele:
      1. Conferir se o e-mail já existe (`psql` em `users`, só papel, situação e se tem senha).
      2. Se não existe: Painel › Equipe › "Nova conta de equipe", papel admin, depois "Definir senha" e entrar por
         `/login/equipe`.
      3. Se já existe como cliente, a API recusa ("Já existe uma conta com esse e-mail"): ou usar um apelido com `+`,
         ou passar a conta para admin por SQL e definir a senha. Decisão dele.
      - Superadmin (gravar alma, base e bateria) é à parte: `app-definir SUPERADMIN_EMAILS`, o script da VPS aceita.
    - **03/11:** o e-mail pessoal do dono já é uma **conta de cliente** (`user`, ativa, sem senha). O app impede de
      propósito que um cliente vire equipe (A05 item 7: `ROLE_CHANGE_FORBIDDEN`) e que se crie outra conta com o mesmo
      e-mail (`EMAIL_EXISTS`); a porta da cliente não aceita equipe (A2).
      - Recomendei criar o admin com um apelido do mesmo e-mail (`+equipe`), que chega na mesma caixa se o Outlook.com
        aceitar o `+` (ele confere pelo código), ou com outro e-mail. A conta de cliente fica para testar como cliente.
      - Não sugeri trocar o papel por SQL: fura essa regra e não deixa auditoria.
    - **03/11: o dono pediu superadmin nessa conta admin nova.** Superadmin = conta **admin** cujo e-mail está em
      `SUPERADMIN_EMAILS` (api.env, via `.externos`), então vale para o apelido, não para a conta de cliente.
      - Passei os comandos: ler a lista atual de `.externos`, acrescentar o e-mail novo, gravar com
        `app-definir SUPERADMIN_EMAILS` (vale na próxima subida) e aplicar já com
        `docker service update --env-add SUPERADMIN_EMAILS=... crystal_app_app_api`.
      - Esse caminho evita um `app-subir`, que zeraria a folga de memória.
    - **03/11: "não chegou nada, vamos do 0".** O código do login da equipe não chegou no apelido `+equipe`. Junto com
      a queixa da Giseli, o envio de e-mail pode estar quebrado para todos.
      - Recomecei pelo envio. Passei um teste direto no Resend a partir da VPS: a chave e o remetente saem de
        `.externos` sem aparecer, e a resposta mostra o id ou o erro (cota, domínio, chave).
      - Também pedi as falhas de envio nos logs dos últimos 30 min e o que existe em `users` com o e-mail do dono.
      - Depois, a conta admin com um e-mail que chegue de verdade.
    - **03/11, resultado dos 3 testes:**
      - **O envio pelo Resend funciona:** `HTTP 200` com id, a partir da VPS com a chave e o remetente do app. Falta o
        dono dizer se o teste chegou no Hotmail (caixa de entrada ou spam).
      - **Nenhuma falha de envio** nos logs da API em 30 min.
      - **A conta admin `+equipe` existe (admin, ativa) mas SEM SENHA.** O login da equipe pede a senha antes de
        mandar o código, então o código nunca saiu: era isso. Pedi para definir a senha (Equipe › conta › "Definir
        senha") e tentar de novo.
      - Para a Giseli: como o app não registra falha, os códigos dos clientes saem. Se o teste não chegou no Hotmail,
        o problema é a entrega para Hotmail/Outlook (spam ou bloqueio): ver no Resend o status do id do teste.
    - **03/11:** o dono perguntou como definir a senha. Passei o caminho na versão nova: Equipe › conta › "Definir
      senha" (mínimo de 10 caracteres, com letras e números) › "Salvar senha".
      - Desde a segurança de 24/10 (A12), definir a senha de **outra** conta pede "Confirme que é você": um código vai
        para o e-mail do **admin logado**, não para o da conta nova. Pode ter sido esse o código que "não chegou".
    - **03/11: "Não encontrei o que você procurou" ao salvar a senha, depois do código.** É o 404 do
      `PUT /staff/users/:id/password`. A causa provável é `alvoProtegido`: se o `+equipe` já está em
      `SUPERADMIN_EMAILS`, um admin que não é superadmin não mexe numa conta superadmin, e a API responde 404 de
      propósito. O diálogo pede o código antes, por isso o erro aparece depois dele.
      - Passei: ler o valor que está valendo (`docker service inspect`, só a linha `SUPERADMIN_EMAILS`); tirar por uns
        minutos (`--env-rm`); definir a senha; pôr de volta (`--env-add` com o mesmo valor).
      - Se a lista estiver vazia, a causa é outra e vou aos logs.
    - **03/11: confirmado.** `SUPERADMIN_EMAILS` valendo na API: Letícia + `+equipe`. É o `alvoProtegido`. Ajustei o
      passo 2 para tirar só o `+equipe` por uns minutos (`T` = a lista sem ele), para a Letícia continuar
      superadmin. Depois, definir a senha e voltar com `$S`.
    - **03/11: senha do `+equipe` definida.** Faltam: devolver o superadmin (`--env-add` com a lista inteira, escrita
      por extenso caso o `$S` tenha sumido), gravar a lista em `.externos` (`app-definir`, vale nas próximas subidas),
      conferir `tem_senha = t` e testar o login em `/login/equipe`.
    - **03/11: superadmin devolvido.** `SUPERADMIN_EMAILS` = Letícia + `+equipe`, valendo na API (`--env-add`) e
      gravado em `.externos` (próximas subidas). Falta conferir `tem_senha = t`, ver se a folga de memória da API
      continua (o `--env-add` não mexe nos limites) e o dono testar o login em `/login/equipe`.
    - **03/11:** o dono disse que o login "vai direto para o código". Em `/login/equipe` está certo: a 1ª tela pede o
      e-mail **e a senha** juntos; depois vem o código. Se a 1ª tela pediu só o e-mail, é a porta da cliente
      (`/login`). Por ela, conta de equipe recebe a mesma resposta de e-mail desconhecido (A2) e **o código nunca é
      mandado**; pode ter sido o "não chegou nada" de antes.
    - **03/11:** o dono pediu a URL do login com e-mail e senha: `https://app.crystalnowpp.com.br/login/equipe`
      (título "Acesso da equipe"; a página não redireciona quem já está logado como cliente).
    - **03/11: o dono entrou com o `+equipe` (admin e superadmin).** Pediu o mesmo para a Letícia, num e-mail Gmail
      dela. Passei:
      - conferir em `users` se o e-mail já existe; se for cliente, usar o apelido `+equipe` do Gmail, que o Gmail
        aceita;
      - criar o admin pelo painel e definir a senha (logado com o `+equipe`, que é superadmin, então o
        `alvoProtegido` não barra);
      - acrescentar o e-mail na lista de superadmins (`--env-add` e `app-definir`, as 3 contas).
    - **03/11:** o Gmail da Letícia não existe em `users` (0 rows): segue com ele direto. Passei os comandos com o
      e-mail preenchido.
    - **03/11, situação dos casos da manhã (Giseli):**
      - **João Paulo:** continua liberado na base (`t`). O envio do app funciona (Resend 200, nenhuma falha no log), e
        o código do `+equipe` do dono chegou no Hotmail, então o Hotmail recebe os nossos e-mails.
        - Passei a conferência da conta dele no app (`users`: papel, situação e `crystal_contact_id` igual ao da base,
          ou 0 linhas se nunca entrou).
        - Pedi que ele tente de novo **agora**, pela porta da cliente, com o mesmo e-mail, olhando spam e "Outros".
      - **Carlos:** continua esperando a confirmação da Giseli (o telefone da base não bate) para trocar o e-mail; o
        novo ainda não existe.
    - **03/11, João Paulo:** a conta no app está certa (`user`, `active`, `crystal_contact_id` igual ao da base). Passei a
      consulta do último login e da última mensagem dele (UTC), para saber se ele já conseguiu entrar depois do aviso
      da Giseli.
    - **03/11: Carlos, e-mail TROCADO por ordem do dono** ("troca o e-mail e vida que segue, só precisamos dar acesso a
      ele urgente"). Rodei `app_aluno_trocar_email(contact_id, novo)` e o resultado foi `trocado`, origem `base`. O e-mail
      novo volta liberado (`t`) no `app_verificar_login_email`; o antigo não acha mais nada. Ele entra pela porta da
      cliente com o e-mail novo.
93. **04/11: análise geral das conversas da Crystal (áudio do dono).**
    - **Pedido** (transcrito localmente com faster-whisper, no scratchpad): "analisa todas as conversas, todo o
      histórico... quais são os principais problemas, as dores, sugestões de novos produtos, cursos, ascensões...
      especulando, só que com mais informação".
    - **Fontes no Supabase (só leitura):**
      - `leticia_crystal_chat_histories`: 1,08 mi linhas, nov/25 a out/26;
      - `..._archive`: 4,7 mi linhas;
      - `daily_stats`: 5,8 mi mensagens, 2,9 mi humanas, 280 mil áudios e 518 mil imagens, de ~10 mil usuários;
      - `lead_memories`: 7.648 resumos de ~1,4 mil caracteres;
      - `crystal_memoria_unica`: 1.560 resumos do app;
      - 9 produtos.
      - O banco do app na VPS (out/26 em diante) não está acessível daqui.
    - **6 agentes em paralelo**, com as regras em `scratchpad/analise/regras.md` (só SELECT, LGPD, nada que
      identifique):
      - 3 lotes de ~400 memórias;
      - mensagens reais (amostra, primeiras mensagens por sessão e pares pergunta→resposta);
      - números (uso, retenção, horário, vendas e reembolso);
      - clientes atuais do app (~350 resumos e 15 fichas).
    - Saída prevista: relatório anônimo e agregado para o dono e a Letícia (dores, personas, usos, oportunidades de
      produto, curso e ascensão). Nenhum conteúdo de cliente no repositório.
    - **04/11:** o dono autorizou todo SQL no Supabase ("pode parar de pedir permissão"). Criei
      `.claude/settings.local.json` (fora do git) liberando `mcp__Supabase__execute_sql` e `list_tables`. Os agentes da
      análise continuam instruídos a só ler.
    - **04/11:** os pedidos de permissão continuaram, porque a sessão não relê uma pasta de configuração criada depois
      de começar. Fiz o permanente: `.claude/settings.json` no repositório, commitado, com a mesma liberação do SQL;
      vale nas próximas sessões. Para esta, o dono escolhe **Auto** no seletor de modo ao lado da caixa de mensagem.
    - **04/11:** o dono perguntou da análise. Os 6 agentes ainda rodam e nenhum terminou. Lembrei que pedido de
      permissão parado segura o agente (modo Auto resolve).
    - **04/11:** ainda pedindo permissão. Contei nos agentes: além do SQL, eles usam muito **Bash** (de 19 a 40
      chamadas cada) e Write, para guardar e contar no scratchpad. Fora do modo Auto, cada uma pede permissão. Passei ao
      dono: modo Auto, ou "sempre permitir" para Bash e Write. Ofereci pausar os agentes e retomar depois. No fim, apagar
      do scratchpad os arquivos com conteúdo de cliente.
    - **04/11: 1 de 6 agentes terminou** (memórias, lote A: 398 lidas). O resumo anônimo está em
      `scratchpad/analise/resultados/1-memorias-A.md`. Destaques:
      - 67% solteiros buscando; dos que dizem a idade, 60% têm 35+;
      - 88% usam a Crystal para escrever ou aprovar mensagens;
      - dores principais: medo de parecer carente (30%), vácuo (25%), não sair da conversa para o encontro (25%) e não
        saber puxar assunto (25%).
    - **04/11: 2 de 6 terminaram** (+ clientes atuais do app: 360 resumos; `resultados/6-app-atual.md`).
      - 31% chegaram a um resultado concreto (encontro marcado ou realizado, namoro).
      - 24% dependem da Crystal para cada mensagem.
      - O cliente de hoje é mais focado e mais emocional que o do WhatsApp; o produto termina no primeiro encontro.
      - **Achados de segurança/LGPD para tratar depois:** a memória guarda @ e telefone de terceiras; 49,7% dos
        resumos estão cortados; casos de menores (17 anos) sem regra firme; "silêncio estratégico" prescrito para tudo.
    - **04/11: 3 de 6 terminaram** (+ memórias, lote B: 414 lidas; `resultados/2-memorias-B.md`). Confirma o lote A:
      - medo de parecer carente (42%) e vácuo somado à conversa que morre (40%);
      - 95% usam para escrever mensagens;
      - Instagram 57% contra Tinder 13%; a academia aparece em 31%;
      - golpe e pedido de PIX em 9%.
    - **04/11: 4 de 6 terminaram** (+ memórias, lote C: 409 lidas; `resultados/3-memorias-C.md`).
      - Ao todo, 1.221 memórias do WhatsApp e 360 resumos do app lidos.
      - Os três lotes batem: medo de parecer carente (30–42%), vácuo somado à conversa que morre (40–45%), não sair
        da conversa para o encontro (25–33%) e 85–95% de uso para escrever mensagens.
      - Do público que diz a idade, 57–68% têm 35+.
      - Faltam as mensagens reais e os números.
    - **04/11: 5 de 6 terminaram** (+ números; `resultados/5-numeros.md`). Destaques:
      - ~R$3,4 mi bruto na vida (estimativa); R$2,52 mi de abr a 12/10, 75% vindo de Meta Ads;
      - reembolso de 10–13%, com 19% em agosto (pane);
      - os 10% que mais usam geram 2/3 do volume;
      - 84% já mandaram print;
      - pico às 21h de segunda e terça;
      - a 1ª semana prevê a permanência (>100 mensagens: 69% ativos no 2º mês; até 10: 27%);
      - coortes desde junho retêm bem menos (limite de imagens em 16/07 e pane de agosto);
      - venda adicional quase zero (bumps 2,2%, pacote de imagens 4%);
      - o app começou abaixo do ritmo do WhatsApp (145–250 vendas por semana contra 300–440).
      - Falta o agente das mensagens reais.
    - **04/11: 6 de 6 terminaram** (+ mensagens reais; `resultados/4-mensagens-reais.md`). Destaques:
      - 62% das mensagens são co-piloto de paquera; 1 em 6 narra a conversa ao vivo;
      - 21% das mensagens são imagem, e 86% dos prints chegam sem legenda;
      - ler o print errado é 29% das reclamações;
      - mulheres percebem a IA ("parece ChatGPT");
      - falha de áudio de ~9% em outubro.
    - **04/11: RELATÓRIO PRONTO, "Raio-X da Crystal"**, publicado como página privada do dono:
      https://claude.ai/artifact/RtXtwtKQ5zvYizrL2Y6mNC (para a Letícia ver, o dono compartilha pelo menu da página).
      - Cópia em `auditorias/2026-11-04/analise-conversas/raio-x-crystal.html`. Os 6 resumos anônimos dos agentes e as
        regras deles estão em `.../analise-conversas/fontes/`. Nada identifica cliente nem terceira: busquei e-mail,
        @, telefone e CPF.
      - Seções: quem é o cliente, objetivos, as 15 dores, usos, 13 perfis, números do negócio, o app hoje, 19
        oportunidades (dentro do plano, cursos, ascensões) com evidência, 10 riscos e passos para 30/60/90 dias.
      - **Riscos de prioridade alta (regra antes de vender mais):**
        - menores de 17 anos sem regra firme;
        - risco à vida (conferir os contatos de ajuda fora do teto);
        - @, telefone e nome de terceiras na memória (LGPD);
        - consentimento e ética.
        - Todos podem ser travas fora da alma, como a de vazamento.
      - **Decisões que são da Letícia** (alma): tamanho das respostas, "minha voz" e o "silêncio estratégico" (24–30%).
      - O que falta medir: uso dentro do app (VPS), vendas de jan a mar, motivo do reembolso.
      - Scratchpad limpo dos arquivos com conteúdo de cliente que os agentes deixaram.
    - **04/11: o dono esclareceu que os produtos são à parte** (vendidos separado, para o mesmo público) e pediu
      precisão de "sniper". Pediu também para usar o que já tinha sido levantado, sem consultar o banco de novo.
      - Feita a página **"Mira de Produtos"**: https://claude.ai/artifact/1R4Qa4GtHWXbJxskdCJG41 (privada; cópia em
        `auditorias/2026-11-04/analise-conversas/mira-produtos.html`). O Raio-X ganhou um link para ela.
      - **Regra da mira:** a dor aparece em 10% ou mais; tem hora marcada (um gatilho na conversa); a Crystal sozinha não
        resolve; há sinal de que pagam. Isso corta as 19 ideias do Raio-X para 4.
      - **Os 4 tiros**, na ordem (nomes de trabalho, a Letícia decide):
        1. **Sem Carência**, 21 dias, R$ 97–147 (bump de R$ 47); alvo ~3.000–4.200 clientes.
        2. **Instagram Magnético**, R$ 97–147, com degrau de R$ 297 com revisão de perfil; alvo ~4.300–5.800.
        3. **Recomeço 35+**, mentoria em grupo, 8 semanas, R$ 997–1.997; alvo ~800–1.200. É onde está o dinheiro da
           base.
        4. **Depois Dela**, 30 dias, R$ 147–197; alvo ~1.100–1.700.
      - **Na reserva:** Do Encontro ao Namoro, Revisão de Perfil avulsa, Crystal Casal.
      - **Fora agora:** sexualidade e desempenho, os nichos e as melhorias do plano.
      - **Como mirar:**
        - e-mail "qual destes é você?" com 4 botões (o clique separa o grupo);
        - pré-venda de 7 dias antes de gravar (meta 3%; abaixo de 1%, arquiva);
        - depois, um cartão de oferta no app na hora do gatilho (é o app, não a Crystal, então a alma não muda);
        - nunca nos 7 primeiros dias, em mensagem de risco, com menor de idade, nem mais de uma vez por mês;
        - escalar na Meta com as frases dos clientes;
        - descadastro em um toque.
      - Nenhuma consulta nova ao banco: tudo vem dos 6 resumos anônimos.
94. **04/11, suporte: Fernandes, troca de e-mail.** Na base estava o domínio digitado errado ("gmeil" no lugar de
    "gmail"), liberado; o certo não existia em nenhum cadastro, e o nome do cadastro bate com o e-mail novo.
    - `app_aluno_trocar_email` → `trocado` (origem `base`).
    - Conferido: o novo entra no mesmo contato, liberado (`t`); o antigo não acha mais nada.
    - O e-mail mandado tinha maiúsculas e um espaço; foi gravado em minúsculas e sem espaço.
95. **04/11, suporte: João Paulo de novo, "não recebe os e-mails".**
    - Na base, continua liberado (`t`), com o mesmo contato de 03/11.
    - O domínio de envio está certo: DKIM do Resend, SPF no `send.` e DMARC `p=none`.
    - O app grava cada tentativa em `auth_events`, sem e-mail nem código: `otp_sent`, `rate_limited`, `otp_wrong`,
      `otp_expired`, `login_ok`.
    - Passei ao dono a consulta dos 7 dias desse contato (pelo `crystal_contact_id`, sem o e-mail no comando) e a
      contagem de "envio falhou" no log da API de 24 h.
    - Como ler o resultado:
      - `otp_sent` sem falha: o código saiu, então é o Hotmail (lixo eletrônico ou "Outros") ou um bloqueio no Resend.
        Ver o status do envio no painel do Resend.
      - `rate_limited`: pediu código demais; esperar uma hora.
      - nada: ele não está chegando ao login com esse e-mail; pedir o print da tela.
96. **04/11 tarde, suporte (Rafa e Giseli), 4 pedidos:**
    - **Tine:** domínio digitado errado ("htmail"). `app_aluno_trocar_email` → `trocado` (origem `base`); o novo entra
      liberado, o antigo não acha nada. O nome do cadastro é outro (provavelmente o e-mail de alguém da família), mas
      o começo do e-mail é idêntico, só o domínio mudou.
    - **Ramires:** já tinha sido corrigido em 31/10 (item 92): o e-mail certo está na base, liberado. O errado ainda
      aparece porque a lista de ativos da Assiny de 31/10 trouxe a compra com o e-mail digitado errado e virou uma
      liberação manual à parte (`manual-20261031-lista-ativos-assiny`). Não troquei nada: ele entra com o e-mail
      certo. A linha duplicada ficou como estava.
    - **Rubens ("não recebe o código", Outlook):** na base, liberado. Mesmo caminho do João Paulo (item 95): passei ao
      dono a consulta de `auth_events` dos dois contatos.
    - **Rafa (suporte):** liberação manual em `crystal_compras` (transação `manual-20261104-equipe-suporte`, status
      active, sem compra), para ela conhecer a Crystal pela porta da cliente. Volta liberada (`t`).
      - Se um dia ela precisar do painel, a conta da equipe usa outro e-mail (por exemplo, com `+equipe`), porque o
        mesmo e-mail não pode ser cliente e equipe.
      - Para tirar o acesso: `status='blocked'` nessa linha.
97. **04/11, resultado de `auth_events` (7 dias):**
    - **João Paulo:** um `otp_sent` em 03/11 17:46 BRT e nada depois.
    - **Rubens:** quatro `otp_sent` em 29/10, entre 04:28 e 04:35 BRT (pediu reenvio), e nada depois.
    - Nenhum dos dois digitou código (sem `otp_wrong`) nem foi recusado.
    - **Leitura:** o app enviou nas vezes em que eles pediram, mas nenhum dos dois tentou de novo com esse e-mail desde
      então. Se tentaram hoje, foi com outro e-mail ou em outro lugar.
    - Os dois e-mails são da Microsoft (Hotmail e Outlook), como os casos de 30–31/10.
    - **Pedido ao suporte:** cada um tenta agora, uma vez só, espera até 5 minutos e olha o lixo eletrônico e a aba
      "Outros". Depois roda-se a mesma consulta: se aparecer `otp_sent` de hoje, o app enviou, e o dono confere no
      painel do Resend o status do envio (entregue, devolvido ou bloqueado).
98. **05/11: o dono perguntou se dá para tirar o OpenRouter e ligar direto nos provedores, com projeção de economia.**
    - **O OpenRouter não cobra a mais por token** (preço de lista do provedor). O custo dele é a taxa de 5,5% na compra
      de crédito com cartão (mínimo US$ 0,80). Tirar o OpenRouter economiza só esses ~5,5%.
    - **Caminho recomendado: BYOK** (chave própria do Google e da OpenAI cadastrada no OpenRouter).
      - Até US$ 25 mil/mês de uso a preço de lista, o OpenRouter não cobra taxa; o provedor cobra direto.
      - A economia é a mesma de tirar, sem perder a reserva, o catálogo com preços nem a conta de custo.
    - **Atenção no código:** com BYOK, `usage.cost` vem ~0 e o custo real vem em
      `usage.cost_details.upstream_inference_cost`. A Crystal lê só `usage.cost` (`openrouter.ts` ~linha 408; o
      `conhecimento.ts` lê o mesmo para os embeddings).
      - Sem ajuste, o teto de US$ 1/dia (M12) e os painéis de custo zeram.
      - Ajuste pequeno: somar os dois campos. Fazer ANTES de ligar o BYOK.
    - **Tirar de vez** exige um cliente por provedor e refazer reserva, catálogo, tabela de preço e "não guardar a
      conversa". Mesma economia, muito mais trabalho e risco.
    - **O que roda direto hoje:** a transcrição de áudio já vai direto na Groq (whisper-large-v3-turbo), sem OpenRouter.
      Os embeddings da base (`openai/text-embedding-3-small`) passam pelo OpenRouter.
    - Modelo principal desde 23/10: `google/gemini-3.1-flash-lite` (US$ 0,25 entrada e US$ 1,50 saída por milhão);
      reserva `openai/gpt-4.1-mini`.
    - **Pedido ao dono:** o gasto real de 14 dias, pela consulta em `uso_turnos` (banco `crystal_agente`) ou em
      OpenRouter › Activity. Economia mensal = gasto de 14 dias × 30/14 × 5,5%.
99. **05/11: gasto real de 14 dias (`uso_turnos`): US$ 634,46 em 330 mil chamadas.**
    - **Por modelo:**
      - `openai/gpt-5.6-sol`: US$ 310,11 (49%) em só 11.850 chamadas, US$ 0,026 cada, 11,5x o Flash-Lite;
      - `google/gemini-3.1-flash-lite`: US$ 257,81 em 113 mil chamadas (US$ 0,0023 cada);
      - `anthropic/claude-haiku-4.5`: US$ 56,10 (US$ 0,0046 cada);
      - o resto: menos de US$ 10; embeddings US$ 0,51.
    - **Economia com chave própria (BYOK), 5,5%:**
      - sobre o total: ~US$ 75/mês (~R$ 410);
      - sem o GPT-5.6 Sol: ~US$ 38/mês (~R$ 210);
      - sobre o gasto mensal: com o total, ~US$ 1.360/mês; sem o GPT-5.6 Sol, ~US$ 695/mês.
    - **Suspeita:** o GPT-5.6 Sol é o incidente de 22–23/10 (modelo trocado no painel, ~US$ 13/hora), que cai dentro
      dos 14 dias. O Haiku e o 2.5 Flash devem ser de 23/10, antes da troca para o Flash-Lite.
    - Pedi a consulta por dia para confirmar e saber o ritmo atual.
    - **Achado maior que a taxa:** um modelo caro escolhido no painel custou num dia ~4 meses da economia do BYOK.
      Proposta (decisão do dono): lista de modelos permitidos na produção, ou aviso e confirmação de superadmin acima de
      um custo por resposta, e um alerta de gasto do dia.
100. **05/11 13:40, suporte (Rafa), 4 pedidos:**
    - Três trocas de e-mail com `app_aluno_trocar_email`, todas `trocado`. Conferido em cada uma: o novo entra no
      mesmo contato, liberado; o antigo não acha nada.
      - **Thomas** (origem `base`): e-mail totalmente outro, mas as iniciais do novo batem com o nome do cadastro.
      - **Windison** (origem `compra`): domínio digitado errado.
      - **Helton** (origem `base`): faltavam duas letras no começo do e-mail.
    - **Rafael ("não recebe o código", Outlook):** na base, liberado. Mesmo caminho do João Paulo e do Rubens: consultar
      `auth_events` do contato. O suporte mandou o CPF no pedido; não foi usado nem registrado.
101. **05/11 14:37–15:29, suporte, 4 pedidos:**
    - **Christian:** e-mail da empresa trocado para o Gmail (`trocado`, origem `compra`); o novo bate com o nome do
      cadastro. Conferido: o novo entra liberado, o antigo não acha nada.
    - **Ivan:** o e-mail que o suporte mandou como "cadastrado" não existe. O cadastro real é a compra de 30/10 com
      outro e-mail, do Outlook; é o único com esse sobrenome. Trocado para o Gmail novo (`trocado`, origem `compra`); as
      iniciais do novo batem com o nome. Conferido: o novo entra liberado, o antigo não acha nada.
    - **Alex → Marcos: NÃO TROCADO.** O cadastro está no nome de Alex e o e-mail novo é de um Marcos. Trocar entregaria a
      conta a outra pessoa. Pedido ao suporte: print da compra (nome e e-mail) ou confirmação de que é a mesma pessoa.
    - **Walber ("não recebe o código", Gmail):** na base, liberado. Entra na consulta de `auth_events` (com o Rafael, o
      Rubens e o João Paulo). O CPF do pedido não foi usado nem registrado.
102. **05/11: o dono pediu alternativas de login ou um jeito de o código chegar mais rápido (Hotmail e Outlook).**
    - **Diagnóstico no código** (`painel/motor2`):
      - o código vale só **5 minutos** (`OTP_TTL_S=300`), e Hotmail/Outlook costumam segurar e-mail de remetente novo
        por alguns minutos;
      - **"reenviar" gera um código novo e mata o anterior** (`routes/auth-otp.ts` ~283): o e-mail atrasado chega com
        código morto. O Rubens apertou reenviar 3 vezes em 7 minutos;
      - o assunto não traz o código ("Seu código de acesso à Crystal");
      - a tela já tem `autocomplete="one-time-code"`;
      - o domínio está certo (DKIM, SPF, DMARC `p=none`).
    - **Já, sem publicar:** `docker service update --env-add OTP_TTL_S=900 crystal_app_app_api`, para o código valer
      15 minutos. Some no próximo `app-subir`, como o passo 4b, porque `OTP_TTL_S` não está na lista do `app-definir`.
    - **Pacote 1, pequeno (proposto):**
      - o reenvio manda o MESMO código enquanto vale;
      - código no assunto;
      - prazo de 15 min como padrão, e `OTP_TTL_S` no `app-definir`;
      - ajuda "não chegou?" na tela.
      - Opcional, decisão do dono: o suporte gera um código para o cliente pelo painel, depois de conferir a
        identidade, com auditoria.
    - **Pacote 2, alternativas (precisa de conta externa):**
      - código pelo WhatsApp (API oficial da Meta, modelo de autenticação, telefone da compra);
      - "Entrar com Microsoft/Google" (o e-mail precisa bater com o da compra);
      - Face ID (passkey) depois do primeiro acesso.
    - **Medição por domínio:** `auth_events` `otp_sent` → `login_ok` em 30 min, juntando com o domínio de
      `users.email`. A consulta foi passada ao dono.
103. **06/11: Pacote 1 do login FEITO** (o dono: "pode fazer o pacote 1"; o botão do suporte, opcional, ficou de fora).
    - App: branch `painel/login-codigo` em **`60a2487`**, sobre a `20da7ee` que está no ar. Worktree em
      `/home/user/cw-login`.
    - **O que muda:**
      - o reenvio manda o MESMO código (`codeEnc` cifrado com ENCRYPTION_KEY no desafio; só é reaproveitado se bater
        com o `codeHash`; desafio antigo sem o cifrado gera outro);
      - as tentativas não zeram com o mesmo código;
      - o assunto passa a ser "123456 é o seu código de acesso à Crystal";
      - `OTP_TTL_S` padrão 900;
      - textos da tela: aviso do Hotmail, "Reenviado! É o mesmo código…", "Não chegou?" com o assunto novo.
      - Também: o teste do aviso de evento aceita hora cheia ("11h"); antes falhava conforme o relógio.
    - **Verificação:** portão rápido verde; e2e `otp` e `login-email` verdes; 6 testes novos, 5 falham no código antigo
      (provado), e o da conferência do hash falha sem ela.
    - CI e `imagens-vps` disparados em 06/11 ~14:09 UTC.
    - Roteiro: `crystal-em-casa/publicar-login-codigo.md`.
      - Ordem: backup, `REF=97b5ad2… app-subir sha-60a2487`, o passo da memória (4b), `crystal-conferir`, teste no
        iPhone com uma conta Hotmail.
      - Volta: `sha-20da7ee` e o 4b. Sem SQL.
    - **06/11 ~14:40 UTC: o CI do `60a2487` FALHOU no job "e2e (login só com e-mail)"**
      (`playwright.email.config.ts`). Dois testes contavam com o código de 5 min:
      - (c) adiantava o relógio 3 min e esperava o aviso do último minuto;
      - (d) esperava "Ele ainda vale por 4:58", e agora aparece "14:58".
      - As outras partes passaram: o portão do CI (tipos, lint, 4 suítes, build, Safari) e o audit. O e2e completo
        ainda rodava.
      - Corrigido no **`d8f6dfc`**, só nos testes: (c) conta pelo `expires_in_s`, como o `otp.spec` já fazia; (d) aceita
        minutos com dois dígitos. Local: 10 de 10 nessa configuração.
      - O `gate.sh` não rodava essa configuração; agora tem a etapa `e2e-email` no `e2e` (quando a spec é a
        login-email), no `completo` e no `ci`. Era por isso que o portão ficou verde e o CI vermelho.
      - Novo CI e novo `imagens-vps` disparados no `d8f6dfc`.
      - Roteiro e CLAUDE.md passam a dizer **`sha-d8f6dfc`**. O `sha-60a2487` não deve ser publicado.
    - **06/11 15:17 UTC, situação do `d8f6dfc`:**
      - verdes: CI gate, audit, e2e (login só com e-mail) e as imagens `sha-d8f6dfc` (API, web, Crystal);
      - o e2e completo ainda roda (começou 14:41);
      - o run do `60a2487` foi cancelado (substituído).
      - Nova conferência agendada para 15:42 UTC.
    - **06/11 15:25 UTC: CI do `d8f6dfc` TODO VERDE** (run 42235950388: gate, audit, e2e completo e e2e do login só com
      e-mail). As imagens `sha-d8f6dfc` já estavam prontas (run 42235961835).
      - **Pronto para o dono publicar** pelo `crystal-em-casa/publicar-login-codigo.md`: backup,
        `REF=97b5ad2… app-subir sha-d8f6dfc`, o passo da memória (4b), `crystal-conferir` e o teste no iPhone com
        Hotmail.
      - Volta: `sha-20da7ee` e o 4b.
104. **06/11 ~16:50 UTC: o dono subiu a `sha-d8f6dfc`, e ela DESFEZ a "Dores" que estava no ar.** Falha minha.
    - O `app-status` de antes mostrou **`sha-1db2e16`** no ar, não a `sha-20da7ee` que este CONTINUAR e o CLAUDE.md
      diziam.
    - A `1db2e16` é a branch `painel/dores-fase-2` do app: a `20da7ee` mais 84 commits de outra sessão, de 05/11.
      - A Análise com as leituras da IA a cada 6 horas.
      - O disparo de avisos por dor, com janela de conflito de 24 horas.
      - Migrações `wad1_01_aluno_dores`, `wad2_01_analise_leituras` e `wad3_01_disparo_por_dor`.
    - O login (`painel/login-codigo`) foi feito sobre a `20da7ee`. Ao subir, o código da Dores saiu. O banco ficou com
      as colunas novas, por isso o app subiu normal.
    - **Risco:** um aviso agendado "por dor" ser tratado pela versão antiga, que não conhece o filtro.
    - **Pedido ao dono:** voltar já para `sha-1db2e16`, com o 4b.
    - **Correção:** branch `painel/dores-login` = `1db2e16` + os dois commits do login, que entraram sem conflito:
      `7460351`, e no topo **`2172ea9`**. Worktree em `/home/user/cw-dores-login`. Portão rodando; depois, CI e
      imagens.
    - **Lição:** antes de montar uma versão para publicar, conferir a tag NO AR pelo `app-status` (perguntar ao dono)
      e partir dela. Não confiar só no CLAUDE.md, porque outra sessão pode ter publicado.
    - **Portão da `painel/dores-login` (`2172ea9`): verde** no rápido e no e2e do login (otp + login-email, nos dois
      modos). Branch enviada; CI e imagens disparados.
    - **Achado: o CI da própria `1db2e16` (Dores) estava VERMELHO desde 05/11** (run 42073318016, job e2e, 4 falhas).
      As três causas vêm da própria Dores, não do login:
      1. a folha "Mais" do admin ganhou "Análise": o teste não esperava;
      2. a ficha ganhou o bloco "Dores" antes de "Conta": o teste não esperava;
      3. **defeito real de acessibilidade:** no filtro "Dor" da lista de clientes, as caixas ficam numa linha de 20 px,
         abaixo dos 44 px de toque (auditoria móvel, admin, 360–412 px).
    - Corrigido na `painel/dores-login`:
      - os dois testes passam a esperar a Análise e a Dores;
      - o `FiltrosSheet` usa `label` com `min-h-11 items-center` e caixa `h-5 w-5`, o padrão do painel.
      - Portão do `equipe.spec` + `mobile-audit.spec` rodando.
    - A sessão da Dores (`session_01Hj4P78CKMixHXknoryoVpW`) pode continuar mexendo na `painel/dores-fase-2`. A base
      para publicar passa a ser a `painel/dores-login`.
    - **06/11 ~17:30 UTC: `cd2705a` na `painel/dores-login`** (filtro "Dor" com 44 px + testes da equipe com Análise e
      Dores). Portão rápido verde; `equipe.spec` + `mobile-audit.spec` 47 de 47; o e2e do login já estava verde.
      - Push feito; CI e `imagens-vps` disparados.
      - Roteiro `publicar-login-codigo.md` e CLAUDE.md passam para **`sha-cd2705a`**, com volta `sha-1db2e16`.
      - O e2e de WebKit (`mobile-audit` no Safari) só roda no CI: o ajuste é o mesmo CSS.
    - **06/11 18:24 UTC, CI do `cd2705a` (run 42262560775):**
      - verdes: gate, audit, e2e (login só com e-mail) e as imagens `sha-cd2705a` (run 42262565117);
      - **o job e2e completo travou 50 min em "Install Playwright browsers"**, antes de qualquer teste. Cancelado;
        rodar de novo só os jobs que falharam (o único re-run permitido: morreu na instalação).
    - **06/11 18:30 UTC:** no re-run (tentativa 2) o "Install Playwright browsers" passou em 46 s e os testes do e2e
      completo começaram. Conferência marcada para ~19:00 UTC.
    - **06/11 19:20 UTC: CI do `cd2705a` INTEIRO VERDE** (run 42262560775, tentativa 2).
      - e2e completo (Chromium e WebKit): 352 passaram, 7 pulados, nenhum instável, 50 min;
      - gate, audit, e2e (login só com e-mail) e imagens `sha-cd2705a` já estavam verdes.
      - **Liberado para o dono publicar a `sha-cd2705a`** pelo `crystal-em-casa/publicar-login-codigo.md` (backup,
        `app-subir` com o `REF`, passo da memória, `app-status`, `crystal-conferir`, teste no iPhone com Hotmail).
        Volta: `sha-1db2e16` + passo da memória.
      - Falta ainda o dono confirmar se voltou para a `sha-1db2e16` (pedido de ~17:00 UTC). Se não voltou, pode ir
        direto da `sha-d8f6dfc` para a `sha-cd2705a`: ela traz a Dores de volta.
105. **06/11, suporte, 2 pedidos de troca de e-mail:**
    - **Juninho (Wilson):** a base tinha o Hotmail com "10"; trocado para o Hotmail com "30" (`app_aluno_trocar_email`,
      `trocado`, origem `base`). Conferido: o novo entra liberado, o antigo não acha nada.
    - **Gervazio: nada a trocar.** O Gmail novo é o da compra original (Assiny, junho), e já entra liberado. O Outlook é
      uma liberação manual de 31/10 (`manual-2…`), que segue ativa. Os dois e-mails entram, mas são duas contas
      separadas no app: o histórico das conversas feitas pelo Outlook não aparece no Gmail.
106. **07/11: o dono perguntou como ver se houve compra de pacote extra de imagens.**
    - **Onde olhar:**
      - **Supabase**, tabela `crystal_compras_eventos`: todo evento da Assiny fica ali. O pacote aparece com
        `acao = 'ignorado_produto'`, porque não libera o app.
      - **Banco do app, na VPS:** `imagem_extra_lancamentos` (`origem` = `compra`, `manual` ou `consumo`, e estorno),
        `imagem_creditos_pendentes` (comprou sem ter conta no app) e `system_settings` (`op_imagens_pacotes`).
    - **Achado no Supabase:** 2 compras aprovadas do "Pacote de Imagens Crystal - 30img" (produto
      `7171e0cf-9d55-4d69-9a43-a25b2773e6a7`).
      - 22/10 às 20:45, transação `c17ce7b2…`;
      - 31/10 às 19:26, transação `60256222…`;
      - nenhum reembolso.
    - **Falta conferir no banco do app** se as duas viraram crédito. Comando passado ao dono, só leitura e sem e-mail.
107. **07/11: o dono perguntou se o Motor 2.0 está ok.** No código, sim: a `sha-cd2705a` contém a `20da7ee` inteira.
    - O que a Dores mudou no motor da Crystal foi só acréscimo:
      - a leitura de dores (tipo de uso `dores`);
      - o Laboratório com print;
      - o `idDoContato` movido para `contato.ts`.
    - A triagem, as regras, os exemplos, o perfil e a trava de vazamento ficaram iguais, e os testes da Crystal passaram
      no CI do `cd2705a`.
    - Continua só para os admins marcados, com a promoção travada.
    - Ainda pendentes:
      - M10/M11;
      - a correção da memória (#57), por isso o passo da memória continua obrigatório depois de todo `app-subir`.
    - Como ele roda na produção: não dá para ver daqui. Pedir o `crystal-conferir` depois da subida.
108. **07/11: o dono perguntou por que o M10 e o M11 não foram feitos.**
    - **M10:** um avaliador automático lê, todo dia, as conversas dos clientes e manda cada resposta para outro modelo,
      que marca 6 defeitos com sim ou não.
      - É um uso novo do dado do cliente (LGPD).
      - O próprio PRD exige, antes do código, a autorização do dono como encarregado de dados, o texto de privacidade
        atualizado e o parecer do agente `seguranca`.
      - A autorização nunca veio.
    - **M11:** é a tela desses números, mais o filtro por motor na amostra 👍/👎. Depende do M10.
    - **31/10:** o limite semanal de uso estava em aviso. Recomendei pausar esse trilho, que só serve depois de 7 dias de
      teste dos admins. A sessão filha (`session_01Hj4P7977bQPtndrcJR9kog`) ficou esperando a frase do dono, que não
      veio.
    - **Consequência:** o portão de promoção (M13) lê os critérios do M10 e as avaliações por motor do M11
      (`lerCriterios` e `lerHumanas` em `motor-dois.ts`).
      - Sem eles, o portão fica incompleto e tornar o 2.0 padrão é recusado (`MOTOR2_PORTAO_INCOMPLETO`), além da trava
        `MOTOR2_PROMOCAO_LIBERADA`.
      - Para o 2.0 chegar a todos os clientes, é preciso o M10/M11 ou mudar o portão.
109. **07/11: o dono perguntou o que é o Motor 2.0 e como ele está funcionando.**
    - Explicado em linguagem simples, a partir do PRD `docs/motor2/PRD-motor-2.0-crystal.md`:
      - triagem sem IA em 4 níveis;
      - as 27 regras inteiras, com cache;
      - os 168 diálogos-modelo só em tática e print;
      - perfil único no lugar de 3 memórias;
      - a alma sem mudança.
    - **Funcionamento real: não dá para ver daqui.** Passada ao dono a consulta (só leitura) de `uso_turnos` desde
      03/11 14:30 UTC, por motor e nível, com turnos, contas, custo médio, tempo médio, erros, respostas cortadas e %
      de cache.
    - Esperando o resultado.
110. **08/11: "está só para os superadmins?" Resposta: só para as contas de admin MARCADAS.**
    - Regra A01 (`contaNoMotorDois`: papel `admin` + `users.crystal_motor = '2.0'`).
    - Superadmin é um admin com o e-mail em `SUPERADMIN_EMAILS`: só entra se for marcado. Um admin comum marcado também
      entra.
    - Cliente, suporte e técnico ficam no atual, mesmo marcados no banco. O WhatsApp fica sempre no atual.
    - Quem marca: um admin, na lista "Contas no Motor 2.0" (`PUT /staff/users/:id/motor`).
    - O dono também pediu os artefatos. Abertos e passados os links:
      - Raio-X: https://claude.ai/artifact/RtXtwtKQ5zvYizrL2Y6mNC
      - Mira de Produtos: https://claude.ai/artifact/1R4Qa4GtHWXbJxskdCJG41
111. **08/11: o dono perguntou quem está na lista de teste do Motor 2.0.**
    - Não dá para ver daqui: fica em `users.crystal_motor`, no banco do app.
    - Passada a consulta (só leitura): contas admin e as marcadas, com as respostas do 2.0 desde 03/11 e a última delas.
    - Também dá para ver no painel: lista "Contas no Motor 2.0".
    - Esperando o resultado.
112. **08/11: o dono perguntou que produtos fazer para o público que mais usa a Crystal.**
    - Respondido com a Mira de Produtos de 04/11, sem levantar de novo:
      - 4 produtos para testar primeiro: Sem Carência, Instagram Magnético, Recomeço 35+ e Depois Dela;
      - 3 na reserva;
      - teste por pré-venda de 7 dias.
    - **Correção do item 106 (pacote de imagens):** as "2 compras" do Supabase contam só desde 10/10.
      - `crystal_compras_eventos` começa em 10/10, quando o n8n passou a ser nosso.
      - Pelos dados de venda do Raio-X (abril até 12/10): 426 compradores do pacote de 30 imagens a R$ 29,90, cerca de
        4% da base, uns R$ 18 mil e 22% de recompra; o pico foi na semana de 13/07, com 102.
      - **Desde 10/10:** 2 pacotes em 774 compras aprovadas (0,26%), uma queda forte.
      - Suspeita: o link de compra do pacote (`imagens_checkout_link`) vazio no painel. Nesse caso a mensagem do limite
        manda falar com o suporte e não oferece o pacote.
      - A consulta do item 106 mostra esse valor.
113. **08/11: o dono pediu mais produtos, escritos no chat.** Feito só com os dados do Raio-X e das fontes de 04/11,
     sem consulta nova.
     - 12 ideias além dos 4 da Mira:
       1. Crystal Pro;
       2. Do Chat ao Encontro;
       3. Clube Crystal;
       4. Caso Analisado;
       5. Primeiro Passo (tímidos);
       6. Vida Real (academia e presencial);
       7. Conversa que Não Morre;
       8. Não Caia em Golpe;
       9. Fotos que Atraem;
       10. Pai Solteiro;
       11. Cuidar da Cabeça (indicação de terapia);
       12. Crystal Vitalícia na renovação de fevereiro de 2027.
     - Recomendados primeiro: Crystal Pro, Do Chat ao Encontro e Clube Crystal.
     - Nada decidido; a Letícia aprova nomes e promessas.
114. **08/11: o dono quer mandar um vídeo para todos os clientes do app.**
     - O app não toca vídeo dentro da conversa: não há player, e a mensagem tem só texto e um botão com link `https://`.
     - **Caminho:**
       1. Subir o vídeo no YouTube como "Não listado" (ou no Vimeo).
       2. No painel, Mensagens › Nova mensagem › "Mensagem da Crystal": título, texto, botão "Assistir ao vídeo" com
          o link, público "Todas as clientes ativas".
       3. "Enviar teste para mim" (obrigatório) e depois "Agora" ou "Em data e hora".
     - Dica: descrever o vídeo no texto e marcar "A Crystal lembra desta mensagem". Ela não vê o vídeo; só sabe do
       assunto pelo texto.
     - **Achado de texto:** o painel diz "Todas as clientes ativas", "Clientes escolhidas" e "a cliente" no feminino. O
       público é masculino; vem do U59, que trocou "aluna" por "cliente" mantendo o feminino. Oferecido corrigir.
115. **08/11 19:54 BRT: o dono perguntou se a Crystal pode mandar o vídeo dentro da conversa até as 21h.**
     - **Hoje, não.** Seria preciso:
       - um player na bolha da Crystal;
       - liberar o YouTube na política de segurança do web (CSP);
       - testes, CI (o e2e leva cerca de 50 min), imagens e a subida pelo dono.
     - Não cabe com segurança em 1 hora, e a `sha-cd2705a` ainda não subiu.
     - **Para hoje:** mensagem da Crystal com o botão "Assistir ao vídeo" (item 114). Funciona já: no iPhone abre no
       app do YouTube ou no Safari.
     - Silêncio provável das 22h às 8h (o formulário mostra o horário certo): enviar antes das 22h.
     - **Oferecido para a próxima versão:** vídeo tocando dentro da bolha da Crystal (embed do `youtube-nocookie.com`),
       se o dono pedir.
116. **08/11 ~20:00 BRT: o dono mandou o link do vídeo no Google Drive** (arquivo `1D9-OBpmaL1F5b-nNFpsG5nsEhyV4ImsS`).
     - Conferido pelo conector do Drive:
       - MP4 de 4,5 MB, da conta da Crystal no Drive;
       - "qualquer pessoa com o link" pode ver: abre para os clientes sem pedir acesso.
     - Passado para usar no botão da mensagem.
     - Ressalva: o Drive pode limitar quando muita gente abre ao mesmo tempo. Se aparecer "muitas pessoas
       visualizaram", trocar o link pelo YouTube "Não listado".
     - O conteúdo do vídeo não foi visto (o conector dá só os dados do arquivo).
117. **09/11: o dono disse que foi feita uma otimização e pediu para ver onde ficam os vídeos enviados.**
     - Outra sessão fez a branch `painel/video-disparos` (`fdc76351`, 09/11 14:51 BRT): vídeo na "Mensagem da Crystal".
       - Base: `1db2e16`, mais `painel/pacote-imagens` (`897f1ac6`) e `fix/memoria-whatsapp` (`155b7af5`).
     - **Onde fica o vídeo:**
       - na VPS, no volume Docker `app_uploads` (`/app/uploads` da API, `UPLOAD_DIR` no `api.env`), a mesma pasta das
         fotos e áudios dos clientes;
       - arquivos `aviso__<uuid>.mp4` e a capa `aviso__<uuid>.jpg|webp`;
       - sobrevive ao `app-subir` e entra no `backup` (tar dos uploads);
       - não vai para Drive nem YouTube.
     - **Regras:**
       - só MP4 (o `.mov` do iPhone, marca `qt`, é recusado), até 50 MB, capa até 300 KB;
       - só quem recebeu o aviso baixa (e a equipe com acesso), com Range e cache `private, immutable`;
       - o vídeo de aviso enviado fica guardado enquanto o aviso existir;
       - o vídeo enviado e não usado em 24 h vira órfão e é apagado com 48 h.
     - Servido direto pela VPS, sem CDN (`api.` é cinza): cada aparelho baixa uma vez.
     - **ALERTA:** a `painel/video-disparos` NÃO tem o login (`7460351`, `2172ea9`) nem a correção do CI da Dores
       (`cd2705a`); o e-mail ainda sai com "Seu código de acesso à Crystal" e o padrão do `OTP_TTL_S` é 300.
       - Publicar como está tira o Pacote 1 do login, como aconteceu com a Dores em 06/11.
       - Recomendado: juntar a `painel/dores-login` nela antes de publicar. Perguntado ao dono.
118. **09/11: "quanto tempo ele armazena?" (o vídeo do disparo, na `painel/video-disparos`).**
     - **O arquivo, na VPS:** para sempre. O vídeo fica enquanto o aviso existir; a retenção nunca apaga `notices` ("a
       `notices` fica") e não há rota para apagar um aviso enviado (só modelos).
       - Só o envio que nunca virou mensagem some: é órfão em 24 h e é apagado com 48 h.
     - **A bolha na conversa do cliente:** segue a retenção das mensagens (`message_retention_days`, em Configurações ›
       Retenção). Sem valor, nada é apagado. A entrega some junto.
       - O vídeo é lido do aviso, não da mensagem, e por isso a retenção das mensagens não apaga o arquivo.
     - Disco: até 50 MB por vídeo. Por exemplo, 1 vídeo de 20 MB por semana dá cerca de 1 GB por ano.
119. **09/11 ~17:00 BRT: o dono pediu que o vídeo fique só 48 h ("para não ocupar memória") e que os números
     continuem** (enviadas, entregues, abertas, cliques).
     - **Branch nova `painel/video-login`** (worktree `/home/user/cw-video`):
       - `painel/video-disparos` até `2682118b`, que já tinha pacote de imagens, memória do WhatsApp e Dores;
       - mais o merge da `painel/dores-login` (`de68b97e`), com o login e a correção do CI da Dores. Só um conflito, em
         `e2e/equipe.spec.ts`: a folha Mais fica com Imagens e Análise.
       - Mais `9f9870c3`, as 48 h.
     - **Regra** (`aviso-video.ts`: `videoVenceEm`, `videoVencido`, `arquivosVencidos`):
       - enviado, cancelado ou com falha vence 48 h depois do fim (sem fim, do início; cancelado antes de sair, da
         última mudança);
       - rascunho, agendado e enviando nunca vencem;
       - a retenção, de hora em hora (`apagarVideosVencidos`), apaga vídeo e capa, menos o arquivo que um aviso ainda
         válido usa (a cópia do reenvio).
     - **Vencido:**
       - a bolha fica só com o texto;
       - `/me` e `/staff` do vídeo e da capa dão 404;
       - o reenvio sai sem vídeo;
       - o DTO ganha `video_vence_em`, e o detalhe do envio diz "fica até" e depois "saiu em";
       - a ajuda do campo fala das 48 h;
       - o aviso e os números ficam.
     - **Testes:** 67 da API e 20 do web passaram nos arquivos tocados. Quebrar à mão a bolha, a rota, o reenvio ou a
       proteção da cópia faz um teste falhar.
     - Portão `rapido`:
       - verde em tipos, lint e nos testes de shared, API e Crystal;
       - 1 teste do web esperava a ajuda antiga do campo de vídeo, corrigido em `e3e75c58`; o web inteiro passou
         (2.350 testes).
     - **Push de `painel/video-login` em `e3e75c58` (09/11 ~17:00 BRT):** CI no run 42688668221 e imagens
       **`sha-e3e75c5`** no run 42688677237.
       - e2e local (porta 3280) VERDE: 58 de 58 (vídeo, otp, login-email, equipe, imagens e imagens-painel) e o e2e
         do login só com e-mail, 10 de 10.
       - **Imagens `sha-e3e75c5` prontas** (api, web e crystal; audit limpo).
       - **09/11 20:53 UTC: CI do `e3e75c58` INTEIRO VERDE** (run 42688668221).
         - gate, audit e e2e do login só com e-mail;
         - e2e completo, Chromium e WebKit: 362 passaram e 7 pulados, nenhum instável, 51,8 min.
       - **`sha-e3e75c5` liberada para o dono publicar** pelo `crystal-em-casa/publicar-video-login.md`: backup,
         `app-subir` com o `REF`, passo da memória, `app-status`, `crystal-conferir` e conferência no iPhone.
         - Volta: a tag do `app-status` de antes, mais o passo da memória, sem volta de banco.
     - **Roteiro:** `crystal-em-casa/publicar-video-login.md` (a tag entra depois das imagens).
       - Duas migrações aditivas: `wim1_01_imagem_ofertas` e `wvd1_01_aviso_video`.
       - Nenhuma variável nova.
       - A volta é a tag que o `app-status` mostrar antes da subida, sem volta de banco.
     - **A `painel/video-disparos` sozinha não deve subir:** ela tira o login. A outra sessão continua mexendo nela
       (último commit às 16:20). Se ela fizer mais, juntar de novo na `painel/video-login`.
120. **10/11: o dono pediu um vídeo para o suporte**: achar o e-mail do cliente, trocar o e-mail e pegar o código de
     acesso. Hoje o suporte não via o código (fica cifrado). Escolha do dono: criar "Gerar código" e depois fazer o vídeo.
     - **Branch `painel/suporte-codigo`** (worktree `/home/user/cw-video`), sobre a `painel/video-login`.
     - **API:** `POST /staff/alunos/:id/codigo-acesso` (`routes/staff-alunos-codigo.ts`, `services/codigo-suporte.ts`).
       - Só admin e support, com o código do e-mail de quem está no painel (reauth).
       - Limites: 20 por hora por pessoa da equipe e 5 por conta por dia.
       - Se o cliente já pediu no app, devolve o MESMO código do e-mail. Senão, cria o desafio da conta sem e-mail
         (15 min), e o `/auth/login` devolve esse desafio quando ele digita o e-mail.
       - Recusa antes da confirmação: conta de revisão, desligada, prazo vencido ou sem e-mail.
       - O código vai só na resposta (`no-store`), nunca em log nem na auditoria (`aluno.codigo_acesso`, só
         `mesmo_do_email`).
       - O e-mail da conta recebe um aviso, sem o código.
     - **Painel:**
       - botão "Pegar código de acesso" no bloco Entrada no app ("Não recebe o e-mail com o código?") e em
         Ações › Conta;
       - diálogo com a regra (o código vai só para o WhatsApp da compra), depois a confirmação;
       - depois o código, com "Vale até as HH:MM", Copiar e Fechar.
     - A confirmação do painel é o código mandado ao e-mail de quem está no painel, não uma senha.
     - **Testes:** API 8 de 8, painel 4 de 4, e2e `codigo-suporte.spec.ts` no modo só e-mail (11 de 11 com o
       login-email).
       - Quebrar a confirmação, o bloqueio de conta desligada, o aviso ou o reaproveitamento do código faz um teste
         falhar.
       - Dois testes da ficha ganharam o item novo na lista de Ações.
     - Portão `rapido`:
       - verde em tipos, lint e nos testes de shared, API, web e Crystal;
       - o único erro foi de tipo no teste novo do painel, corrigido em `92e785fd`.
     - **Push de `painel/suporte-codigo` em `92e785fd`:** CI e imagens **`sha-92e785f`** disparados (10/11 ~13:20
       UTC).
     - **10/11 14:18 UTC: CI do `92e785fd` INTEIRO VERDE** (run 42823962002).
       - gate e audit;
       - e2e completo: 362 passaram, nenhum instável;
       - e2e do login só com e-mail: 11 de 11, com o `codigo-suporte.spec.ts`.
       - Imagens **`sha-92e785f`** prontas (run 42823962388).
     - **Roteiro:** `crystal-em-casa/publicar-video-login.md`, agora para a `sha-92e785f`, com a seção do código e o
       passo 5 da conferência. A volta é a tag do `app-status` de antes, sem volta de banco (nenhuma migração nova além
       das duas da `sha-e3e75c5`).
     - **Vídeo ENTREGUE** (10/11 ~13:30 UTC): `suporte-email-e-codigo.mp4`, 2 min 10 s, 1280×720, 3,2 MB.
       - Dados de exemplo: Cauã Souza, `caua.souza@exenplo.com` → `@exemplo.com`, WhatsApp +55 48 99999-0001.
       - Partes:
         1. abertura;
         2. Alunos › busca › ficha › bloco Conta (e-mail e WhatsApp destacados);
         3. Ações › Corrigir e-mail (e-mail, motivo, código do e-mail da equipe, Trocar e-mail);
         4. Entrada no app › Pegar código de acesso (regra, confirmação, código, "Vale até");
         5. no celular, o cliente digita o e-mail e o código e entra;
         6. resumo.
       - **Só mostrar ao suporte depois de publicar a versão com o botão** (`sha-92e785f` ou a seguinte). A troca de
         e-mail já existe na versão no ar.
     - **Vídeo:** gravado no app local de demonstração com dados de exemplo, pelo Playwright, com legendas.
       - Partes: buscar o cliente → bloco Conta (e-mail e WhatsApp) → Ações › Corrigir e-mail (motivo + código do e-mail
         da equipe) → Pegar código de acesso → o cliente entra no celular.
       - Roteiro fora do repositório: `cw-video/.gate/video/gravar.spec.ts` e `playwright.video.config.ts`.
     - **Achado de texto (não mexido):** o painel ainda escreve "a cliente" no feminino, e isso aparece no vídeo.
121. **10/11 ~16:43 UTC: o dono subiu a `sha-92e785f`.**
     - O `app-status` mostrou `app_api`, `app_crystal` e `app_web` em `sha-92e785f`, e o HTTPS de `app.` e `api.` com 200.
     - **A versão no ar agora é a `sha-92e785f`** (branch `painel/suporte-codigo`). Todo trabalho novo parte dela.
     - A volta é a tag de antes da subida (o dono não mandou o `app-status` de antes), sem volta de banco.
     - Pedido ao dono:
       - confirmar o passo da memória (os dois `docker service update`), com o comando de conferência;
       - mandar o `crystal-conferir`;
       - fazer a conferência no iPhone (login, vídeo, Análise, Imagens, código pelo suporte).
     - O vídeo `suporte-email-e-codigo.mp4` já pode ir para a equipe.
     - **Passo da memória CONFIRMADO** (`docker service inspect`): `app_crystal` 2684354560 (2560M) e `app_api`
       2147483648 (2048M).
     - Faltam:
       - o `crystal-conferir`;
       - a conferência no iPhone;
       - o resultado da consulta do `contato@` (item 122).
122. **10/11: o dono pediu que `contato@leticiafelisberto.com` seja usuário de suporte do painel.**
     - Não dá para ver daqui (banco do app, na VPS). Passada ao dono a consulta só de leitura em `users` por esse
       e-mail: nome, papel, status e data de criação.
     - **Caminhos:**
       - Sem conta: Equipe › "Nova conta de equipe" (só admin): Nome, E-mail, CPF opcional, Papel "Suporte". Depois,
         "Definir senha". A pessoa entra por `/login/equipe` com e-mail, senha e o código que chega nesse e-mail.
       - Conta de equipe com outro papel: Equipe › a conta › Papel "Suporte".
       - Conta de CLIENTE com esse e-mail: a criação dá 409 (`EMAIL_EXISTS`) e o painel não troca papel entre cliente
         e equipe. Nesse caso, avisar e decidir (outro e-mail para o suporte, ou tirar a conta de cliente).
     - É o e-mail público do suporte (`SUPORTE_EMAIL` nos avisos aos clientes): quem usar a conta precisa ler essa
       caixa, porque a confirmação do painel chega nela.
     - **Resultado da consulta (10/11):** existe uma conta de CLIENTE, name "contato", `role user`, ativa, criada em
       06/10.
       - No Supabase, o e-mail é da Letícia Felisberto: base Assiny de 16/06, contato `c767dff8…`, liberado. É a compra
         dela, que virou conta de cliente no app.
     - **Dono: "transforme em suport".** O painel não troca cliente por equipe, então o caminho é SQL no banco do app
       (o dono roda na VPS). Numa transação:
       1. encerra todas as sessões da conta (`sessions.revoked_at`). Sem isso, a renovação de uma sessão de cliente,
          aberta só com o código do e-mail, viraria sessão de suporte sem senha;
       2. `role = 'support'`, `crystal_contact_id = null` (desliga da compra da Letícia na base) e `name = 'Suporte
          Crystal'`;
       3. só se a conta for de cliente e ativa.
     - Depois: Equipe › Suporte Crystal › Definir senha (admin). A pessoa entra por `/login/equipe` com e-mail, senha e
       o código que chega no `contato@`.
     - A troca não fica na auditoria do painel (foi por SQL; uma linha à mão quebraria a corrente da auditoria).
     - A Letícia não entra mais como cliente com esse e-mail.
     - **FEITO (10/11), pelo dono na VPS:**
       - 6 sessões encerradas e 1 conta trocada;
       - resultado: `Suporte Crystal | support | active |`, sem contato na base.
     - Falta o dono definir a senha (Equipe › Suporte Crystal › Definir senha) e passá-la à pessoa pelo Bitwarden.
123. **10/11: "não está chegando o e-mail do contato@leticia… com o código".**
     - Causa provável, vista no código (sem mudar nada):
       - a entrada de CLIENTE (`/login`, só o e-mail) nunca manda código para conta de equipe. Ela mostra a tela do
         código igual, mas não envia nada (A1/A2 da segurança de 24/10: ninguém descobre quem é da equipe). Desde a
         troca, o `contato@` é equipe;
       - a entrada da equipe (`/login/equipe`) pede e-mail + SENHA. Sem senha definida, responde "E-mail ou senha
         incorretos." e também não manda código.
     - Caminho certo: admin define a senha (Equipe › Suporte Crystal › Definir senha, 10+ caracteres, letras e números)
       e a pessoa entra por `app.crystalnowpp.com.br/login/equipe`.
     - A caixa `leticiafelisberto.com` é Google Workspace (MX `aspmx.l.google.com`, DMARC `p=none`). Se ainda não
       chegar, procurar em Spam e "Todos os e-mails" por "código"; "Reenviar código" manda o mesmo código.
     - Conferência na VPS, se precisar (só leitura):
       `select role, status, password_hash is not null as tem_senha from users where lower(email)='contato@leticiafelisberto.com';`
       e `select kind, created_at from auth_events where user_id=(…) order by created_at desc limit 8;`
       (`staff_login_fail` = senha; `otp_sent` = o código saiu). Log: `docker service logs --since 1h crystal_app_app_api 2>&1 | grep "envio falhou"`.
124. **10/11: "corrija o texto do painel para o masculino".** Branch `painel/masculino` do app (a partir da
     `painel/suporte-codigo`, que é a `sha-92e785f` no ar), worktree `/home/user/cw-video`.
     - Trocado: "a/as/da/na/pela/à/esta/essa/uma/outra/nenhuma/toda(s)… cliente(s)" → "o/os/do/no/pelo/ao/este/esse/
       um/outro/nenhum/todo(s)… cliente(s)"; "clientes ativas/distintas/escolhidas" → "ativos/distintos/escolhidos";
       "Cliente removida/fictícia" → "removido/fictício"; "ela/dela" quando é o cliente → "ele/dele".
     - Ficam: "a Crystal… ela", "a pessoa… ela", "conta(s) de cliente ativa(s)", "lista de clientes exportada",
       "Liberar N pessoas? Elas…", as dores (P08 "os sinais dela" é a mulher de quem o cliente fala).
     - Não mexe na alma (apps/crystal sem mudança) nem em código, rota, chave ou banco: só texto, comentário e o guia
       `docs/equipe.md`.
     - Guarda nova no CI (`apps/web/lib/cliente-guarda.test.ts`, bloco "painel no masculino"): reprova "a cliente",
       "das clientes", "clientes ativas" etc. em qualquer frase do web, da API e do shared e no `docs/equipe.md`.
     - Scripts da troca no scratchpad desta sessão (`masc/troca.py`, `masc/adj.py`, `masc/pron.py`).
     - **PRONTA (10/11 ~19:30 UTC): `sha-28dbd23`** (commit `28dbd23c`, branch `painel/masculino`).
       - CI inteiro verde (run 42875276332): gate, audit, e2e do login só com e-mail e e2e completo (361 passaram).
         Um instável que passou na segunda tentativa: `onda6-banners` "sem banner" (`page.goto` ERR_ABORTED na primeira
         abertura). Nessa tela só mudaram comentários; aqui passou 10 de 10.
       - Imagens `sha-28dbd23` prontas (run 42875348214).
       - Portão local: rápido verde; e2e das 23 specs mexidas com 255 passaram; login só com e-mail com 11 de 11.
       - Roteiro: `crystal-em-casa/publicar-masculino.md` (sem migração, sem variável nova, volta `sha-92e785f`, com o
         passo da memória). Subir só quando o dono pedir.
125. **10/11 (fim da tarde): "não está chegando código pro contato@leticiafelisberto.com" (de novo).**
     - Mandada ao dono a conferência só de leitura na VPS (conta, senha, eventos de entrada, falha de envio) e a leitura
       de cada resultado:
       - `tem_senha = f` → falta "Definir senha" (Equipe › Suporte Crystal);
       - nenhum evento → está entrando pela tela de cliente (`/login`), que nunca manda código para equipe;
       - `staff_login_fail` → senha errada (ou sem senha);
       - `otp_sent` na hora → o app entregou ao Resend: olhar o Resend (Emails, procurar o contato@: Delivered,
         Bounced ou Suppressed; se Suppressed, tirar da lista de bloqueio) e o Spam/quarentena do Google Workspace;
       - "envio falhou" no log → o Resend recusou (a tela mostra "Não consegui enviar o código agora").
     - Tela "Já mandei vários códigos para esse e-mail hoje" = teto de 10 envios por endereço em 24 h (conta também as
       tentativas na tela de cliente). Espera vencer, ou apagar no Redis as chaves de envio desse e-mail.
     - O painel não troca o e-mail de uma conta de equipe (não há rota). Se a caixa do contato@ não receber de jeito
       nenhum, o caminho é criar outra conta de suporte com um e-mail que recebe.
126. **10/11 (noite): "no Resend tá dando enviado mas não chega, nem pra mim".** Não é só o contato@: nenhum código chega.
     - **Achado no DNS (conferido de fora, Cloudflare DoH e Google DoH):** `send.crystalnowpp.com.br` virou **CNAME →
       `send.forge.rmta.net`** (Resend Forge, o motor novo do Resend, anunciado em 23/10, só por convite). Por isso o MX
       e o SPF que o `send.` tinha (motor antigo do Resend, conferidos em 23/10 e 03/11) sumiram: um CNAME não convive
       com outros registros no mesmo nome. O que o `send.` responde agora: MX `10 feedback.forge.rmta.net` e
       `v=spf1 ip4:52.3.252.119 ip4:44.222.39.36 ip4:199.249.231.0/24 ~all`.
     - A doc do Forge (resend.com/docs/forge) manda usar um subdomínio NOVO para o Return-Path e diz "Your existing DNS
       records stay untouched. Don't remove them."; se o subdomínio já tem MX/TXT, escolher outro. Aqui foi o
       contrário: o Forge ocupou o `send.` e o motor antigo ficou sem os registros dele.
     - DKIM `resend._domainkey` e DMARC `p=none` seguem no lugar.
     - Não dá para ver daqui quem mudou nem quando (sem token do Cloudflare nesta sessão). Pedido ao dono: Cloudflare ›
       Audit Log (quem/quando); se ninguém da equipe mudou, trocar a senha do Cloudflare e conferir o 2FA.
     - Passos mandados ao dono:
       1. Resend › Emails › abrir um código "Sent": ver o evento seguinte e o motivo (Delivery Delayed / Bounced).
       2. Resend › Domains › crystalnowpp.com.br: ver quais registros estão vermelhos e o estado do Forge.
       3. Cloudflare (DNS only, cinza): apagar o CNAME `send` → `send.forge.rmta.net` e recolocar os 2 registros que o
          Resend mostra para o `send` (MX `feedback-smtp.us-east-1.amazonses.com` prioridade 10 e TXT
          `v=spf1 include:amazonses.com ~all`, copiando os valores exatos da página do domínio). Depois "Verify".
       4. Forge: desligar no Resend (ou pedir ao support@resend.com). Se quiser o Forge depois, com o subdomínio que o
          Resend sugerir, nunca `mail.`, `ftp.` nem `server.`.
     - **Correção (dono, 10/11): "cname já estava apontado".** O CNAME do Forge no `send.` foi o dono que configurou,
       antes de hoje. Retirados os passos de apagar o CNAME e a suspeita de mudança sem autorização. (Pelo DNS de fora
       não dá para distinguir: o `send.` com CNAME também responde SPF e MX, então as conferências de 23/10 e 03/11
       passariam igual.)
     - Status do Resend (resend-status.com) em 10/11: tudo operacional, nenhum incidente em novembro.
     - O e-mail do código (`buildOtpEmail`) é simples: assunto "NNNNNN é o seu código de acesso à Crystal", texto
       curto, sem link. O app fez a parte dele: o Resend aceitou ("Sent"). Falta a entrega.
     - Pedido ao dono: abrir no Resend um código parado em "Sent" e mandar o print da linha do tempo (há "Delivery
       Delayed"? com qual motivo?) e dizer a hora do último e-mail "Delivered". Se tudo parar em "Sent", abrir chamado no
       support@resend.com com o ID do e-mail e pedir para voltar o domínio ao motor antigo enquanto isso. Avisar o
       Resend que o Return-Path do Forge está no `send.` (a doc pede subdomínio próprio e manter os registros antigos):
       se o envio cair no motor antigo, o SPF do `send.` não autoriza mais esse caminho.
127. **10/11 ~17:37 (hora do painel do Resend): linha do tempo de um código no Resend = `sent` 5:37 PM e `delivered`
     5:37 PM.**
     - Conclusão: o app e o Resend/Forge funcionaram. O servidor de quem recebe (Google/Microsoft) ACEITOU o e-mail
       no mesmo minuto. Se não aparece na caixa de entrada, ele foi separado do lado de quem recebe: Spam/Lixo
       eletrônico, aba "Outros", quarentena do Google Workspace, regra ou remetente bloqueado.
     - O DNS (Forge no `send.`) não é a causa: entrega confirmada.
     - Passos mandados ao dono:
       - procurar pelo assunto "é o seu código de acesso à Crystal" em Todos os e-mails / Spam / Lixo eletrônico;
       - marcar "Não é spam" e pôr `acesso@crystalnowpp.com.br` nos contatos/remetentes confiáveis;
       - Google Workspace do `leticiafelisberto.com`: o admin do domínio vê o caminho exato em Admin › Relatórios ›
         Pesquisa de registros de e-mail (remetente `acesso@crystalnowpp.com.br`) e a quarentena;
       - Hotmail: Lixo eletrônico, aba "Outros", Configurações › Email › Lixo eletrônico › Remetentes bloqueados.
     - Melhoria depois (fora do app): Google Postmaster Tools e Microsoft SNDS para o domínio (reputação do envio).
128. **11/11: leads "fora do grupo black / despedida de solteiro" (550 linhas) cruzados com a base.**
     - Cruzamento por e-mail e por telefone (DDD + 8 últimos dígitos), mandando ao Supabase só marcas MD5 truncadas
       (nada em claro). Fontes: `leticia_crystal_customers` (+ assinaturas e compras), `crystal_compras` e
       `leticia_crystal_lead_management`.
     - Resultado: **501 fora da base**, 43 clientes ativos, 3 com compra pendente, 2 que compraram e cancelaram ou
       reembolsaram, 1 só com contato no WhatsApp.
     - Planilha com as colunas "Situacao na base" e "Achado por": scratchpad desta sessão
       (`leads/leads-cruzados-com-a-base.csv`). Tem dado pessoal: não vai para o repositório.
129. **11/11: o dono pediu o login com e-mail + CPF.** Regra dele: "quem tem CPF vem com CPF; os novos usuários têm que
     vir com CPF; os que não têm vêm com código e, quando entrar, cadastra o CPF". Escolha: login misto.
     - Achado antes de mexer: o modo antigo `cpf_email` (sem código) já existe, mas só confere a base antiga
       (`leticia_crystal_customers`, parada em 12/10). 775 compradores ativos desde 10/10 estão só em `crystal_compras`,
       sem CPF (o n8n tira o CPF de propósito desde 24/10), e 1.721 da base antiga não têm CPF. Só trocar a variável
       deixaria essas pessoas sem entrar.
     - Plano (branch `painel/login-cpf`, a partir da `painel/masculino`):
       - tela: e-mail + CPF;
       - CPF guardado e bate → entra sem código (aviso de novo acesso por e-mail);
       - sem CPF guardado, ou não bate → código por e-mail, como hoje (a resposta é igual: sem oráculo);
       - entrou com código e não há CPF na base → o CPF digitado fica cadastrado na conta (marca HMAC);
       - compras novas: o n8n manda o CPF e o Supabase guarda só a marca (HMAC com segredo no Vault);
       - `LOGIN_CPF=desligado` na VPS volta ao login só com código.
130. **11/11, suporte: troca de e-mail do Bruno** (pedido do dono). Cadastro achado pelo e-mail antigo (contato
     `56047d26…`), `app_aluno_trocar_email` → `trocado`, origem `base`. Conferido: o novo volta liberado, o antigo não acha
     nada. Ele entra pela tela de cliente com o e-mail novo.
131. **11/11: login e-mail + CPF, andamento.**
     - **Supabase (APLICADO em 11/11, migrações `login_cpf_20261111_parte_a` e `_parte_b`; arquivo
       `crystal-em-casa/supabase/app_login_cpf.sql`):**
       - segredo `crystal_cpf_marca` no Vault;
       - `app_cpf_marca(cpf)` (HMAC-SHA256);
       - coluna `crystal_compras.cpf_marca`;
       - `app_compra_evento` guardando a marca de `data.client.document`;
       - `app_verificar_login_email_cpf(p_email, p_cpf)` com `cpf_confere`.
       - Testado com transação desfeita (nada ficou gravado). Só acrescenta: a versão no ar não muda.
       - O fluxo do n8n de 13/10 (no ar) manda o corpo inteiro da Assiny, então o CPF das compras novas já chega.
         Conferir depois da próxima compra: `select count(*) from crystal_compras where cpf_marca is not null;`.
     - **App (branch `painel/login-cpf`, sobre a `painel/masculino`):**
       - `LOGIN_CPF` (padrão `ligado`), `SUPABASE_LOGIN_EMAIL_CPF_RPC`;
       - `services/login-cpf.ts` (sessão sem código, aviso de novo acesso, cadastro do CPF);
       - `/auth/modo` com `cpf`; tela com e-mail + CPF;
       - o CPF digitado vai no desafio e na porta e é cadastrado no `/auth/verify`;
       - nunca troca um CPF que já está guardado; fica o da base quando ela bate.
       - Testes: `auth-email-cpf.test.ts` (13), `directory-supabase.test.ts` (+5), LoginForm (+6), login-modo (+2),
         e2e `login-email.spec.ts` (f) e o helper `pedirCodigoNoModoEmail` (CPF que não é de ninguém leva ao código).
     - **11/11 ~16:25 UTC: commit `a860e695` na `painel/login-cpf`.**
       - Portão rápido verde; e2e local do login: 12 de 12 no modo e-mail com CPF e 12 de 12 no modo antigo.
       - CI rodando (run 43058055129) e imagens `sha-a860e69` disparadas.
       - Roteiro: `crystal-em-casa/publicar-login-cpf.md` (já traz o painel no masculino; volta `sha-92e785f`).
     - **11/11 ~17:20 UTC, CI do `a860e695` (run 43058055129):**
       - gate e audit verdes; imagens `sha-a860e69` prontas (run 43058081165);
       - "e2e (login só com e-mail)" falhou ANTES dos testes: o runner ficou sem DNS ao baixar as fontes do Playwright
         (`Temporary failure resolving 'azure.archive.ubuntu.com'`). Falha de infraestrutura;
       - o e2e principal ainda roda. Quando acabar, rodar uma vez só o job que falhou.
     - **11/11 ~18:00 UTC: `sha-a860e69` PRONTA.** CI inteiro verde (run 43058055129):
       - e2e principal com 361 passaram e 1 instável já conhecido (`onda6-banners` "sem banner");
       - e2e do login só com e-mail verde na segunda tentativa (a primeira caiu na instalação, por DNS do runner).
       - Imagens prontas (run 43058081165). Roteiro: `crystal-em-casa/publicar-login-cpf.md`.
       - O dono perguntou "pode subir?": sim.
132. **11–12/11: suporte "Bia" vira "Rafa" e pedidos de clientes.**
     - **Rafa (pedido do dono): versão nova `sha-8ed06f8`** (branch `painel/suporte-rafa`, commit `8ed06f8f`) =
       `sha-a860e69` (masculino + login com CPF) + o nome novo.
       - Padrão do painel e do app: Rafa ("Fale com Rafa, do nosso suporte.", "Oi, Rafa! …").
       - Os e-mails de aviso (novo acesso, e-mail trocado, código pego pela equipe) passam a ler o nome do painel.
       - Os textos não põem "a" nem "o" antes do nome.
       - Portão rápido verde; e2e de suporte, código e login verdes.
       - CI rodando (run 43304841756) e imagens disparadas.
       - Volta: `sha-92e785f`. Sem migração.
     - **Já hoje, sem versão nova:** em Configurações › Contatos › "Nome de quem atende", gravar `Rafa`. A tela
       Suporte e as mensagens prontas do WhatsApp mudam em até 5 minutos. Os e-mails da versão no ar ainda dizem "a Bia".
     - **Troca de e-mail do George** (pedido do dono): `app_aluno_trocar_email` → `trocado` (base). O novo
       volta liberado e o antigo não acha nada.
     - **Lucas** (print "Não encontrei uma compra"): está na base, ativo (liberação manual de 31/10). O print é de
       antes disso. Hoje o código sai normalmente.
     - **14 clientes "não receberam o e-mail" (12/11):**
       - 6 estão na base, liberados, com o CPF batendo: Walber, Rafael, Marcello, Pedro, Willian e Wilson.
         - O código sai, mas não chega. Suporte: ficha › "Pegar código de acesso".
         - Com a `sha-a860e69` (ou a `sha-8ed06f8`) no ar, eles entram com e-mail + CPF, sem código.
       - 1 com erro de um dígito no e-mail da compra: o "eusou" (o CPF bate). E-mail trocado para o que ele usa (`trocado`).
       - 1 com o CPF ligado a outro e-mail da base: Marcos. O dono pediu "trocar": `app_aluno_trocar_email` → `trocado`;
         o e-mail dele volta liberado com o CPF batendo, e o da compra não acha mais nada.
       - 6 sem compra nem pelo e-mail nem pelo CPF: tfreddi, gui, edu, juares, ti_palermo e carmmarcelino.
         - O dono pediu "pode liberar": liberação manual (`app_aluno_corrigir_cadastro('liberar_manual')`) → `liberado`.
         - O do gui foi liberado com "gmail.com": ele escreveu "gmai.com", domínio que não é dele (código ali vazaria).
         - O nome veio do e-mail (Tfreddi, Gui, Edu, Juares Lucio Ramos, Ti Palermo, Carm Marcelino): o suporte corrige na ficha.
         - A marca do CPF deles foi gravada em `crystal_compras.cpf_marca`: com a versão do CPF no ar, entram direto.
         - Conferido: os 6, o Marcos e o eusou voltam `liberado` e `cpf_confere` verdadeiros.
         - Volta de uma liberação: `update crystal_compras set status = 'canceled', bloqueado_em = now() where email = … and produto = 'Liberação manual';`
133. **12/11: o dono acha o código por e-mail complicado** e perguntou por e-mail + senha, ou e-mail + CPF no primeiro acesso.
     - **Recomendação: não usar senha.** Esquecer a senha cai de novo no e-mail ("esqueci a senha") e no suporte.
     - **E-mail + CPF já está pronto** (`sha-a860e69`, e a `sha-8ed06f8` com o Rafa): quem tem CPF guardado entra
       sem código.
     - **Contagem de 12/11:**
       - base antiga: 9.427 de 11.149 com CPF;
       - compras novas: o CPF já chega da Assiny desde 11/11 (28 compras ativas com a marca, incluindo os 6 liberados à mão);
       - 787 compras ativas entre 10/10 e 11/11 sem CPF em lugar nenhum. A tabela antiga de webhooks
         (23/03 a 07/05) recupera só 19.
     - **Próximo passo proposto:** o dono exporta da Assiny as vendas (e-mail + CPF), a partir de 10/10 ou de todo o
       período. O Claude grava só a marca do CPF (`app_cpf_marca`) e a planilha não fica no repositório. Com isso, quase todos
       entram com e-mail + CPF.
     - **Quem sobrar:** código uma vez (depois o CPF fica na conta) ou "Pegar código de acesso" na ficha.
     - **Não aceitar o primeiro CPF digitado sem conferir:** quem soubesse só o e-mail de um cliente entraria na conta.
     - CI da `sha-8ed06f8` rodando (run 43304841756); imagens prontas (run 43304873715).
134. **12/11 ~21:40 UTC: CI do `8ed06f8f` (run 43304841756).**
     - Verdes: gate (tipos, lint, 4 suítes, build do web), audit e e2e do login só com e-mail.
     - **~21:48 UTC: e2e completo verde** (Chromium e WebKit: 362 passaram e 7 pulados, sem instável). CI inteiro verde.
     - **Pode subir.** Volta: `sha-92e785f`.
     - Imagens `sha-8ed06f8` prontas (run 43304873715).
     - Roteiro: `crystal-em-casa/publicar-suporte-rafa.md` (substitui o `publicar-login-cpf.md`; volta `sha-92e785f`).
135. **13/11: CPF obrigatório na `sha-8ed06f8` era um problema; e dois casos do suporte.**
     - **Achado:** no modo e-mail com CPF (`sha-a860e69` e `sha-8ed06f8`), a tela EXIGIA um CPF válido. Cliente de fora do
       Brasil (caso do Pedro, de Portugal) não entraria.
       - Correção na `painel/suporte-rafa`, ainda sem commit no início deste item: CPF em branco manda só o e-mail e leva
         ao código. CPF digitado errado continua travando com a frase.
       - Dica nova: "Não tem CPF? Deixe em branco: eu mando um código no seu e-mail."
       - Testes: formulário (53), API (14, inclusive documento de fora com 8 dígitos, que nunca vira CPF) e e2e (g).
       - Portão rápido verde. **Não subir a `sha-8ed06f8`**; a versão nova vem com tag própria.
       - Se a `sha-8ed06f8` já tiver subido: `app-definir LOGIN_CPF` → `desligado`, `app-subir` com a mesma tag e o passo
         da memória (volta ao login só com e-mail).
     - **Pedro (Portugal):** documento de 8 dígitos (não é CPF), compra de 04/08. O Supabase não conectou nesta sessão;
       base não conferida.
       - Por ora, o suporte usa "Pegar código de acesso" na ficha.
     - **Jefferson:** recebeu "Seu acesso está desligado" (código ACCOUNT_DISABLED), ou seja, a conta do app está desligada.
       - Causas possíveis: reembolso/chargeback da Assiny, alguém da equipe desligou na ficha, ou pré-bloqueio.
       - O suporte vê na ficha (Histórico) e, se foi engano, usa "Reativar acesso".
       - A compra no Supabase ainda não foi conferida.
136. **13/11 ~14:15 UTC: commit `25afaf7f` na `painel/suporte-rafa`.** Traz o CPF opcional.
     - CI rodando (run 43440954158) e imagens `sha-25afaf7` disparadas.
     - Roteiro `crystal-em-casa/publicar-suporte-rafa.md` atualizado para a `sha-25afaf7`.
     - **Jefferson: o dono pediu "reativar acesso".**
       - O Claude não alcança o banco do app (VPS) e o Supabase não conectou nesta sessão.
       - Caminho: painel › Clientes › e-mail dele › ficha › "Reativar acesso" (pede o código de reautenticação).
       - Se depois ele receber "acesso inativo", a compra está bloqueada na base. Liberar no Supabase quando a
         conexão voltar.
137. **13/11: mais um "sem código", Alessandro, comprador do combo da Black.**
     - **Hipótese forte:** o produto do combo da Black não está em `crystal_compras_produtos`. É o mesmo caso da V10 em 26/10
       (item 52).
       - O `app_compra_evento` marca a compra como `ignorado_produto` e o comprador não entra em `crystal_compras`.
       - O login não acha a compra e o código não sai (desafio fantasma).
       - Explica também os 6 "sem compra" de 12/11, liberados à mão.
     - O Supabase não conectou nesta sessão; diagnóstico não rodado. SQL entregue ao dono para o SQL Editor:
       - `select produto, produto_id, count(*), max(recebido_em) from crystal_compras_eventos where acao = 'ignorado_produto'
         and recebido_em > now() - interval '30 days' group by 1, 2 order by 4 desc;`
       - Depois `insert into crystal_compras_produtos (produto_id, nome) values (…)`, se o dono confirmar que o combo dá o app.
     - **As compras já ignoradas não voltam sozinhas:** o evento não guarda o e-mail.
       - Liberar à mão (painel › Liberação manual ou `liberar_manual`).
       - Ou usar a planilha de vendas da Assiny (e-mail + CPF), que também resolve o CPF.
     - Alessandro: liberar à mão já (painel ou SQL entregue).
138. **13/11 ~14:07 UTC: o dono subiu a `sha-8ed06f8`, mas o que estava no ar NÃO era a `sha-92e785f`.**
     - **Antes estavam:** API `sha-b5eb55c`, Crystal `sha-b3d02f1` e web `sha-44f4dcd`. São da outra sessão, branch
       `fix/notificacao-abre-conversa-ios`.
       - Essa versão parte da `a860e695` (o login com CPF) e tem mais 151 commits: mídia nas mensagens (M01–M12),
         visualização única, exclusão de disparos e o toque na notificação abrindo a conversa (iOS).
       - Tem a migração `wmm1_01_aviso_midia`.
     - **A `sha-8ed06f8` tirou tudo isso do ar.** O banco não muda: a `8ed06f8` não traz migração nova e a `wmm1_01` fica
       no banco.
     - **O CPF obrigatório já estava no ar desde a versão da outra sessão.** Isso explica o Pedro (Portugal).
     - **Volta imediata entregue ao dono:** `docker service update --image` nos 3 serviços, com as tags antigas. O passo da
       memória continua, porque `--image` não mexe nos limites.
     - **Versão integrada:** branch `painel/integrado-rafa`, commit `b7ca761e` = `44f4dcd9` + merge da `painel/suporte-rafa`
       (Rafa + CPF opcional).
       - Merge sem conflito. Portão rápido rodando; imagens `sha-b7ca761` disparadas; CI do push rodando.
     - **Supabase voltou:**
       - **Combo da Black:** nenhum evento ignorado em 30 dias. O único "ignorado" é o "Pacote de Imagens", e isso é normal.
         A compra do combo NÃO chega ao nosso n8n. Provável: o webhook da Assiny não está ligado ao produto do combo.
         Ação do dono na Assiny.
       - **Alessandro:** liberado à mão, com a marca do CPF (`liberado` e `cpf_confere` verdadeiros).
       - **Pedro:** está na base e `liberado`. O bloqueio era o CPF obrigatório na tela; com a versão integrada, entra
         deixando o CPF em branco. Por ora: "Pegar código de acesso" na ficha não basta, porque a tela nem envia.
       - **Jefferson:** foi bloqueado em 25/10 e recomprou ("CRYSTAL - Recuperação") em 12/11. A base está `active`, mas a
         conta do app ficou desligada desde o reembolso. Precisa de "Reativar acesso" no painel.
       - **Achado:** 16 compras ativas voltaram depois de um bloqueio (13 em 31/10, 2 do Botão Dourado e o Jefferson).
         Podem estar com a conta do app desligada pelo mesmo motivo.
         - Proposta: a API religar sozinha a conta desligada por reembolso quando a base mostra compra nova e ativa.
139. **13/11 ~17:00 UTC: volta em andamento na VPS.** O dono rodou o 1º comando: a API voltou para `sha-b5eb55c` e convergiu.
     - Faltam a Crystal (`sha-b3d02f1`) e o web (`sha-44f4dcd`), e depois o `app-status`.
     - Versão integrada `b7ca761e`: portão rápido VERDE (tipos, lint e as 4 suítes). CI e imagens `sha-b7ca761` rodando.
140. **13/11 ~17:40 UTC: versão integrada `sha-8c4510c`.**
     - **1º CI (`b7ca761e`, run 43466262236):** audit e e2e do login só com e-mail verdes.
       - O gate caiu em `anonymous-copy.test.ts` "M03": teste da outra sessão; duas bolhas no mesmo milissegundo vieram em
         ordem trocada.
       - Corrigido no `8c4510c`: o teste confere as duas sem depender da ordem.
       - Esse CI foi cancelado. CI novo no push e imagens `sha-8c4510c` disparadas.
     - **Roteiro:** `crystal-em-casa/publicar-integrado.md`.
       - Subir `sha-8c4510c` com `app-subir` e o passo da memória.
       - Volta: as 3 tags antigas por `docker service update --image`.
     - Não há migração nova: a `wmm1_01` já está no banco.
     - **18:36 UTC, CI do `8c4510c` (run 43473770258):**
       - verdes: gate (inclusive a API, que tinha caído antes), audit e e2e do login só com e-mail;
       - imagens `sha-8c4510c` prontas (run 43473780023);
       - o e2e completo ainda rodava.
141. **13/11 ~19:05 UTC: e2e completo do `8c4510c`: 441 passaram e 18 falharam.**
     - Falhas: 15 em `mensagens-midia.spec.ts` (M05, M06, M08, M12) e o resto em `mobile-audit` (equipe e U58).
     - **Já existiam:** o CI da branch da outra sessão (`painel/mensagens-midia` `288dc92c`, run 43259024771) também tinha o
       gate e o e2e vermelhos, com o mesmo pacote de 159 arquivos de falha. É a versão que estava no ar.
     - O que a junção mexe (login, CPF opcional, suporte Rafa) passou.
     - **Recomendação ao dono: subir a `sha-8c4510c`.** É a versão que estava no ar + Rafa + CPF opcional.
       - `app-subir` troca os 3 serviços, então não precisa terminar a volta antes.
     - **Pendência:** corrigir os testes de mídia e de `mobile-audit` da outra sessão (provável: o job e2e não tem ffmpeg,
       e a M05 e a M08 convertem OPUS).
142. **13/11: o dono perguntou "Suporte qual o CPF".**
     - Resposta: a conta da equipe (Suporte) não tem CPF e entra por `/login/equipe` com e-mail, senha e código.
       A tela "E-mail da compra" + "CPF" é só de cliente.
     - O painel nunca mostra o CPF inteiro de um cliente, só uma parte.
       - Para conferir: pedir o CPF ao cliente e comparar a parte que aparece.
       - Se estiver errado, corrigir na ficha.
       - O cliente também pode deixar o CPF em branco e entrar com o código.
     - Dono: "não é do cliente, é da equipe".
       - Confirmado no código: a entrada da equipe (`/login/equipe`, `StaffLoginForm`) pede só e-mail e senha, depois o
         código. Não há CPF.
       - Se a pessoa vê um campo de CPF, está na tela de cliente (`/login`), que nunca deixa conta de equipe entrar.
       - O app guarda só a marca e os 4 últimos dígitos: ninguém consegue ver o CPF inteiro de uma conta.
       - Se a Suporte Crystal ainda não tem senha: admin › Equipe › Suporte Crystal › Definir senha (item 122).
143. **13/11: o dono pediu "vamos colocar e-mail e senha, nem CPF tá dando certo".**
     - Pedidos do dono no meio do caminho:
       - "para entrar a primeira vez fazemos um check com o e-mail";
       - "o esqueci a senha manda um e-mail";
       - "o botão de primeiro acesso";
       - "ter a opção de código por e-mail para quem quiser".
     - **Branch `painel/login-senha` do app, `3e1d7a9`** (sobre a integrada `8c4510c`).
     - **API:**
       - `POST /auth/senha`: e-mail + senha, sem código. Desconhecido, sem senha, equipe e senha errada dão sempre o mesmo
         401; o motivo só aparece depois da senha certa (desligada, inativa, fora do lote, OK na política).
       - `PUT /me/senha`: sem a atual até 15 min depois de entrar pelo código (janela no Redis, de uso único). Fora disso
         pede a atual (403). Derruba as outras sessões.
       - `tem_senha` no `/me`; `senha` no `/auth/modo`; chave `LOGIN_SENHA` (padrão ligado); evento `login_senha_fail`.
     - **Web:**
       - `/login` com e-mail + senha;
       - "Primeiro acesso: criar senha" (botão em destaque), "Esqueci a senha" e "Entrar com código por e-mail".
         Os três vão só com o e-mail (sem CPF) e o código por e-mail;
       - primeiro acesso e esqueci levam a `/criar-senha` (8+ caracteres, repetir).
     - **Testes:**
       - API 9 novos (`auth-senha.test.ts`);
       - web: `LoginSenhaForm`, `CriarSenhaForm`, `login-modo`;
       - e2e `login-senha.spec.ts`, com config próprio `playwright.senha.config.ts`: 3 de 3;
       - e2e do login por e-mail: 13 de 13;
       - portão rápido verde, depois de ajustar o teste do `/auth/modo`.
     - CI rodando; imagens `sha-3e1d7a9` disparadas. Ainda não subir; o roteiro vem depois do CI.
     - Depois de subir, todo cliente cria a senha uma vez pelo "Primeiro acesso" (código no e-mail).
       - Desligar: `LOGIN_SENHA=desligado` no `.externos` (o `app-definir` não aceita esse nome; ver item 144), e
         volta a tela de antes.
144. **13/11 ~21:45 UTC: CI do `3e1d7a9` e versão `sha-8562647`.**
     - **CI do `3e1d7a9`** (run 43503819492):
       - verdes: audit e e2e do login só com e-mail, que já roda o roteiro da senha;
       - imagens `sha-3e1d7a9` prontas;
       - o gate caiu em 1 teste da visualização única da outra sessão (`VisualizacaoUnica.test.tsx`, "a volta do
         bfcache sem pageshow").
     - **Causa: corrida de tempo, não a senha.**
       - Os ouvintes de `pagehide`/`visibilitychange` do visor estavam num `useEffect`. Com a máquina carregada, ele roda
         depois de o visor já estar na tela.
       - Sonda sob carga: 1 em 120 vezes sem o ouvinte.
       - **Correção `8562647f`:** `useLayoutEffect`, ouvintes no mesmo commit que mostra o visor. Na mesma sonda, 0 em 200.
       - No app, fecha também o intervalo em que mandar para segundo plano logo depois de abrir não fechava.
     - **Portão local do `8562647f`:** tipos, lint e web inteiro verdes (239 arquivos, 2.860 testes).
     - **Disparados ~21:52 UTC:** CI (run 43514432464) e imagens `sha-8562647` (run 43514441747).
     - **Roteiro `crystal-em-casa/publicar-login-senha.md`:** subir, conferir no iPhone, desligar só a senha, voltar para
       `sha-8c4510c`.
     - **Achado no bootstrap: o `app-definir` e o `app-remover` só aceitam nomes da lista `APP_EXTERNOS`.**
       - `LOGIN_CPF` e `LOGIN_SENHA` não estão nela.
       - Os roteiros `publicar-integrado.md`, `publicar-login-cpf.md` e `publicar-suporte-rafa.md` mandavam
         `app-definir LOGIN_CPF`, que falharia. Corrigidos: a linha vai direto no `/root/crystal/app/.externos`
         (`sed` + `echo`).
       - O `app-subir` copia o `.externos` inteiro para o `api.env` e confere o `api.env` na imagem antes de trocar. A
         API só aceita `ligado` ou `desligado`, então um valor errado para tudo antes de mexer no ar.
     - **22:31 UTC: CI do `8562647f` verde no que importa. PODE SUBIR a `sha-8562647`.**
       - Verdes: gate inteiro (tipos, lint, 4 suítes, build do web, bundle do Safari), audit, e2e do login só com e-mail
         (com o roteiro da senha). Imagens `sha-8562647` prontas.
       - **23:20 UTC: e2e completo terminou com 441 passaram, 18 falharam e 52 pulados**, os mesmos números da
         `sha-8c4510c`. As 18 são as mesmas de antes: 14 em `mensagens-midia.spec.ts` e 4 em `mobile-audit.spec.ts`, da
         outra sessão. Nenhuma falha de login ou de senha. A `sha-8562647` está conferida por inteiro.
     - **Pendência que continua:** corrigir os testes de mídia e de `mobile-audit` da outra sessão (item 141).
145. **15/11: o dono pediu "veja se a imagem está de acordo com a última atualizada, não vai perder nada da versão
     atual de design, funcionalidade etc."**
     - **Tudo o que já esteve no ar está dentro da `8562647f`.** Conferido por ancestralidade, versão por versão:
       - as 3 tags antigas (`b5eb55c`, `b3d02f1`, `44f4dcd`);
       - `8c4510c`, `25afaf7`, `8ed06f8`, `a860e69`, `28dbd23`, `92e785f`, `e3e75c5`, `cd2705a`, `1db2e16`, `20da7ee`.
     - **A última imagem do repositório era a `sha-8562647`** (imagens-vps run 126). Só esse workflow gera imagem para a
       VPS, então nada mais novo pode estar no ar.
     - **Achado: outra sessão (`session_01Hj4P79…`) fez os Dossiês em 13 e 14/11, a partir da mesma base `8c4510c`.**
       - Branches em sequência: `painel/dossies` → `painel/arquivo-conversas` → `painel/dossies-aviso-desativado`
         (`bcfca1f1`).
       - Nunca publicados e sem imagem. Não têm a senha.
       - O CI deles (run 43655268860): gate, audit e e2e do login verdes; e2e completo com 480 passaram e as 18 falhas
         já conhecidas, mais 1 teste que passou na segunda tentativa.
     - **Outras branches fora da `8562647f`:** só experimentos e trabalho antigo que nunca esteve no ar:
       - `crystal/motor-3` (10/11, 14 commits);
       - `m2wip/*`, `otimizacao/*`, `correcao/foto-e-velocidade-chatwoot`, `backup/onda4…` (outubro);
       - `lfchat/g0-discovery`, `legacy/mvp-original`.
     - **Versão com tudo: branch `painel/dossies-senha`, `2e2e745f`** = `8562647f` + `bcfca1f1`.
       - Junção sem conflito. Os dois lados mexeram em `auth.ts`, `microcopy.ts` e nos ajudantes de teste; o lado dos
         Dossiês só tira o telefone antigo do dossiê, sem tocar na senha.
       - Portão local verde: tipos, lint; testes shared 478, Crystal 1.290, web 2.958, API 2.731.
       - Migrações `wdc1_01_dossies` (8 tabelas) e `wdc2_01_conversa_arquivo` (3 tabelas): só `CREATE`.
       - `op_dossie` desligado de fábrica: a seção mostra o recado de desativado e não gasta tokens.
       - O importador `arquivo:importar` é um comando à mão.
     - **Disparados em 15/11:** CI e imagens `sha-2e2e745`. Roteiro `crystal-em-casa/publicar-dossies-senha.md`.
     - **18:32 UTC: CI do `2e2e745f` verde no que importa. PODE SUBIR a `sha-2e2e745` no lugar da `sha-8562647`.**
       - Verdes: gate inteiro, audit, e2e do login só com e-mail (com a senha). Imagens `sha-2e2e745` prontas (run
         43745726368).
       - O e2e completo (run 43745723989) ainda roda, cerca de 1 h 40. Esperado: as mesmas 18 falhas de mídia e de
         `mobile-audit`. **Falta conferir que não aparece falha nova.**
146. **15/11 ~18:40 UTC: o dono subiu a `sha-2e2e745`. NO AR.**
     - **Saída da VPS:**
       - `app-subir` ok: o `api.env` passou na imagem nova e os três serviços ficaram em `sha-2e2e745`, sem rollback;
       - HTTPS 200 em `app.` e `api.`; base de alunos ok;
       - passo da memória feito nos dois serviços.
     - **Correção do item 145.** O `app-status` de antes da subida mostrou que os Dossiês **estavam no ar**:
       - API e Crystal em `sha-1c859a9` (`painel/arquivo-conversas`) e web em `sha-bcfca1f`
         (`painel/dossies-aviso-desativado`);
       - a outra sessão montou essas imagens na VPS com `app-construir REF`, que baixa o commit exato do GitHub, sem o
         GitHub Actions; por isso não apareciam no `imagens-vps`;
       - **os dois commits estão dentro da `2e2e745f`: nada se perdeu**; as migrações `wdc1_01`/`wdc2_01` já estavam
         aplicadas.
     - **Volta agora = as 3 tags de antes**, com `docker service update --no-resolve-image --image` (API e Crystal
       `sha-1c859a9`, web `sha-bcfca1f`). Nunca `sha-8c4510c` nem `sha-8562647`, que tiram os Dossiês. Roteiro
       corrigido.
     - **Lição:** para saber o que está no ar, usar o `app-status` do dono, não só a lista do `imagens-vps`. O
       `app-construir` monta imagens sem deixar rastro no GitHub Actions.
     - **Base de todo trabalho novo: `painel/dossies-senha` (`2e2e745f`).** Uma branch que parta de antes dela tira a
       senha ou os Dossiês.
     - **Falta:**
       - o dono conferir no iPhone (`publicar-dossies-senha.md`);
       - ~~o e2e completo do `2e2e745f`~~ **feito às 20:03 UTC** (run 43745723989): 481 passaram, 18 falharam, 56
         pulados. As 18 são as mesmas de antes (14 de `mensagens-midia.spec.ts`, 4 de `mobile-audit.spec.ts`). Nenhuma
         falha de login, senha ou Dossiês. A `sha-2e2e745` está conferida por inteiro.
     - **Pendência que continua:** corrigir os testes de mídia e de `mobile-audit` da outra sessão (item 141).
147. **16/11: o dono perguntou por que o site (WordPress e arquivos) continua na AZAN e o que falta para sair.**
     - **Por quê:**
       - o Cloudflare não hospeda o WordPress: ele é o DNS (feito em 18–22/09) e pode ser o escudo na frente (NÃO
         ligado: tudo cinza; ver item 150);
       - o site precisa de uma hospedagem nova, e a conta Hostinger só tem a VPS do app;
       - o degrau 2 (Cloudflare na frente da AZAN) dependia do chamado #RAI-374885, sem resposta registrada;
       - desde 28/09 todo o trabalho foi para o app;
       - a proposta de 09/10 (`PROXIMOS-PASSOS.md` › "Migração final do site") espera a decisão do dono.
     - **O que falta, em ordem:**
       1. Decisão e contratação: plano de hospedagem de site da Hostinger em São Paulo (Premium; preço de 09/10:
          R$ 45,99/mês ou R$ 179,88 no 1º ano). Não na VPS do app: o WordPress é a peça mais atacada e ficaria ao lado
          dos segredos do app.
       2. Acessos no ambiente, como variáveis (nunca no chat). Em 16/11 nenhum está no ambiente:
          - Cloudflare;
          - token do cPanel da AZAN, para o backup;
          - senha de aplicativo do WordPress;
          - chave de leitura do Stape, para conferir as vendas.
       3. Cópia: backup completo da AZAN (arquivos + banco) e restauração na Hostinger. Testar num endereço provisório
          antes da virada:
          - páginas e checkout;
          - GTM/Stape e Purchase;
          - regra do LiteSpeed (301 sem `fbclid`).
       4. Virada numa madrugada, 02:00–05:00 BRT:
          - `A` do apex e do `www` para a Hostinger, laranja, com o Origin CA no hPanel;
          - `server.`, `mail.` e `ftp.` continuam cinza;
          - volta: o `A` de novo na AZAN, cinza, em minutos.
       5. Antes de cancelar a AZAN:
          - e-mail `@crystalnowpp` migrado;
          - zona do `leticiafelisberto.com` no Cloudflare, mantendo o MX do Google;
          - contato do Registro.br numa caixa fora da AZAN;
          - backup final;
          - 15 dias estáveis.
     - **Datas:**
       - o plano previa cancelar antes da fatura de 14/11, que já passou;
       - se a AZAN é mensal, a próxima é 14/12;
       - para não pagar mais uma, a virada precisa ser até ~28/11.
148. **16/11: o dono perguntou "não tem hospedagem no Cloudflare?"**
     - **Resposta:** o Cloudflare Pages hospeda páginas prontas (HTML), mas não roda WordPress (PHP + banco).
     - **O que o site é** (auditoria de 13/09):
       - 45 páginas de venda em Elementor Pro, com Rank Math, LiteSpeed Cache e Code Snippets;
       - checkout fora, na Assiny (`createOneClickBuy` → `pay.assiny.com.br`);
       - rastreio pelo GTM e pelo Stape (`server.`, que não muda);
       - nenhum formulário ou loja achado.
       Por isso uma **cópia estática no Cloudflare Pages é viável**.
     - **Opção A, estático no Cloudflare Pages:**
       - a favor: sem mensalidade de hospedagem; mais rápido; quase nada exposto a ataque (some o `wp-admin`, e o
         `/wp-json/wp/v2/users` deixa de expor o `admin`);
       - contra: o WordPress continua existindo para editar, num lugar fechado, e cada edição precisa de um
         "publicar" que gera a cópia de novo;
       - refazer no Cloudflare: redirecionamentos, a regra do `fbclid` (301) e o que o Code Snippets faz no servidor
         (ainda não lido).
     - **Opção B, hospedagem Hostinger + Cloudflare na frente** (proposta de 09/10): a equipe edita como hoje;
       ~R$ 46/mês.
     - **Para decidir:**
       - quem edita as páginas e com que frequência (houve edições em 03/09 e 12/09);
       - o que há no Code Snippets (precisa do acesso ao WordPress).
149. **16/11: o dono pediu "faça essas cópias no Cloudflare, mas não ponha no ar ainda".**
     - Também perguntou se dá para editar sem WordPress e como fica o rastreio.
     - **Cópia pronta em `site-estatico/`** (commit `2a46653`; ver o `README.md` da pasta):
       - 56 endereços e 347 arquivos, 24 MB;
       - conferência de 112 aberturas: os mesmos endereços de fora do original, nenhum arquivo faltando, fotos iguais em
         105 (as outras 7 com contador ou carrossel);
       - `montar.py` refeito do zero reproduz a pasta.
     - **Não foi para o Cloudflare.** O dono recusou passar a chave do Cloudflare Pages (formulário seguro, 16/11).
       - Caminho sem chave: no painel do Cloudflare, Workers & Pages › Create › Pages › Connect to Git.
       - Recomendado: um repositório só do site, para o Cloudflare não ler o resto. Cada push publica sozinho.
       - Esperando a decisão do dono.
     - **Rastreio:** vem junto, porque mora no código da página e em servidores de fora (Stape/GTM em `server.`, player,
       YouTube, Assiny, Meta).
       - Para refazer no Cloudflare na virada: a regra que tira `fbclid`/`utm`/`gclid` dos 301 (hoje do LiteSpeed) e os
         redirecionamentos do Rank Math, se houver.
     - **Achado:** o `robots.txt` da AZAN lista 5 sitemaps inexistentes (`sitemap613.xml`…), rastro comum de spam
       injetado. Conferir no WordPress.
     - **"Como provar que o muro já está funcionando?"** Conferido em 16/11: **o muro NÃO está ligado.**
       - NS no Cloudflare (`aldo`/`jule`), mas tudo cinza.
       - Apex e `www` em `45.224.128.177` (AZAN), cabeçalho `server: jupiter`, sem `cf-ray`.
       - `app.` em `177.7.61.136` (VPS).
       - `/cdn-cgi/trace` dá 404 nos dois.
       - **Prova para o dono no iPhone:** abrir `https://crystalnowpp.com.br/cdn-cgi/trace`.
         - Com o muro, aparece um texto curto com `colo=GRU`.
         - Hoje aparece a página "não encontrada" do site.
150. **16/11: "O que falta para isso funcionar? Por que me falou que estava funcionando? Para que está servindo?"**
     - **Erro meu:** no item 147 eu disse ao dono que o Cloudflare "aponta o endereço e protege o que vem de trás" e que
       "essa parte já está feita". Só a primeira metade era verdade.
       - Desde 22/09 o Cloudflare responde o DNS.
       - Nunca protegeu nada: tudo cinza, como o plano mandava.
       - Corrigido com o dono.
     - **Para que serve hoje:**
       - é o DNS do domínio inteiro, fora da AZAN;
       - foi por ele que nasceram `app.`, `api.`, `atendimento.` e os registros de e-mail do app (Resend: `send.`, DKIM,
         DMARC), que mandam o código de login;
       - a virada do site vira uma troca de minutos, com volta de minutos;
       - o certificado de borda já está pronto.
     - **Para o muro funcionar no site, dois caminhos:**
       1. **Laranja na frente da AZAN.** Depende do chamado #RAI-374885 (liberar os IPs do Cloudflare e ler
          `CF-Connecting-IP`), sem resposta; sem isso, o firewall da AZAN pode barrar o próprio Cloudflare e derrubar o
          site.
       2. **Recomendado: o site no Cloudflare Pages.** Lá ele já nasce atrás do muro. Falta:
          - subir a cópia (`site-estatico/`) pelo Connect to Git ou pela chave;
          - a regra do `fbclid`, os redirecionamentos e tirar o `noindex`;
          - a virada do `A` numa madrugada.
          A AZAN fica 15 dias de volta.
     - **No app** (`app.`, `api.`, `atendimento.`), o muro é outro passo, depois:
       - o certificado do Traefik por DNS ou o Origin CA;
       - o IP real do cliente pelo `CF-Connecting-IP` nos limites da API;
       - decisão explícita do dono.
     - `server.`, `mail.` e `ftp.` ficam sempre cinza.
151. **16/11: "Por que não teve resposta? Como buscar a resposta?" (chamado AZAN #RAI-374885).**
     - **Correção:** não se sabe se a AZAN respondeu.
       - O dono abriu o chamado no painel da AZAN em 28/09 (`pedidos/azan-chamado-cloudflare.md`).
       - A resposta vai para a área de cliente da AZAN e para o e-mail cadastrado na conta, que nenhuma sessão vê.
       - Ninguém encaminhou nada. Desde 28/09, todo o trabalho foi para o app.
       - "Sem resposta" quer dizer "nenhuma resposta chegou ao repositório".
     - **Como buscar:**
       - área de cliente da AZAN (hospeda.info) › Suporte › Meus chamados › #RAI-374885;
       - ou o e-mail da conta da AZAN, buscando "RAI-374885" ou "hospeda".
       - Mandar o texto ou o print para a sessão.
     - **Nota:** o caminho recomendado (site no Cloudflare Pages) não depende desse chamado. Ele só importa para pôr o
       muro na frente da AZAN.
152. **16/11: o dono colou um passo a passo para ligar o laranja (apex e `www`, `server.` cinza, SSL Full strict) e
     perguntou se faz sentido.** Também abriu o painel da AZAN (`painel.hospedainfo.com`) "para eu analisar".
     - **Painel da AZAN:** a sessão na nuvem não vê o navegador dele e não deve receber a senha. Pedido ao dono:
       - prints de Suporte › Meus chamados › #RAI-374885;
       - prints de Faturas (próxima data e valor) e de Serviços;
       - ligar o 2FA da conta, que estava desligado em 28/09.
     - **O passo a passo colado faz sentido, mas está incompleto** frente ao plano (`scripts/cloudflare-degrau2.sh` e
       `runbooks/madrugada-degrau2.md`). Falta:
       - o `AAAA` do apex também laranja;
       - o `ftp` (CNAME do apex) virar `A` cinza antes;
       - tirar o `+a` do SPF;
       - manter cinza também `mail.`, `ftp.`, `app.`, `api.`, `atendimento.`, `painel.`, `editor.` e `webhook.`;
       - antes: Rocket Loader off, "Add security headers" off (`referrer-policy`), Bot Fight Mode e bloqueio de IA off,
         Email Obfuscation off, Always Use HTTPS off no início, HSTS off;
       - janela 02:00–05:00 BRT, time avisado, vigia e volta para cinza;
       - nunca `fbclid` em URL com 301;
       - o risco do firewall da AZAN, que é o motivo do chamado.
     - **Duas formas de rodar:**
       - (a) o dono clica no painel seguindo a lista e a sessão confere de fora;
       - (b) chave do Cloudflare só da zona (DNS + settings): o script faz tudo às 02:00, com conferência e volta
         automáticas. Recomendada.
     - **Certificado da AZAN, conferido no crt.sh em 16/11: NÃO vale até 01/2027.**
       - É o AutoSSL da Sectigo, de 90 dias: de 29/09 a **26/12/2026**, cobrindo `crystalnowpp.com.br` e
         `*.crystalnowpp.com.br`.
       - Os outros dois (YE1 até 21/12, YR2 até 01/12) são os de borda do Cloudflare, que renovam sozinhos.
       - Com Full (strict), se o AutoSSL não renovar (risco: a zona saiu da AZAN), o site dá erro 526 depois de 26/12.
       - Mais seguro: instalar no cPanel da AZAN um Origin CA do Cloudflare (até 15 anos) antes do laranja.
153. **16/11: o dono mandou o chamado #RAI-374885 da área de cliente da AZAN.**
     - **Respondido em 28/09 às 15:57**, nove minutos depois de aberto, por Isabel L. (HospedaInfo): "Essa
       configuração é aplicada em toda nossa rede, de forma global, até por que 90% dos clientes usam CloudFlare".
       Chamado encerrado.
     - **O degrau 2 (laranja na frente da AZAN) está liberado do lado da AZAN.**
     - **Falta:**
       - o dono escolher como rodar: (a) ele clica, a sessão confere; ou (b) a chave da zona e o script
         (`runbooks/madrugada-degrau2.md`);
       - marcar a madrugada e mandar o aviso ao time 48 h antes (`pedidos/aviso-time-degrau2.md`);
       - Origin CA no cPanel antes de 26/12 (o AutoSSL vence nesse dia).
     - **Permissões da chave (b)**, só da zona `crystalnowpp.com.br`:
       - DNS: Edit;
       - Zone Settings: Edit;
       - Transform Rules: Edit;
       - Zone WAF: Edit;
       - Bot Management: Edit;
       - SSL and Certificates: Read;
       - Page Rules: Read;
       - Cache Rules: Read;
       - Analytics: Read.
154. **16/11: o dono escolheu (b), a chave da zona e o script. O formulário seguro não abriu: a conversa estava longa
     demais.**
     - **O dono põe a chave nas configurações do ambiente:**
       - menu do ambiente no título da sessão › Edit › Network secrets (ou API credentials);
       - host `api.cloudflare.com`, cabeçalho `Authorization`, valor `Bearer <token>`.
     - **Na sessão que rodar:**
       - `export CLOUDFLARE_API_TOKEN=substituido-pelo-proxy`: o script manda `Authorization: Bearer …` e o proxy troca
         pelo valor salvo;
       - primeiro uma leitura de teste (`scripts/cloudflare-degrau2.sh foto`).
       - Se esta sessão não pegar a chave, a madrugada roda numa sessão nova ("a new session picks it up").
     - **Data proposta:** madrugada de quarta, 18/11, às 02:00 BRT. Aviso ao time hoje, 16/11. Esperando o dono
       confirmar.
155. **15/11 23:39 BRT: o dono disse "faça agora!" e perguntou se corre risco de tirar os sites do ar ou mudar os
     links.**
     - **Teste:** a chave ainda não chega a esta sessão (`/user/tokens/verify` deu "Invalid request headers" com o
       valor de troca).
     - **Roteiro desta madrugada:** `runbooks/madrugada-degrau2-2026-11-16.md`, com a branch atual e a chave pelo proxy.
       - 00:30 BRT: preparação.
       - 02:00 BRT: virada, com volta automática.
       - 02:30 BRT: consolidação.
       - 03:30, 07:00 e 12:00 BRT: conferências.
     - **Resposta ao dono:**
       - os links não mudam;
       - o app, o rastreio (`server.`) e o e-mail ficam fora;
       - risco pequeno de o site cair alguns minutos, com volta para cinza em ~1 minuto;
       - fazer às 02:00 (em ~2 h 20), não agora, pela regra da janela.
     - **23:41 BRT:** o dono disse "coloquei o token", mas o ambiente Default não tem nada salvo: `network_secrets` vazio
       e nenhuma variável. A chamada de teste continua recusada.
       - Pedido: salvar de novo em Network secrets (ou, se o app não oferecer, na variável `CLOUDFLARE_API_TOKEN`).
       - Depois a sessão confere com `get_environment` e abre uma sessão nova para a madrugada, se esta não pegar.
156. **15/11 23:55 BRT: DEGRAU 2 FEITO.** O Cloudflare está na frente do site, a pedido do dono ("agora inclusive";
     fora da janela, com `FORA_DA_JANELA=sim`).
     - **O que mudou:** apex, AAAA e `www` laranja; `ftp` virou A/AAAA cinza; SPF sem `+a`; e-mail obfuscation off;
       SSL custom/strict.
     - **Conferido:**
       - `validar` sem erro e `saude` sem respostas ruins;
       - 56 de 56 páginas com 200 pelo Cloudflare;
       - `server.`, `app.` e `api.` fora do muro e ok.
     - **Script:** `PAGERULES_CONFERIDAS` (chave de conta não lê Page Rules: 1011). O dono mandou seguir sem conferir.
     - **Pendente:**
       - o `colo=` no iPhone do dono (precisa ser do Brasil);
       - consolidação às 00:30 BRT;
       - conferências às 02:00, 07:00 e 12:00;
       - Origin CA antes de 26/12;
       - apagar a chave.
     - Relatório: `auditorias/2026-11-16/RELATORIO.md`.
157. **16/11 00:30 BRT: consolidação do degrau 2 feita.** O dono não tinha mandado o `colo=`, mas as métricas do
     Cloudflare mostraram os visitantes do Brasil todos em POP do Brasil (GRU 2.602, GIG 342…).
     - `saude` 30 min: 3.999 pedidos e 0 ruins.
     - `https` (Always Use HTTPS) e `regras` (xmlrpc 403, freio no wp-login, `/crystal-teste` sem barra) aplicados.
     - `saude` e `validar` ok depois de cada passo.
     - **Faltam:**
       - conferências das 07:00 e das 12:00 BRT (agendadas);
       - Origin CA antes de 26/12;
       - regra do `fbclid` em redirecionamento;
       - apagar a chave depois das 12:00.
158. **16/11: o dono pediu mais informações para entender o degrau 2.** Explicado em linguagem simples:
     - o que é o muro, o que ele faz agora e o que não mudou (links, páginas, Elementor, checkout, rastreio, e-mail, app);
     - como ver funcionando (`/cdn-cgi/trace`, Analytics do Cloudflare);
     - o cuidado com imagem trocada com o mesmo nome (Caching › Purge);
     - a volta e o que falta.
159. **16/11 07:00 BRT: conferência do degrau 2 ok.**
     - `saude` 60 min: 4.903 pedidos e 0 ruins. `validar` sem erro.
     - 56 de 56 páginas com 200 pelo Cloudflare.
     - `server.`, `app.` e `api.` ok.
     - Falta o fechamento das 12:00.
160. **16/11: o dono pediu "faça uma revisão de segurança na Crystal, nos nossos sites e em toda a infraestrutura".**
     - **Como:** só leitura, nada mudado em produção. Relatórios em `auditorias/2026-11-16/seguranca/`.
       - Cinco revisores independentes de código: entrada e sessões (`01`), mídia e arquivos (`02`), painel/dados/IA
         (`03`), VPS e roteiros (`04`), funções da agência no Supabase (`05`).
       - A sessão principal fez a superfície externa, o Cloudflare, o e-mail, o Supabase e o GitHub (`06`).
     - **Parcial das 12:00 BRT** (`06-superficie-externa.md` e `02-midia-arquivos.md` prontos; `01`, `03`, `04` e `05`
       em andamento):
       - **X-01 (alto, só o dono):** as chaves legadas do Supabase continuam ligadas e são de 28/07; a `service_role`
         vazada em 06/10 (INF-02) segue válida. Desligar em Settings › API Keys. A agência parou de gravar em 16/10.
       - **X-02 (alto):** n8n na `1.123.10`, com correções críticas publicadas depois (`1.123.22`, `.33`, `.83`), e o
         `editor.` aberto na internet, com `/metrics` sem senha.
       - **Médios:**
         - PHP 7.4 no site;
         - `robots.txt` alterado em 23/08 com sitemaps falsos (possível rastro de invasão; sem sinal ativo de fora);
         - usuário `admin` exposto;
         - DMARC `p=none`;
         - identidade SES desconhecida no DNS;
         - VPS pedindo reinício.
       - **Novo:** 15 Edge Functions da agência ativas no Supabase, 9 sem JWT, e 3 crons por minuto. Em análise (`05`).
       - **Mídia (`02`):** nada crítico nem alto; 1 médio (vídeo do aviso servido como chegou, com metadados) e 6 baixos.
       - **Ok:** cabeçalhos e CORS do app e da API, Portainer restrito, cadastro do Chatwoot fechado, RLS em tudo,
         dependências de produção sem aviso.
161. **16/11 12:00 BRT: degrau 2 fechado.**
     - `foto`, `saude` (60 min: 5.609 pedidos, 29 ruins, 0,5%) e `validar` ok; 56 de 56 páginas pelo Cloudflare;
       `server.`, `app.` e `api.` ok.
     - `auditorias/2026-11-16/RELATORIO.md` fechado, com a tabela do que foi aplicado e os pendentes.
     - **Corrigido no `validar`:** o teste do `http://` mandava `fbclid`/`utm` a um endereço que responde 301 (contra a
       regra da casa). Conferido de fora: nenhum redirecionamento e nenhuma das 56 páginas guardou o parâmetro.
     - **Pendentes:** Origin CA antes de 26/12; regra do `fbclid` em redirecionamento; Page Rules não conferidas; a
       chave do Cloudflare continua no ambiente até o dono decidir sobre as regras novas da zona (item 162).
162. **16/11: revisão de segurança, resultado.**
     - **Relatórios:** `auditorias/2026-11-16/seguranca/`. No GitHub estão `02`, `03` e `06`. **O `00-resumo.md` e os
       relatórios `01`, `04` e `05` ficaram fora do git** (`.git/info/exclude`), porque **este repositório está
       público** e eles trazem o passo a passo das falhas. O dono recebeu os arquivos em 16/11. Quando o repositório
       for privado: tirar a linha do `exclude`, commitar e dar push.
     - **Placar final (com o `05`, item 163):** 1 crítico pela escala do revisor do `05`; 12 altos novos (3 na
       entrada, 1 no painel, 2 na VPS/roteiros, 2 vistos de fora, 4 nas funções da agência) e 2 altos de 24/10 ainda
       abertos em produção.
     - **Seis pontos para hoje, na ordem do resumo** (todos conferidos na produção em 16/11):
       1. repositório público: deixar privado (antes, um comando na VPS guarda os yaml ao lado do script);
       2. uma chave antiga da entrada do app a desligar no `.externos`, com `app-subir` da mesma tag;
       3. chave legada do Supabase: desligar as legadas **e** revogar o segredo JWT legado (só desligar não basta);
       4. n8n desatualizado e sem as travas de 24/10: 2FA hoje, atualização na noite da infraestrutura;
       5. função de compra do Supabase sem a trava de 24/10: SQL único a preparar, com teste;
       6. trava do Traefik contornável no Chatwoot: Traefik novo na noite da infraestrutura.
     - **Conferido nos registros do Supabase (7 dias, 09 a 16/11):** só a nossa VPS (app e n8n, chave nova) e as funções
       internas chamam a API. Nenhum pedido com chave legada nem de endereço desconhecido. Desligar as legadas não
       quebra nada nosso.
     - **Ponto de fundo:** a noite da infraestrutura de 24/10 não aconteceu. O script da VPS é o de 23/10 e 18 das 30
       correções INF existem só no repositório. O pacote envelheceu e precisa ser refeito antes de marcar a noite.
     - **Diário:** e-mails de clientes trocados pela inicial (regra: só primeiro nome).
     - **Próximos passos do Claude, quando o dono mandar:** versão do app com as correções (4 curtas primeiro); SQL
       único da função de compra; pacote da noite da infraestrutura refeito; 3 regras novas no Cloudflare; DMARC.
163. **16/11 (tarde): relatório `05` entregue e conferido no banco. A revisão está completa.**
     - **O que existe:** o projeto do Supabase ainda roda 15 funções e 3 tarefas (cron 3, 4 e 5, de minuto em minuto)
       escritas pela agência. O app novo usa só uma, `crystal_hybrid_search`, como reserva da busca: **não apagar**.
     - **O achado principal:** as três portas de entrada de pagamento antigas não conferem quem chama, e as tarefas
       entregam o que chega a um servidor da agência. Desde 16/10 passaram por ali 150 eventos da Guru (até 26/10) e 2
       pagamentos do PayPal (21/10 e 12/11). O webhook do PayPal ainda aponta para a função antiga.
     - **Conferido pela sessão principal:**
       - tarefas ativas e filas vazias;
       - as tabelas de compras e assinaturas da agência não mudam desde 12/10 (sinal de que o n8n dela não grava mais
         no nosso banco);
       - o arquivo das filas (8,3 mil eventos com dado pessoal) **não sai pela API**, que só expõe `public`,
         `graphql_public` e `pgmq_public`.
     - **Ordem combinada (passo 3 do `00-resumo.md`):** desligar as 3 tarefas (Claude, com o "pode" do dono;
       reversível) → trocar o endereço no PayPal → desligar as chaves legadas → guardar cópia do código e apagar as 14
       funções → remover a conta da agência do Auth → trocar a senha do banco → **por último e acompanhado**, revogar o
       segredo JWT legado (a função de reserva da busca confere crachá).
     - **Para o dono conferir:** quem pagou pelo PayPal em 21/10 e 12/11 e se essas duas pessoas têm acesso.
     - **Esperando o dono:** repositório privado; a chave antiga da entrada no `.externos`; o "pode" para desligar as 3
       tarefas; os passos do painel do Supabase.
164. **16/11 (tarde): Paulinho sem código; e o combo da Black.**
     - **Paulinho:** o e-mail não existia em lugar nenhum (base antiga, assinaturas, acessos, `crystal_compras`). Sem
       compra achada, o app não manda o código. **Liberado a pedido do dono** com
       `app_aluno_corrigir_cadastro('liberar_manual', …)`, nome "Paulinho" (tirado do e-mail; corrigir na ficha se for
       outro). Conferido: o login responde `liberado = true`.
     - **Combo da Black: a compra não chega ao nosso sistema.** Em 14 dias, 432 eventos da Assiny chegaram ao nosso n8n,
       todos de 5 produtos (Nova Melhor Amiga, Recuperação, Botão Dourado, Renovação, Pacote de Imagens). Nenhum do
       combo, nem como "ignorado". A fila antiga da agência também não recebe nada da Assiny desde 12/10.
       - **Causa provável:** na Assiny, o webhook do nosso n8n não está ligado ao produto do combo (ou o combo aponta
         para outro endereço, talvez o da agência).
       - **Ação do dono na Assiny:** abrir o produto do combo › Webhooks/Integrações e ligar o mesmo webhook dos outros
         produtos; anotar o endereço que estiver lá hoje.
       - **Ação do Claude depois:** quando o primeiro evento do combo chegar, ele aparece como `ignorado_produto` com o
         id; incluir esse id em `crystal_compras_produtos`, se o combo dá o app.
       - **Quem já comprou o combo:** o dono exporta da Assiny a lista de e-mails das vendas do combo e cola para o
         Claude; liberação em lote pela mesma função (sem gravar e-mail no repositório).
     - **16/11: o dono autorizou "liberar todos do combo black".** Não há rastro de nenhum comprador do combo no que o
       Claude alcança: nada em `crystal_compras`, em `crystal_compras_eventos` nem nas tabelas da agência (busca por
       "black", "combo" e "curso" em produto e oferta). **Esperando a exportação da Assiny** (vendas aprovadas do combo).
       Ao chegar: `liberar_manual` para cada e-mail, pulando reembolsados e cancelados; relatório com contagens, sem
       e-mail no repositório.
165. **16/11 (fim da tarde): os 56 compradores do combo da Black liberados.**
     - **Fonte:** exportação da Assiny que o dono anexou (56 vendas `paid` de "Combo - Black Friday 2026", oferta
       "[R$997,00][NAO ALUNOS]", de 11/11 21:11 a 16/11 07:11). O arquivo ficou só no upload da sessão; nada de e-mail ou
       CPF no repositório. A lista temporária no scratchpad foi apagada.
     - **Antes:** 31 já entravam (clientes de antes) e 25 sem acesso.
     - **Feito:**
       1. produto do combo (`3c243b20-7ac2-4b8a-96f8-70b97c507473`) incluído em `crystal_compras_produtos`: as próximas
          compras e reembolsos do combo passam a ser tratados assim que a Assiny avisar o nosso n8n;
       2. cada venda passou por `app_compra_evento` como `approved_purchase`, com o id da transação da Assiny. Se a Assiny
          mandar o mesmo evento depois, ele cai como "repetido"; o reembolso de uma dessas transações bloqueia certo.
          Resultado: 45 novos e 11 que já tinham linha ativa.
     - **Depois:** 56 de 56 com login `liberado` e compra ativa.
     - **Pontos de atenção:**
       - **Jhonatan** tinha sido bloqueado por reembolso em 12/11. A compra agora está ativa, mas a conta dele no app pode
         ter ficado desligada (caso Jefferson): se não entrar, "Reativar acesso" na ficha.
       - **Tiago P.** comprou com o e-mail digitado errado (domínio "hotmal"). Está liberado com esse e-mail; se ele tentar
         com o certo, não acha. Corrigir o e-mail na ficha, se ele pedir.
       - **Paulinho** estava na lista: a liberação manual virou a compra do combo, com o nome completo.
       - O CPF não foi passado (só a marca serviria para a entrada por CPF, que deve ser desligada).
     - **Falta, do dono:** ligar o webhook do nosso n8n no produto do combo na Assiny. Até lá, cada venda nova do combo
       fica sem acesso e precisa de nova exportação.
     - **Webhook do combo:** o dono vai ligar pela extensão Claude in Chrome. O endereço do webhook é segredo (o caminho
       secreto do n8n) e não está no repositório; não precisa sair da Assiny: basta incluir o produto do combo no
       webhook da Crystal que já existe (Integrações > Webhooks). Pedido ao dono: não usar "enviar teste" (criaria uma
       compra de teste); o Claude confere na próxima venda real do combo (`crystal_compras_eventos`, produto
       `3c243b20…`).
166. **16/11 ~18:00 BRT: vendas desde sexta (13/11 00:00 BRT) e entradas com senha.**
     - **Vendas que chegaram pelo webhook:** 111 aprovadas (13/11: 25; 14/11: 38; 15/11: 35; 16/11 até ~18h: 13). Por
       produto: Nova Melhor Amiga 69, Botão Dourado 21, Recuperação 21. Mais 4 pacotes de imagens (complemento).
     - **Combo da Black (exportação da Assiny):** 7 desde sexta (5 em 13/11, 1 em 15/11, 1 em 16/11); os outros 49 são de
       11 e 12/11. Total de vendas da Crystal desde sexta: 118.
     - **Reembolsos:** 4. **"Assinatura cancelada":** 39, todas sem nunca terem sido liberadas e no mesmo minuto da
       criação: são pagamentos que não se completaram (cartão recusado ou desistência), não vendas perdidas.
     - **Observação:** a versão com e-mail e senha entrou no ar no domingo, 15/11 ~15:40 BRT, não na sexta.
     - **Quantos entraram com senha:** fica no banco do app, na VPS, que o Claude não alcança. Comando só de leitura
       entregue ao dono (conta `auth.login` com `codigo = senha` no `audit_log`, senhas criadas em `user.password_set`
       e todas as entradas de cliente em `auth_events` desde 15/11 18:40 UTC).
167. **16/11 ~18:10 BRT: Pedro (Outlook) sem código.** Compra ativa ("CRYSTAL - Recuperação", 12/11, liberada no mesmo
     dia, sem bloqueio) e o login responde `liberado = true`: o problema não é a base. Hipóteses, na ordem: o código cai
     no Lixo eletrônico ou não chega no Outlook (caso já visto com Microsoft, itens 36 e 126); conta do app desligada;
     limite de tentativas. Caminho entregue ao dono: ficha › "Pegar código de acesso" e mandar pelo WhatsApp; conferir
     na ficha se a conta está desativada; no Resend, procurar o endereço (Delivered, Bounced ou nada).
168. **17/11: Luiz (comprou com o e-mail digitado errado).** Compra ativa de 16/11 ("CRYSTAL - A NOVA MELHOR AMIGA DOS
     HOMENS", anual) num e-mail com uma letra trocada. O CPF informado pelo dono confere com a marca da compra (mesma
     pessoa). E-mail trocado com `app_aluno_trocar_email(<id da compra>, <e-mail certo>)`: `trocado`. Conferido: o e-mail
     certo responde `liberado = true`; o errado não acha mais nada. Se já existir conta do app no e-mail antigo, o login
     acha pelo contato e acompanha o e-mail novo sozinho. E-mails e CPF fora do repositório.
169. **17/11: Eduardo e Francisco "não aparecem na Crystal".**
     - **Eduardo** (comprador do combo): liberado desde 12/11 (liberação manual; virou a compra do combo em 16/11). O CPF
       informado confere. Login `liberado = true`. Não aparece no painel porque a busca do painel
       (`app_equipe_buscar_aluno`) só olha a base antiga e as contas do app; compra nova de quem ainda não entrou
       nenhuma vez fica invisível ali. Ele só precisa entrar.
     - **Francisco** (Portugal): não existia em lugar nenhum; a equipe achou a compra na Assiny. Liberado com
       `liberar_manual` (nome "Francisco"); login `liberado = true`. **Falta saber qual produto ele comprou**: se não for
       um dos que chegam ao nosso n8n, há outro produto sem webhook (como o combo).
     - **Proposta (não feita):** a busca do painel passar a olhar também `crystal_compras`, para a equipe achar quem
       comprou e ainda não entrou.
170. **17/11: o webhook do combo da Black está funcionando.**
     - Depois da carga manual dos 56 (16/11 16:29 BRT), chegaram sozinhos pelo nosso n8n: 2 compras do combo (16/11
       21:48 e 23:21 BRT, liberadas) e 1 reembolso (17/11 15:10 BRT, bloqueado certo). Total do combo na tabela: 58.
     - **Francisco comprou o combo**, mas não estava na exportação de 16/11, que ia só até 07:11 daquele dia. Há uma
       janela sem cobertura: **16/11 de 07:11 até o webhook ser ligado** (o primeiro aviso chegou às 21:48). Quem
       comprou nessa janela pode estar sem acesso.
     - **Pedido ao dono:** nova exportação da Assiny das vendas pagas do combo (pode ser o período inteiro); o Claude
       passa tudo de novo pelo `app_compra_evento`. O que já entrou cai como "repetido" e o reembolsado continua
       bloqueado (a transação já tem bloqueio), então repetir não estraga nada.
     - Eduardo: confirmado ok (liberado, CPF confere).
     - **Francisco: confirmado ok** (liberado). Entra sem CPF: com a senha ligada, a tela não pede CPF (`pedeCpf` fica
       falso quando `pedeSenha` é verdadeiro); primeiro acesso = e-mail, código no e-mail, criar a senha.
171. **18/11: Leonardo "não aparece na Crystal".** Comprador do combo, liberado desde 16/11 (carga dos 56); login
     `liberado = true`. Só nunca entrou, por isso não aparece na busca do painel (item 169). O e-mail tem 30 letras antes
     do @ (o limite do Gmail) e termina sem o "a" final do sobrenome: ele precisa digitar exatamente como na compra.
     Terceiro caso igual em dois dias: reforçar ao dono a proposta de a busca do painel olhar também `crystal_compras`.
172. **18/11: Paulinho de novo (com CPF).** No Supabase está tudo certo: compra ativa e o CPF informado confere. Mas a
     história mudou: o **combo foi reembolsado em 17/11 às 15:10** e às **20:57 ele comprou a "CRYSTAL - Recuperação"**;
     o login do Supabase responde `liberado = true`.
     - **Provável bloqueio no app (VPS):** o reembolso pode ter chegado também ao webhook de reembolso do app. Se ele já
       tinha conta, ela foi desligada (motivo `refund`): o painel mostra "Religar" na ficha. Se não tinha, o app criou
       uma conta **pré-bloqueada** com o e-mail dele (motivo `preblock`), e **o painel não oferece "Religar" para
       pré-bloqueio**: o login dá "acesso desligado" e nada no painel resolve.
     - **Entregue ao dono:** um comando que mostra o estado da conta e só religa se for pré-bloqueio (mesmos campos que o
       "Religar" do painel zera; nome "Aluno" vira "Paulo"; a auditoria com hash não é escrita à mão). Se for `refund`,
       usar "Religar" no painel.
     - **Lacuna de produto (já anotada no item 138):** recompra depois de reembolso não religa a conta sozinha; e
       pré-bloqueio não tem saída pelo painel. Proposta para a próxima versão: religar sozinho quando a base mostrar
       compra nova e ativa depois do bloqueio.
173. **19/11: quatro pedidos de uma vez.**
     - **Cliente com erro ao criar a senha ("Sua sessão terminou"):** o e-mail informado não está em compra nenhuma; na
       base antiga há o Nathan (anual ativa até 09/2027) com um e-mail parecido (sublinhado, sem o "xx"). Causa provável:
       a conta do app tem o e-mail novo; ao renovar o acesso (a cada 15 min), `baseRecusou` confere o e-mail na base, não
       acha e derruba a sessão (`auth.base_recusou`). **Esperando o dono confirmar** que é a mesma pessoa (CPF ou nome);
       batendo, trocar o e-mail na base com `app_aluno_trocar_email`. Os prints mostraram as senhas que ele tentou: pedir
       outra senha, sem documento.
     - **Clara:** acesso sem compra a pedido da equipe (`liberar_manual`, nome "Clara", oferta anotada "Acesso pedido pela
       equipe em 19/11/2026 (Clara); sem compra"). Login `liberado = true`.
     - **/reset limpar a tela:** mudança no app, branch `painel/reset-limpa-tela` (agente em andamento). Desenho:
       esconder, não apagar (o cliente vê só o que veio depois do recomeço; equipe, Dossiês e exportação continuam vendo
       tudo); o `done` do reset leva uma marca e a tela limpa na hora.
     - **Formulário 2 h depois da compra:** mudança no app, branch `painel/mensagem-pos-compra` (agente em andamento).
       Desenho: três chaves na Operação (`op_pos_compra` desligada de fábrica, `op_pos_compra_texto` com a mensagem do
       dono, `op_pos_compra_horas` = 2); agendador a cada ~10 min entrega uma bolha da Crystal uma vez por conta, para
       compras dos últimos 7 dias; quem ainda não entrou recebe ao entrar. Migração aditiva (`users.pos_compra_enviada_em`).
       **Função nova no Supabase, já aplicada:** `app_compras_recentes(p_desde, p_ate)`, só leitura, só `service_role`
       (`crystal-em-casa/supabase/app_compras_recentes.sql`). **O dono mandou dois links diferentes**; o padrão é o da
       mensagem (`…SD9t…`), editável no painel.
     - Depois dos dois agentes: juntar as duas branches numa versão só, portão, CI, imagens e roteiro.
174. **19/11 (tarde): versão `painel/reset-poscompra` montada (`6180988b`, tag `sha-6180988`).**
     - Junção sem conflito de `painel/reset-limpa-tela` (/reset limpa a tela) e `painel/mensagem-pos-compra` (formulário
       depois da compra), as duas a partir da `2e2e745f` (no ar).
     - **Portão local:** tipos, lint e testes de shared, API e web verdes; Crystal com um teste de velocidade que falha
       com a máquina carregada e passa sozinho (`apps/crystal` não mudou); e2e de reset, formulário, jornada e erros
       23/23.
     - **Portão completo local (1,1 h):** tudo verde (testes 484 + 2.965, build, Safari, audit, e2e do e-mail), menos
       o e2e inteiro: 457 passaram e 4 falharam, todos em `mobile-audit.spec.ts` (medida de pixel: "Conversa" a 1,6 px
       da curva da pílula com letra grande, mínimo 2; e `/equipe/mensagens` a 360 px com conteúdo fora da tela, para
       admin, suporte e técnico). **As mesmas 4 falham na versão no ar** (`cw-junta`, `2e2e745f`): a spec rodou nas
       duas com o mesmo resultado (24 passaram e 4 falharam). Não é da versão nova: **PODE SUBIR**, assim que houver
       imagens. As 4 ficam para uma correção à parte.
     - **GitHub Actions bloqueado de novo:** CI e `imagens-vps` falham em 1 segundo, sem log (mesmo sintoma da cobrança
       de 28/10). Caminho A: o dono resolve a cobrança e o Claude dispara as imagens. Caminho B: `app-construir` na VPS
       com o SHA de 40 letras.
     - **Roteiro:** `crystal-em-casa/publicar-reset-poscompra.md`, já com o superadmin pedido em 19/11
       (`marketing@` em `SUPERADMIN_EMAILS` via `app-definir`, lista inteira; a pessoa precisa ser admin no painel) e o
       `LOGIN_CPF=desligado` da revisão de 16/11.
     - **Formulário:** desligado de fábrica; ao ligar, quem comprou nos últimos 7 dias recebe de uma vez (233 em 19/11,
       só quem tem conta); o link vira o botão "Abrir o formulário"; não respeita o horário de silêncio; dois links
       diferentes do dono, padrão o da mensagem.

175. **19/11 (tarde): Wilson ("cadastrar o e-mail novo; o antigo era outro").** O e-mail que o suporte pediu para
     cadastrar (`j***30@hotmail.com`) **já é o do cadastro dele** na base antiga: cliente da Assiny desde 09/05, assinatura
     ativa, e o login responde `liberado = true`. O e-mail "antigo" (`j***10@hotmail.com`) não existe em lugar nenhum
     (nem base, nem compras). O cadastro foi atualizado em 06/11; pode ter sido a troca, feita antes. Nada foi mudado.
     Caminho entregue: entrar com o e-mail certo, "Primeiro acesso" ou "Esqueci a senha" para receber o código e criar a
     senha; se o código não chegar, ficha › "Pegar código de acesso" e mandar pelo WhatsApp.
176. **20/11 (~12:45 UTC): "a mensagem está chegando depois de 2 h?" Ainda não sai: a versão do formulário não está no
     ar.** Conferido de fora, sem a VPS:
     - o app web no ar ainda diz "As mensagens continuam na tela." no diálogo de recomeçar (a `6180988` diz que saem);
     - `/auth/modo` responde `"cpf":true` (o `LOGIN_CPF=desligado` do roteiro também não foi feito);
     - os logs do Supabase (24 h) não têm nenhuma chamada a `app_compras_recentes`;
     - o GitHub Actions continua sem rodar nada desde 19/11 13:50 UTC (sem imagem da `sha-6180988`).
     Como foi feito: a cada 10 min o app procura compras com mais de 2 h (até 7 dias), então a mensagem chega entre 2 h e
     2 h 10 depois da compra; quem ainda não tem conta recebe na primeira volta depois de entrar no app.
177. **20/11 (~12:48 UTC): "pode montar as imagens".** Disparado o `imagens-vps` na `painel/reset-poscompra` (run
     44738769365): os 3 trabalhos falharam em 1 segundo, sem log, como em 19/11. O GitHub continua bloqueado. Aqui não há
     Docker funcionando nem credencial de escrita no ghcr.io, e o Claude não entra na VPS: as imagens só saem pela VPS,
     com o dono rodando `bash bootstrap-vps.sh app-construir painel/reset-poscompra 6180988` (conferido na versão
     `97b5ad2` do script: aceita SHA de 7 a 40 letras; o `app-subir` aceita imagem montada na VPS). Roteiro
     atualizado com o passo a passo do token (fine-grained, só `crystal-web-chat`, Contents Read-only, 7 dias) e o
     `backup` antes do `app-subir`.
178. **20/11 (~12:50 UTC): o dono resolveu a cobrança do GitHub.** Disparado o `imagens-vps` na
     `painel/reset-poscompra` (run 44739108755): os 3 trabalhos passaram do "Set up job" e estão montando de verdade.
     O CI da junção (run 44537382821) foi rodado de novo. Volta marcada para conferir as imagens.
179. **20/11 (~12:58 UTC): imagens da `6180988` pararam no audit; nova tag `sha-7e9de25`.** Com o GitHub de volta, os
     3 trabalhos do `imagens-vps` (run 44739108755) caíram no `pnpm audit --prod --audit-level=moderate`: alertas
     publicados depois do portão de 19/11, `next <= 15.5.28` (3 moderados) e `effect <= 3.22.0` (alto, ReDoS, via
     `prisma > @prisma/config`, que fixa a 3.21.0 até na 6.19.3). Correção `7e9de250` na `painel/reset-poscompra`:
     `next` 15.5.29 e override `effect: 3.22.4` (a 3.22.5 tem menos de 7 dias e o `minimumReleaseAge: 10080` recusa).
     Audit limpo, tipos ok, build do web ok, `prisma validate/generate` ok. Disparados `imagens-vps` (run 44740155047) e
     CI (run 44740149938); e2e de login com senha, jornada, reset, formulário e erros rodando aqui (porta 3520).
     Roteiro trocado para `sha-7e9de25`. Estimativa dada ao dono: 30 a 40 minutos.
180. **20/11, 13:02 UTC: imagens `sha-7e9de25` PRONTAS, pode subir.** `imagens-vps` run 44740155047 verde (audit,
     build e push das 3 imagens). E2e local da `7e9de250` (login com senha, jornada, reset, formulário, erros): 23/23.
     CI completo (run 44740149938) rodando: audit, tipos, lint e testes de shared já verdes. Roteiro
     `crystal-em-casa/publicar-reset-poscompra.md` com a tag nova; na VPS é só a subida (sem `app-construir`).
181. **20/11 (~13:25 UTC): o dono pediu o passo a passo para subir a `sha-7e9de25`.** CI (run 44740149938): audit,
     tipos, lint, quatro suítes, build do web, Safari e e2e do login só com e-mail verdes; e2e inteiro rodando.
     Roteiro ganhou o `bash bootstrap-vps.sh backup` antes do `app-subir` (há migração). Conferido no script `97b5ad2`:
     `LOGIN_CPF` do `.externos` vai para o `api.env` (só as chaves da Crystal ficam de fora) e o app aceita
     `ligado|desligado`.
182. **20/11 (~13:50 UTC): `sha-7e9de25` NO AR.** O dono mandou o `app-status`: api, crystal e web em `sha-7e9de25`,
     HTTPS ok. Conferido de fora: `/auth/modo` → `{"modo":"email","cpf":false,"senha":true}` (entrada por CPF fechada);
     o app web já tem "As mensagens antigas saem da tela." e "Formulário depois da compra". A volta é a `sha-2e2e745`
     (com o passo da memória). Falta o dono confirmar: o passo da memória (comando seguro mandado, que mostra só o
     limite e o `NODE_OPTIONS`), o superadmin da `marketing@` e ligar o formulário no painel. Com o formulário ligado,
     dá para ver nos logs do Supabase as chamadas a `app_compras_recentes` (a cada 10 min).
183. **20/11 (~14:00 UTC): passo da memória conferido na `sha-7e9de25`.** `docker service inspect`: Crystal com limite
     2684354560 (2560M) e API com 2147483648 (2048M). Falta: o dono confirmar o superadmin da `marketing@` e ligar o
     formulário (Configurações › Produto); depois conferir nos logs do Supabase as chamadas a `app_compras_recentes`.
184. **20/11 (~14:10 UTC): superadmin da `marketing@` travado.** A conta com esse e-mail no app é de **cliente**
     (`role = user`) e não aparece em Equipe. No Supabase não há compra nem cadastro com esse e-mail (a conta de cliente
     não consegue mais entrar pelo login de cliente). O app não deixa: trocar o papel de cliente para equipe
     (`ROLE_CHANGE_FORBIDDEN`, regra A05 item 7) nem criar conta de equipe com e-mail já usado (`EMAIL_EXISTS`; o login
     acha a conta pelo e-mail). Caminho entregue ao dono, respeitando a regra: (1) conferir a linha; (2) liberar o
     e-mail renomeando a conta de cliente para `marketing+cliente@…` (`update … where lower(email)=… and role='user'`,
     tem de dar `UPDATE 1`); (3) incluir em Equipe como Administrador; (4) se o `app-definir SUPERADMIN_EMAILS` já foi
     feito antes do `app-subir`, vale na hora; se não, `app-definir` + `app-subir sha-7e9de25` + passo da memória.
185. **20/11 (~14:15 UTC): e-mail da `marketing@` liberado.** Na VPS: uma linha só (`user`, `active`, criada em 06/10);
     o `update` respondeu `UPDATE 1` (a conta de cliente agora é `marketing+cliente@…`, nada apagado). Próximo: o dono
     inclui `marketing@` em Equipe como Administrador e confere se o `api.env` da subida já tem o e-mail em
     `SUPERADMIN_EMAILS` (`grep -c`, só a contagem); se der 0, `app-definir` + `app-subir sha-7e9de25` + memória.
186. **20/11 (~14:25 UTC): a subida da `sha-7e9de25` TIROU DO AR as Enquetes.** O `app-status` que o dono colou ANTES
     de subir mostrava API `sha-7d6dbed` e web `sha-0856897` (Crystal `sha-2e2e745`): a branch
     `painel/disparo-sem-codigo` de 18/11 (outra sessão: Enquetes, "enviar e agendar sem código por e-mail", horário
     de silêncio pelo horário de Brasília; migração `wen1_01_aviso_enquete`). O roteiro dizia "deve ser sha-2e2e745" e
     ninguém conferiu. A `7e9de25` saiu da `2e2e745f`, sem esses commits. Erro do Claude: não conferir a versão no ar
     antes de montar a junção.
     - **Volta para o que estava:** `docker service update --with-registry-auth --image
       ghcr.io/lfcrystal766/crystal-web-chat-api:sha-7d6dbed crystal_app_app_api` e o mesmo para o web com
       `sha-0856897` (Crystal fica na `7e9de25` ou volta para `sha-2e2e745`); depois o passo da memória.
     - **Correção em andamento:** branch `painel/enquete-reset` = `7d6dbed0` + merge da `painel/reset-poscompra`,
       commit `2b645e9e` (tag `sha-2b645e9`). 3 conflitos resolvidos mantendo os dois lados: `memory-chat.ts` e
       `prisma-chat.ts` (`votarNaBolhaDeTeste` + `listPage` com `depoisDe`) e `use-chat.test.ts` (os dois `describe`).
       Portão rápido e e2e de enquete, mensagens, reset, formulário, login, jornada e erros rodando (portas 3540/3560);
       CI e `imagens-vps` disparados no GitHub.
     - **Outros problemas da sessão do dono na VPS:** (1) no `app-definir SUPERADMIN_EMAILS` ele digitou só a
       `marketing@`: a lista anterior tinha 2 e-mails (a Letícia e o e-mail de equipe do Luiz), que perderam o
       superadmin; tem de ser regravada com os três antes da próxima subida. (2) Ele subiu a `7e9de25` uma segunda vez
       e não refez o passo da memória: limites voltaram ao do yaml.
187. **20/11 (~14:50 UTC): junção `painel/enquete-reset` com imagens prontas (`sha-2b645e9`).** `imagens-vps` run
     44751955524 verde. CI run 44751944846: audit, tipos, lint, shared e e2e do login só com e-mail verdes; testes
     da API com 1 falha, o A9 de `seguranca-autorizacao.test.ts`. A falha já existia na `disparo-sem-codigo`, porque
     o `0856897e` tirou o código ao enviar e não acertou esse teste. Acertado no `280a1d75` (só teste: o link de fora
     segue só do admin). Aqui: segurança 25/25 e web 3.001/3.001; e2e de enquete, mensagens, reset, formulário,
     login, jornada e erros rodando (porta 3560). Roteiro novo: `crystal-em-casa/publicar-enquete-reset.md`, com a
     lista inteira de superadmin, backup, `app-subir sha-2b645e9`, passo da memória e as duas voltas.
188. **20/11 (~15:00 UTC): `sha-2b645e9` PODE SUBIR.** E2e aqui (porta 3560): enquete, enquete-painel, mensagens,
     mensagens-onda4, onda6-reset, pos-compra, login-senha, journey e errors com 42 passaram e 1 pulado, sem falha.
     Passo a passo mandado ao dono (roteiro `crystal-em-casa/publicar-enquete-reset.md`). O CI completo da
     `280a1d75` segue rodando no GitHub.
189. **26/11: "muita gente sendo desligada automaticamente" e "todos os lotes 100% liberados".**
     - **Causa:** desde 15/10, `subscription_canceled` da Assiny (cancelar a renovação da assinatura ANUAL, sem
       reembolso) virava bloqueio em `crystal_compras` e, pelo n8n, `/webhooks/reembolso` desligava a conta no app.
       Atingidos: 166 clientes da base antiga com assinatura válida lá e sem reembolso (115 nos últimos 30 dias;
       anual R$ 297 checkouts 01/02/03 e recuperação R$ 247).
     - **Feito no Supabase (SQL autorizado):** (1) `app_compra_evento` novo (`supabase/app_compras_cancelamento.sql`):
       cancelamento só registra (`acao` 'cancelamento', nunca 'repetido'; o n8n cai na saída "nada" e só responde à
       Assiny); reembolso e chargeback seguem bloqueando. (2) 166 compras desbloqueadas (`bloqueado_em` null; login
       `liberado = true` em 166/166). (3) Lotes: 9.357 clientes marcados `is_in_rollout = true` (+ `app_liberado_em`),
       11.149 de 11.149; só o painel e duas métricas leem isso; o login não olha lote desde 11/10. (4) Teste numa
       transação desfeita: cancelamento → `cancelamento` duas vezes; reembolso da mesma compra → `bloqueado`.
     - **Falta (dono, na VPS):** religar as contas que o app já desligou: `crystal-em-casa/religar-cancelamentos.md`
       (contar; `update` só para desligados por `refund`/`preblock` cujo evento foi cancelamento e sem reembolso;
       contar de novo).
     - **Pendência:** cortar o acesso no fim do período pago de quem cancelou; hoje fica com acesso.
     - **Base antiga parada:** `leticia_crystal_subscriptions` sem atualização desde 12/10 e `active_accesses` desde
       16/10 (a agência saiu em 09/10). Hoje não vence ninguém nos próximos 14 dias, mas a base não acompanha mais
       renovação nem cancelamento.
190. **26–27/11: corte no fim do período pago ("desde que não tenha renovado") e o caso do Combo da Black.**
     - **Fim do período pago** (`supabase/app_compras_fim_periodo.sql`, aplicado):
       - coluna `crystal_compras.acesso_ate`;
       - função `app_compras_fim_periodo` (a maior entre a última liberação + período, `liberado_em` + período e,
         na base antiga, `end_date`/`next_billing_date`/`start_date` + 1 ano/cadastro + 1 ano; MENSAL = 1 mês, resto
         1 ano);
       - `app_compra_evento`: cancelamento grava `canceled` + `acesso_ate`, e a renovação zera;
       - `app_verificar_login_email`: entra até `acesso_ate` e depois responde `liberado = false`.
       - Preenchido nas 166: de 24/02/2027 a 06/10/2027, nenhum vence nos próximos 30 dias.
       - Depende do "Portão de lotes" LIGADO no painel.
     - **Combo da Black (cliente do suporte, 27/11):**
       - comprou a assinatura "Botão Dourado" em 18/10 e o Combo em 19/11;
       - em 24/11 o reembolso do Botão Dourado casou pela assinatura com a linha única do e-mail, que já era a do
         Combo, e bloqueou o Combo.
       - Corrigido: linha `active` de novo (login `liberado = true`).
       - Regra nova: a assinatura só casa quando a compra atual da linha foi liberada por ela mesma. Vale para
         reembolso e para cancelamento.
       - Foi o único caso nesse padrão.
       - Falta religar a conta no app (passo 4 de `crystal-em-casa/religar-cancelamentos.md`). E-mail fora do
         repositório.
     - **Testes numa transação desfeita**, todos como esperado:
       - cancelado dentro do prazo → liberado; vencido → bloqueado; renovou → liberado, sem fim;
       - reembolso da assinatura antiga depois do combo → `outra_compra`, liberado;
       - reembolso de uma renovação → bloqueado.
191. **28/11 (~13:30 UTC): verificação geral das integrações (pedido do dono: "parecem instáveis").** Só leitura.
     - **Serviços públicos (3 tentativas cada):** app, API (`/healthz`, `/auth/modo`), atendimento, webhook e editor
       do n8n, site e Stape com 200, de 0,2 a 1,0 s. `painel.` com 403 (esperado: restrito por IP). DNS certo: VPS
       `177.7.61.136`, Stape `35.199.71.234`, site no Cloudflare, `mail.` na AZAN.
     - **Supabase (24 h):** 8.787 chamadas na API e nenhum 4xx/5xx em nenhuma hora. App → Supabase ok (memória, login,
       silêncio do WhatsApp, base). Advisors de saúde: nada.
     - **Compras (Assiny → n8n → Supabase):** chegando. 28/11: 19 liberações (última 12:40 UTC) e 7 cancelamentos, já
       como `cancelamento`, sem bloquear. 27/11: 27 liberações, 6 reembolsos, 5 cancelamentos. "Ignorado" só o
       Pacote de Imagens (17 em 21 dias), que é o esperado: vai para `/webhooks/imagens`.
     - **Formulário depois da compra:** ligado e rodando (`app_compras_recentes` 144 vezes em 24 h, a cada 10 min).
     - **Versão no ar:** o web tem /reset novo e formulário, mas NÃO tem Enquetes: segue a `sha-7e9de25`. A
       `sha-2b645e9` (item 188) não subiu.
     - **Resto da agência ainda rodando no Supabase:** cron 3, 4 e 5 chamam a cada minuto as funções
       `crystal_assiny/guru/paypal_webhook_processor` (4.315 chamadas por dia, todas 200); `cron.job_run_details` com
       371 MB; 2 `statement timeout` por dia às 06:12 e 18:12 UTC (o arquivamento da agência, cron 6). Não afetam o
       app. Desligar 3, 4 e 5 segue esperando o "pode" do dono (revisão de 16/11).
     - **Fornecedores:** Supabase, Resend e GitHub sem incidente; Cloudflare com degradação parcial declarada.
     - **Não deu para ver:** execuções do n8n (o conector pediu login de novo), por dentro da VPS (reinícios, memória,
       logs), entrega de e-mail no Resend, OpenRouter. Comandos de leitura mandados ao dono para a VPS.
     - **Observação:** esta sessão do Claude reiniciou várias vezes e os conectores caíram no meio; isso é do
       ambiente do Claude, não da Crystal.
192. **28/11 (~14:10 UTC): rotinas da agência desligadas ("pode desligar as três") e n8n conferido.**
     - **Cron 3, 4 e 5 do Supabase** (`crystal_assiny/guru/paypal_webhook_processor`, a cada minuto) com
       `cron.alter_job(…, active := false)`. Última rodada às 14:09:00 UTC; às 14:10 já não rodaram. Volta:
       `select cron.alter_job(3, active := true);` (e 4, 5). As funções em si continuam lá. Os outros 6 cron seguem
       ativos (contadores semanais, arquivamento, estatísticas).
     - **n8n (conector reconectado pelo dono):** um fluxo só, ativo, "Crystal · compra e reembolso da Assiny". **O que
       está no ar é a versão de 14/10**, não a do repositório (`n8n/compra-assiny.json`, de 24/10, com "Conferir e
       enxugar" e o nó "Destino"): webhook sem credencial (só o caminho secreto), três IFs em paralelo.
       - "Bloqueou?" = `acao` igual a `bloqueado`, exato. Então `cancelamento` e `repetido` NÃO chamam
         `/webhooks/reembolso` nessa versão: a regra de 26/11 está segura no fluxo no ar.
       - O e-mail de boas-vindas ainda diz "na entrada, você recebe um código neste mesmo e-mail": texto de antes do
         login com senha (15/11). Proposto ao dono trocar.
       - O conector não mostra o histórico de execuções: falha de execução só pelo painel do n8n (Executions).
193. **28/11: texto novo do e-mail de boas-vindas (login com senha).** O dono pediu o texto. Entregue no chat a
     expressão pronta para o nó "E-mail de boas-vindas (Resend)" do fluxo NO AR (versão de 14/10, que lê de
     `$('Assiny')`): passo a passo com "Primeiro acesso: criar senha" (o rótulo do botão no app), código no e-mail,
     criar a senha, aviso do spam. O mesmo texto entrou no `crystal-em-casa/n8n/compra-assiny.json` (versão de 24/10,
     que lê de "Conferir e enxugar"), para não voltar o texto antigo quando ela for publicada. Quem cola no n8n é o
     dono; o Claude não edita o fluxo.
194. **28/11 (~21:15 UTC): VPS vista pelo conector da Hostinger (só leitura) — DISCO EM 92,6 %.**
     - VM `srv2006998` (KVM 4, 4 vCPU, 16 GB, 200 GB), estado `running`.
     - **CPU:** 5 a 8 % o dia todo; pico de ~15 % uma vez por dia, no backup das 03:30. **Memória:** 3,6 GB de 16 GB,
       estável. Nenhum sinal de sufoco na máquina.
     - **Disco: 198,8 GB de 214,7 GB (92,6 %), 16 GB livres.** Cresceu 3,1 a 3,6 GB a cada backup da madrugada em
       25, 26 e 27/11 (88,2 % → 93,3 %); em 28/11 o backup apagou mais do que gravou (−1,8 GB). Entre backups cresce
       ~0,4 GB por dia. O dump do `crystal_web_chat` sozinho tem 3,6 GB e a VPS guarda 14 dias (154 arquivos em 20/11).
       **Se o disco encher, o Postgres para e cai tudo** (app, n8n, Chatwoot). É o risco real de instabilidade.
     - **Uptime de 43 dias** (desde 16/10): o "System restart required" continua pendente.
     - Pedido ao dono (só leitura): `df -h /`, `du -sh /root/crystal/backups`, `docker system df`, para decidir onde
       liberar espaço (imagens antigas do Docker e retenção local dos backups, já que há cópia no R2).
195. **01/12: compra pelo PayPal liberada à mão (pedido do suporte).** Cliente de fora do Brasil (telefone da Suíça),
     e-mail `j***@gmail.com`. Não existia na base antiga, nas compras nem pelo telefone. Liberado com
     `app_aluno_corrigir_cadastro('liberar_manual', …)` → `liberado`; nota na oferta ("Compra pelo PayPal, liberada à
     mão em 01/12/2026 a pedido da equipe"); login `liberado = true`. Nome gravado: só o primeiro nome tirado do
     e-mail, porque o suporte não mandou o nome; dá para corrigir na ficha. Sem referência de transação, então um
     reembolso no PayPal NÃO corta sozinho: é à mão. O PayPal não passa pelo nosso n8n (só a Assiny).
196. **01–02/12: áudio do dono sobre o plano "Crystal em Espanhol" (plano de outra sessão, de 30/11).**
     - O dono mandou um áudio de 30 s e o link do artefato do plano (não registrar o link aqui: o repositório é
       público e o artefato abre para quem tem o link).
     - **Áudio (transcrito aqui com faster-whisper, modelo small):** a ideia é que, ao entrar no app e fazer o login, a
       pessoa escolha o idioma que fala e, em seguida, o país onde mora; assim o app sabe como falar com ela. "É a
       maneira mais coerente."
     - **O plano de 30/11 diz outra coisa:** o país vem sozinho da compra (já no ar desde 30/11), o idioma das telas
       sai do país e do idioma do celular, e a escolha manual fica só em "Idioma" no perfil.
     - **Avaliação entregue:** a ideia é boa e mais segura que adivinhar (só 12 % da base tem país; brasileiro morando
       fora; quem compra de um país e mora em outro). Proposta: pergunta em 2 toques no primeiro acesso, já vindo
       marcada com o palpite (país da compra, idioma do celular); só para conta nova e só com o interruptor ligado,
       para o cliente brasileiro de hoje não ver nada novo; tela de login e e-mail do código seguem o idioma do
       celular, porque vêm antes da escolha; "Outro país" cai na ficha neutra.
     - **Não mexi no artefato nem no plano:** as 25 tarefas vivem na outra sessão; mudar só a página daqui deixaria a
       página diferente do plano. Aguardando o dono dizer se atualizo a página ou se ele leva o ajuste à outra sessão.
197. **02/12: o dono quer a "Crystal em Espanhol" FEITA NO APP, nesta sessão, "de acordo com o PRD e com o áudio".**
     - **O PRD não está ao alcance daqui.** O plano de 30/11 (25 tarefas, 6 fases) foi escrito na conversa
       "[APP][CRYSTAL]" de 30/11, que roda no computador do dono. Nenhuma branch do `crystal-web-chat` nem deste
       repositório tem o PRD (última branch nova do app: 22/11). Daqui não dá para mandar mensagem àquela conversa
       (ela não aparece como alcançável) nem ler pasta do computador (nenhuma pasta compartilhada).
     - **Pedido ao dono:** anexar o arquivo do PRD e a lista de tarefas nesta conversa, ou pedir à outra conversa que
       suba os dois para a branch `docs/prd-espanhol` do `crystal-web-chat`. E não executar as mesmas tarefas lá.
     - **Fase 0 pronta:** a base do plano ("juntar Enquetes, envio sem código e silêncio") é a `painel/enquete-reset`
       `280a1d75`. Criada a branch de trabalho **`painel/espanhol`** a partir dela (push feito).
     - **Ajuste do áudio a aplicar na fase "País e idioma":** depois do login, conta nova escolhe o idioma e depois o
       país; vem marcado com o palpite (país da compra, idioma do celular); só com o interruptor ligado; cliente de
       hoje não vê tela nova. Decisões do dono ainda abertas no plano: quem lê como nativo, avisar a Letícia (o bloco
       do espanhol entra na Crystal sem tocar no texto dela), checkout e disparos em espanhol.
     - **Regras que seguem valendo:** nada é publicado sem o dono pedir; `apps/crystal` (a alma) só muda com o que o
       PRD prevê e o dono autorizar.
     - **Contêiner:** os worktrees antigos (`cw-*`) se perderam nos reinícios; o app foi clonado de novo em
       `/home/user/crystal-web-chat`.
198. **02/12: FEITO no app o primeiro acesso com idioma e país. Versão `sha-3ba0577`, branch `painel/espanhol`.**
     - **Pedido do dono (02/12):** "aos que já estão segue como está em português e aos que não estão precisa ter isso
       no primeiro acesso". Do áudio: depois do login, a pessoa escolhe o idioma que fala e, em seguida, o país onde
       mora.
     - **O que entrou (6 commits sobre a `280a1d75`, que é a `sha-2b645e9`):**
       - migração aditiva `yip1_01_idioma_pais`: `users.idioma` (`pt`/`es`), `users.pais` (ISO de duas letras; `ZZ` =
         outro país), `idioma_pais_pedido_em`, `idioma_pais_em`. As quatro ficam fora do `UserRecord`;
       - chave `op_idioma_pais` em Configurações › Produto, três posições: Desligado (como sobe), Teste (só a equipe
         vê, uma vez por conta) e Ligado (pede LIGAR e o código);
       - API: `GET /me` devolve `idioma_pais_pendente`; `GET` e `PUT /me/idioma-pais` (404 com a chave desligada;
         30 pedidos por conta a cada 10 minutos);
       - web: `components/primeiro-acesso/EscolhaIdiomaPais.tsx`, antes do início e do tutorial. Primeira parte nos
         dois idiomas; segunda no idioma escolhido. 19 países em destaque (os 15 do plano + BR, PT, ES, US), o resto
         pelo nome que o aparelho sabe, e "Outro país";
       - o país da compra vem marcado quando o Supabase sabe (`app_cliente_local`, só leitura, feita pela outra
         sessão em 30/11). O idioma do celular NÃO marca país (ajuste da revisão: celular em inglês marcaria EUA);
       - a cópia dos dados da LGPD (`/me/export`) passou a trazer idioma e país.
     - **Quem é "primeiro acesso":** cliente que o app nunca viu (`last_seen_at` vazio) e que não viu o tutorial, no
       momento do primeiro `/me` com a chave Ligada. Aí a conta ganha `idioma_pais_pedido_em` e a tela aparece até a
       resposta. Quem já tinha aberto o app nunca ganha o pedido. Quem ganhou o pedido e passou do tutorial com a
       chave desligada não é perguntado quando ela religa.
     - **O que NÃO entrou (fases seguintes do plano, dependem do PRD):** telas em espanhol (~460 textos), a Crystal
       respondendo em espanhol (mexe em `apps/crystal`, só com autorização), fichas por país, "Idioma" no perfil para
       trocar depois, idioma e país na ficha do cliente no painel (hoje só por consulta na VPS, no roteiro).
     - **Conferido aqui:** lint; tipos dos 4 pacotes; 501 testes do pacote comum; 2.814 da API; 3.011 do web; 6 testes num Postgres 16 de verdade (migração num banco vazio, checks, pedido condicional com duas
       chamadas juntas, a volta); e2e no Chromium a 390 px com axe (`e2e/idioma-pais.spec.ts`, mais pos-compra,
       onboarding e journey): verdes. Revisão independente do código: 9 achados, 7 corrigidos no `3ba0577`; ficaram
       para depois a ficha no painel e a conferência da roda de países num iPhone de verdade.
     - **GitHub (run 46933492571 do CI, 46933926030 do `imagens-vps`), fechado em 02/12 às 18:57 UTC:**
       - as três imagens `sha-3ba0577` publicadas; `gate`, `audit` e o e2e do login só com e-mail verdes;
       - e2e completo (1 h 28): **493 passaram, 18 falharam, 58 pulados**. Na base (`280a1d7`, run 44755879022) eram
         490, 18 e 58. As 18 falhas são as mesmas, uma a uma: 14 de `mensagens-midia.spec.ts` (Chromium, iPhone 15 e
         Android) e 4 de `mobile-audit.spec.ts`. Nenhuma falha nova; os 3 a mais são os do `idioma-pais.spec.ts`;
       - **correção de uma conta minha:** às 18:05 escrevi "10 falhas na base". Eram 18: a lista que li estava
         cortada. O resultado não muda (as mesmas nos dois lados);
       - **o `idioma-pais.spec.ts` rodou só no Chromium.** O WebKit do CI roda uma lista fixa de arquivos
         (`SPECS_DO_WEBKIT`) e ele não está nela. As telas vizinhas no WebKit (`onda6-iphone`, `mobile-audit`)
         passaram com a tela de início já alterada. A conferência no Safari fica para o iPhone, no modo Teste.
     - **Roteiro:** `crystal-em-casa/publicar-idioma-pais.md`. **Substitui o `publicar-enquete-reset.md`**: esta versão
       já traz as Enquetes de volta. Volta: chave em Desligado (só a tela) ou `sha-7e9de25` (a versão inteira).
     - **PRD:** continua fora do alcance (item 197). Esta parte foi feita pelo áudio, pela página do plano e pelo
       pedido de 02/12. Para as fases seguintes, o dono precisa anexar o PRD ou pedir à outra conversa que suba para a
       branch `docs/prd-espanhol`. A outra conversa não deve refazer esta parte: avisar que está na `painel/espanhol`.
     - **Ferramentas neste contêiner:** o Playwright do app (1.62.1) pede o Chromium 1234; o que existe é o 1243.
       Atalho: links `chromium-1234` e `chromium_headless_shell-1234` em `<scratchpad>/pw-browsers` apontando para
       `/opt/pw-browsers/*-1243`, e `UX_SCRATCH=<scratchpad>` no `gate.sh`. Postgres 16 local:
       `/usr/lib/postgresql/16/bin`, rodando como o usuário `postgres` numa pasta em `/var/tmp`.
199. **02/12 (noite): o dono perguntou se todas as falhas vistas foram corrigidas. Resposta: não, todas não.**
     - **Revisão da tela de idioma e país (correção da conta do item 198):** foram 13 pontos (9 confirmados e 4
       suspeitas), não 9. Corrigidos 10. Abertos 3:
       - idioma e país não aparecem na ficha do cliente no painel;
       - a roda de países do iPhone (iOS 14–15) só dá para conferir no aparelho, no modo Teste;
       - conta criada antes de 15/10 que nunca viu o tutorial e não voltou conta como primeiro acesso (o roteiro tem a
         consulta que diz quantas são; sem correção no código).
     - **As 18 falhas antigas do e2e do GitHub continuam.** Não são desta versão (iguais na `280a1d7`). Pelo log do run
       46933492571:
       - 14 de `mensagens-midia.spec.ts`: a API recusa o arquivo de teste (415 "não é OPUS, M4A nem MP3"; 400 "não é
         MP4") e, por consequência, a bolha não aparece; há também um 429 no meio. **Causa não investigada:** pode ser
         o ambiente do GitHub (arquivo de teste ou ferramenta de leitura de mídia) ou defeito de verdade no envio de
         áudio e vídeo pelo painel. Conferir primeiro se o envio de áudio e vídeo funciona em produção;
       - 4 de `mobile-audit.spec.ts`: `/equipe/mensagens` a 360 px com conteúdo fora da tela (admin, suporte e
         técnico) e o rótulo "Conversa" a 375 px com letra grande. Layout, já estava na lista de pendências.
     - **Correções antigas que dependem de comando na VPS e seguem sem confirmação:** religar as contas desligadas por
       cancelamento e o cliente do Combo da Black (`religar-cancelamentos.md`); os três e-mails de superadmin e o
       passo da memória (entram na subida da `sha-3ba0577`); disco em 92,6%.
     - **GitHub:** o limite de chamadas da API por hora estourou nesta sessão às ~19:40 UTC; esperar antes de novas
       consultas.
200. **02/12 (noite): suporte pediu acesso para o cliente Georgei, que comprou com o e-mail digitado errado.**
     - **Situação:** compra de hoje (19:37 UTC, anual R$ 297, ativa) gravada em `crystal_compras` com o e-mail errado
       (`g***@hotmail.com`). O e-mail certo não existia em lugar nenhum. O painel não deixou trocar ("e-mail não
       existe"): o cliente ainda não tem conta no app, porque nunca entrou.
     - **Feito (Supabase):** `app_aluno_trocar_email(<id da compra>, <e-mail certo>)` → `trocado`, origem `compra`.
       Conferido: o login pelo e-mail certo responde `liberado = true`; o errado não acha mais nada.
     - **Por que trocar e não criar "Liberação manual":** fica uma compra só, com a transação da Assiny. Uma linha
       manual à parte deixaria o e-mail errado com acesso e a manual sem transação.
     - **Pendente do suporte:** corrigir o e-mail também na Assiny. Reembolso e renovação chegam com o e-mail que está
       lá; com o errado, um reembolso não bloquearia este acesso.
     - **Melhoria a propor:** o painel trocar o e-mail da compra de quem ainda não entrou no app.
201. **02/12 (noite): o dono pediu "corrija as 3 que ficaram e as 18 falhas antigas". Versão nova: `sha-0b9a409`.**
     - **Branch `painel/espanhol`:** `3c40a4c` (as correções) + `0b9a409` (um teste que fixava a conta antiga do rótulo
       "Conversa"). Sem migração nova. **Substitui a `sha-3ba0577`**; se ela já subiu, esta sobe por cima.
     - **As 3 que ficaram da revisão:**
       1. **Ficha do cliente:** `GET /staff/alunos/:id` devolve `idioma`, `pais`, `idioma_pais_em` e
          `idioma_pais_pedido_em`; a aba Resumo mostra "Espanhol · México (escolhido em …)" ou "Ainda não escolheu (a
          tela aparece desde …)". Nada aparece para quem nunca foi perguntado.
       2. **Contas antigas:** `IDIOMA_PAIS_CONTA_DESDE` = 15/10/2026. Conta criada antes nunca é primeiro acesso (no
          `/me` e no UPDATE condicional). Saiu do roteiro a consulta "antes de ligar".
       3. **Roda de países do iPhone antigo:** no envio e ao sair da lista, vale o valor que a lista mostra (não só o
          estado do React). O e2e da tela passou a rodar também no projeto `iphone15` (WebKit), com contas próprias.
          **Continua valendo olhar uma vez num iPhone de verdade**: simulação não é aparelho.
     - **As 18 falhas antigas do e2e do GitHub:**
       - **14 de `mensagens-midia.spec.ts`: causa achada.** O job `e2e` do CI não instalava o `ffmpeg` (o `gate` e a
         imagem de produção instalam). Sem `ffprobe`, a API responde 415 a todo áudio e 400 a todo vídeo. **Não era
         defeito do app.** Correção: passo "Install ffmpeg" no job `e2e` de `.github/workflows/ci.yml`. Aqui, com
         `ffmpeg`, o arquivo inteiro passa no Chromium, no Android e no iPhone 15 (WebKit).
       - **4 de `mobile-audit.spec.ts`: layout, corrigidas.**
         - `/equipe/mensagens` a 360 px (admin, suporte e técnico): o `fieldset` de "O que enviar" não encolhia
           (largura mínima do conteúdo) e o controle passava 8 px da tela. Agora `min-w-0` no `fieldset` e nos
           rótulos, sem `flex-wrap`, e o texto quebra em duas linhas. Conferido a 360 px com letra até 12% mais larga.
         - início, "Conversa" travado, 375 px com letra Grande: 1,6 px da curva (mínimo 2). A conta do tamanho passou
           de `86px + 60px × escala` para `56px + 90px × escala` (igual com a letra normal).
         - **Estas 4 passavam aqui antes da correção** (o Chromium daqui é o 1243; o do CI, o 1234). A prova de
           verdade é o CI.
     - **Conferido aqui:** lint; tipos; 501 + 2.816 + 3.016 testes; 6 no Postgres 16 de verdade; e2e de idioma no
       Chromium e no iPhone 15; mídia no Chromium, Android e iPhone 15; os 4 de layout no Chromium.
     - **GitHub:** imagens `imagens-vps` run 46977637989; CI run 46977621953 (o e2e completo leva cerca de 1 h 40).
       **Resultado do CI (fechado em 02/12 às 22:57 UTC): TUDO VERDE.** `gate`, `audit`, e2e do login só com e-mail
       e o e2e completo: **514 passaram, 0 falharam, 58 pulados** (1 h 13). Eram 493 e 18 na `sha-3ba0577`. Conferido
       no log: as 14 de `mensagens-midia` passam (Chromium, Android e iPhone 15), as 4 de `mobile-audit` passam
       (Chromium e WebKit) e o `idioma-pais.spec.ts` passa no Chromium e no iPhone 15. Nenhum teste instável.
       **É o primeiro CI inteiro verde desde 12/11.** A `sha-0b9a409` PODE SUBIR.
     - **Ferramentas:** WebKit local montado com `ux-harness/webkit-local.sh <worktree>` (baixou sem bloqueio);
       para rodar: `PLAYWRIGHT_BROWSERS_PATH=<scratchpad>/pw-browsers E2E_WEBKIT=1 … playwright test --project=iphone15`.
202. **03/12: o dono perguntou por que 58 testes do e2e do CI aparecem como pulados.** Contados no log do run
     46977621953 (os mesmos 58 de antes; pular é decisão escrita no próprio teste, não falha):
     - **43 rodam, só que em outro aparelho.** O mesmo arquivo roda em três aparelhos simulados (Chromium, iPhone 15 e
       Android) e cada teste é de um só: `mensagens-midia` 38, `enquete` 2, e 3 de `notificacao-abre-conversa` no
       iPhone 15 (usam um recurso que só o Chromium tem; rodam no Chromium e no Android).
     - **8 não são teste:** `capturas-*` só tiram fotos de tela quando alguém pede (`CAPTURAS_DIR`, `CAPTURAS_DOSSIES`).
     - **7 são testes de verdade que o CI nunca roda:**
       - 6 de `alma.spec.ts`: precisam da Crystal de verdade (`E2E_ALMA_REAL=1`), com chave do modelo e custo;
       - 1 de `mensagens-chatwoot.spec.ts`: só com `E2E_CHAT_TRANSPORT=chatwoot`. **Produção roda nesse modo.**
     - **Proposta ao dono:** ligar o do Chatwoot no CI (o e2e já sobe um Chatwoot falso) e rodar os 6 da alma à mão
       antes de cada mudança na Crystal. Nada feito ainda.
203. **03/12: suporte perguntou por dois clientes que "não aparecem" no painel (Rafael e Hudson).** Nada mudado.
     - **Rafael** (`raf***@gmail.com`): compra de 29/11 ("CRYSTAL - Recuperação", R$ 297, ativa) em `crystal_compras`;
       login pelo e-mail responde `liberado = true`. Não aparece em Clientes porque nunca entrou no app (a conta
       nasce no primeiro login) e não aparece na Base porque a busca do painel não lê `crystal_compras`.
     - **Hudson** (`hud***@gmail.com`): cliente da base antiga desde 07/07, assinatura anual ativa até 07/08/2027;
       `liberado = true`. Aparece só na Base pelo mesmo motivo: nunca entrou no app. "Pegar código de acesso" fica
       na ficha, e ficha só existe depois do primeiro login.
     - **Caminho dos dois:** no app, "Primeiro acesso: criar senha" com o e-mail da compra; o código chega nesse
       e-mail. Se não chegar, conferir se o e-mail cadastrado é o que o cliente usa (o do Hudson tem uma letra a
       mais em relação ao nome: pode ser erro de digitação). Com o e-mail certo, a troca é
       `app_aluno_trocar_email(<id>, <e-mail>)`, como no item 200.
     - **Melhoria que resolve os dois casos (e o do item 200):** a busca do painel ler também `crystal_compras`, e o
       suporte poder gerar o código de acesso e trocar o e-mail de quem ainda não entrou no app. Proposta, não feita.
204. **03/12 (19:14 UTC): o dono foi subir a `sha-0b9a409` e o DISCO DA VPS ENCHEU. A subida NÃO aconteceu.**
     - **O que a saída mostra:** o `backup` gravou os bancos (`crystal_web_chat` 3,7 GB, `crystal_agente` 442 MB) e, ao
       cifrar a cópia do `crystal_web_chat` para o R2, o `age` parou com "no space left on device". Esse arquivo ficou
       só na VPS; os outros três subiram. Em seguida o `app-subir sha-0b9a409` parou em "não baixou …-api:sha-0b9a409".
     - **Causa da segunda falha:** disco cheio, não o GitHub. As imagens existem (run 46977637989). O script esconde
       o erro do `docker pull` e sugere `app-ghcr`, que não é o caso.
     - **Nada mudou no app:** o `app-subir` para antes de trocar qualquer serviço. Segue no ar a versão de antes.
     - **Por que encheu:** 14 dias de `crystal_web_chat-*.sql.gz` na VPS (cerca de 3,6 GB cada, uns 50 GB) e o envio ao
       R2 ainda faz uma cópia cifrada inteira em disco (`.envio.*`) antes de mandar. O disco já estava em 92,6% em
       28/11 (itens 195 e 198). O passo `df -h /` do roteiro não foi rodado antes do backup.
     - **Orientação dada (o dono roda):** ver `df -h /`; listar e apagar os `crystal_web_chat-*.sql.gz` locais com mais
       de 3 dias (ficam os mais novos e a cópia do R2, que tem trava de 30 dias); conferir `df` de novo; rodar o
       `backup` outra vez (para o de hoje subir ao R2); só então `app-subir sha-0b9a409`, passo da memória e conferir.
     - **A corrigir no `bootstrap-vps.sh` (proposta, não feita):** guardar na VPS só 3 dias do dump grande; cifrar e
       enviar ao R2 sem cópia inteira em disco; o `app-subir` mostrar o erro real do `docker pull` e conferir o
       espaço antes de começar; o `backup` avisar quando o espaço livre for menor que o tamanho do último dump.
     - **Risco enquanto estiver cheio:** o Postgres do app grava no mesmo disco; sem espaço, mensagens e logins
       podem falhar. Liberar espaço é a prioridade, antes de qualquer subida.
205. **03/12 (19:28 UTC): disco liberado e backup completo; o `app-subir sha-0b9a409` AINDA para em "não baixou".**
     - **Feito pelo dono:** apagou os `crystal_web_chat-*.sql.gz` com mais de 3 dias. Disco: de 193 GB usados (530 MB
       livres, 100%) para 146 GB usados (**48 GB livres, 76%**). `/auth/modo` respondeu certo. O `backup` rodou de
       novo e fechou completo, com os quatro arquivos no R2 (inclusive o `crystal_web_chat` de 3,7 GB).
     - **Correção do meu diagnóstico do item 204:** eu disse que o "não baixou" era o disco cheio. Com 48 GB livres o
       erro continua, então a causa é outra (ou havia as duas).
     - **Conferido daqui:** a imagem existe. O log do `imagens-vps` (run 46977637989, job "imagem api") mostra
       `pushing manifest for ghcr.io/lfcrystal766/crystal-web-chat-api:sha-0b9a409@sha256:1547e11a…` concluído.
     - **Falta o erro de verdade:** o `app-subir` roda `docker pull -q … >/dev/null 2>&1` e esconde a mensagem. Pedido
       ao dono: rodar `docker pull ghcr.io/lfcrystal766/crystal-web-chat-api:sha-0b9a409` e colar a saída.
     - **Hipótese mais provável:** a credencial do `ghcr.io` na VPS venceu (o último pull que funcionou foi em 20/11).
       Se a saída disser `unauthorized` ou `denied`: `bash bootstrap-vps.sh app-ghcr`, com um token do GitHub com
       `read:packages`, colado só no terminal (nunca no chat). Outra hipótese: o Docker ficou em mau estado depois do
       disco cheio; aí a mensagem será outra e decide o próximo passo.
     - **O app segue na versão anterior** (o `app-subir` para antes de trocar qualquer serviço).
206. **03/12: causa do "não baixou" confirmada.** `docker pull …-api:sha-0b9a409` na VPS respondeu
     `Error response from daemon: error from registry: denied`. A credencial do `ghcr.io` guardada na VPS não vale
     mais (token vencido ou revogado). Não é o disco nem o Docker.
     - **Conserto (o dono roda):** gerar no GitHub um token clássico só com `read:packages`, com a conta dona das
       imagens; `bash bootstrap-vps.sh app-ghcr` (Enter no usuário, colar o token no terminal); repetir o
       `docker pull` para conferir; depois `app-subir sha-0b9a409`, passo da memória e conferência.
     - **Segredo:** o token nunca vem para o chat nem para o repositório. Guardar no Bitwarden com a data de validade.
     - **A corrigir no `bootstrap-vps.sh` (junto com o item 204):** o `app-subir` mostrar a mensagem do registro.
     - **Depois (03/12, mais tarde):** o dono mandou de novo o `docker pull` com `denied`, sem dizer se o `app-ghcr`
       rodou nem o que ele respondeu. Perguntado. Se rodou e o login deu ok, as causas prováveis são: token do tipo
       novo (`github_pat_…`, "fine-grained"), que o `ghcr.io` não aceita (tem de ser clássico, `ghp_…`); token sem
       `read:packages`; ou token gerado em outra conta do GitHub, sem acesso às imagens. Teste que separa credencial
       de imagem: `docker pull ghcr.io/lfcrystal766/crystal-web-chat-api:sha-7e9de25` (a que está no ar).
207. **04/12: suporte pediu "libera a Crystal para esse" (`pep***@gmail.com`), só com o e-mail.**
     - **Antes:** o e-mail não existia em `crystal_compras` nem na base antiga, e não achei e-mail parecido.
     - **Feito (Supabase):** `app_aluno_corrigir_cadastro('liberar_manual', null, {email, nome})` → `liberado`. Uma
       linha "Liberação manual", ativa; o login pelo e-mail responde `liberado = true`. A primeira chamada caiu em
       "Bad Gateway" do conector; conferi que nada tinha sido gravado antes de repetir (uma linha só).
     - **Nome:** a função exige um nome e o pedido não trouxe. Gravei o provisório "Cliente". Trocar quando o suporte
       mandar o nome (`corrigir`, com o id da linha).
     - **Sem transação ligada:** como não há compra registrada neste e-mail, um reembolso feito em outro e-mail não
       corta este acesso. Se ele comprou com outro e-mail, vale juntar (avisado ao dono).
     - **Como entra:** no app, "Primeiro acesso: criar senha" com este e-mail.
208. **04/12 (~12:45 UTC): revisão geral das integrações, a pedido do dono ("veja o que está sem integração").**
     - **Como foi feita:** daqui, só leitura: endereços públicos, Supabase (dados, rotinas, registros das últimas
       24 h, avisos de segurança), n8n (lista de fluxos), DNS e GitHub. **Sem acesso:** a VPS (o conector da Hostinger
       pediu login de novo), o histórico de execuções do n8n e a tela Integrações do painel.
     - **Funcionando (conferido):**
       - endereços: `app.`, `api.` (`/auth/modo` certo), `atendimento.`, `editor.`, site e `server.` respondem;
         `painel.` responde 403, que é o esperado (só IPs liberados);
       - Assiny → n8n → Supabase: 63 eventos em 24 h, último `approved_purchase` às 11:48 UTC; 39 compras em 03/12 e
         9 em 04/12 até a hora da conferência; em 7 dias, 242 liberações, 44 bloqueios e 79 cancelamentos;
       - app ↔ Supabase em 24 h, tudo com resposta 200 e nenhum erro: login (929), memória lida (1.450) e gravada
         (906), formulário depois da compra (144, a cada 10 min), silêncio do WhatsApp (459), histórico do WhatsApp
         (36). `crystal_memoria_unica`: 380 clientes atualizados em 24 h;
       - base de conhecimento: a Crystal lê a base inteira a cada 10 min (`app_conhecimento_listar`, 144) e quase não
         busca por turno (39 buscas em 24 h). É o desenho do Motor 2.0 (`regras.ts`, camada A), não defeito;
       - país da compra: rotina de minuto em minuto sem falha; 92 de 130 compras de 3 dias com país; nada preso;
       - fim do período pago: 231 cancelados com data futura (a primeira em 24/02/2027), nenhum vencido;
       - e-mail: DKIM do Resend e SPF do `send.` no ar; NS no Cloudflare; `api.`/`app.` na VPS; `server.` no Stape.
     - **Com problema:**
       1. **VPS não baixa imagem do GitHub** (`denied`, itens 205–206). Sem isso não há subida. No ar segue a
          `sha-7e9de25`: **Enquetes fora do ar desde 20/11** e a `sha-0b9a409` parada.
       2. **PayPal não tem integração.** Em 24 h chegou 1 aviso à função antiga da agência
          (`crystal_paypal_webhook_ingest`); as rotinas que processavam estão desligadas desde 28/11 e a base antiga
          já não era atualizada desde meados de outubro. Compra pelo PayPal só vira acesso por liberação manual.
       3. **n8n no ar ainda é a versão de 14/10:** o webhook não confere assinatura (a versão de 24/10, com a
          conferência, nunca foi publicada) e o e-mail de boas-vindas tem o texto antigo.
       4. **Rotina antiga da agência falhando sempre:** job 6 do pg_cron (`leticia_crystal_archive_chat_histories`,
          2× por dia) estoura o tempo em todas as 60 últimas execuções (30 dias). Não afeta o app. A tabela de
          histórico do WhatsApp tem ~1,07 milhão de linhas; o banco, 5,9 GB. Proposta: desligar o job (como os 3, 4
          e 5) ou consertar, se a Crystal do WhatsApp ainda for ficar no ar. Não mexi.
       5. **Menores:** DMARC em `p=none`; avisos do Supabase (proteção contra senha vazada desligada; funções da
          agência sem `search_path` fixo; extensões no schema `public`); `cron.job_run_details` com 371 MB.
     - **A confirmar:** `crystal_memoria_ficha` tem 176 linhas, todas "apagado" (nenhuma ficha pronta;
       `app_ficha_andamento`: 0 de 10.998). A memória do WhatsApp chega por `app_historico_whatsapp`, que funciona;
       não sei se a ficha foi deixada de lado de propósito.
     - **Pedido ao dono para fechar o que não vejo:** foto da tela Painel › Integrações depois de tocar em conferir
       (Chatwoot, notificações, banco, Redis, ActiveDev, WhatsApp); na VPS, `df -h /` e
       `bash bootstrap-vps.sh backup-conferir`; no n8n, Executions filtrado por Error.
209. **04/12 (~13:00 UTC): o dono reconectou o conector da Hostinger; VPS conferida (só leitura).**
     - **Máquina:** `srv2006998`, KVM 4, ligada. CPU média 6,8% na semana (pico 26,5% no backup das 03h), sem
       estrangulamento. Memória 3,8 de 16 GB. 48,7 dias sem reiniciar (o aviso "System restart required" segue).
     - **Disco (medida da Hostinger, de 204,8 GB):** pico de 203,8 GB em 03/12 às 19h (99,5%); **162,9 GB agora
       (79,5%)** depois da limpeza do item 205.
     - **Backup desta madrugada rodou:** às 03h–04h de 04/12 o disco subiu 2,2 GB e saíram 5,2 GB pela rede (o envio
       ao R2). Nos outros dias da semana o padrão é o mesmo (cerca de 4,4 GB de saída às 04h).
     - **Achado: em 02/12 às 03h o disco subiu 26 GB de uma vez** (de 172 para 198 GB), e em 01/12 tinha caído 20 GB.
       É o desenho do backup "completo" semanal das fotos e anexos (um tar novo entra, o de 14 dias sai). Só que em
       02/12 saíram 7,2 GB pela rede no dia inteiro: **o arquivo grande parece não ter ido para o R2.** A confirmar
       na VPS: `ls -laSh /root/crystal/backups | head -15` e `bash bootstrap-vps.sh backup-conferir`.
     - **Vai encher de novo:** os dumps apagados eram os de mais de 3 dias; os que ficaram só saem com 14 dias. Até lá
       entram uns 4,2 GB por noite sem sair nada, mais o completo semanal (20 GB ou mais). Com 42 GB livres, **o
       disco enche de novo entre 10 e 13/12** se nada mudar. Paliativo: repetir o comando de limpeza do roteiro uma
       vez por semana. Conserto: mudar a guarda local no `bootstrap-vps.sh` (itens 204 e 206).
     - **O que o conector NÃO mostra:** os serviços (a VPS usa Swarm; a lista de projetos Docker veio vazia), os logs
       e a credencial do `ghcr.io`. O `denied` do item 206 continua dependendo do token novo, pelo terminal.
210. **04/12: saída da VPS (`ls` dos backups e `backup-conferir`) e a causa do disco: o backup grande NUNCA sai da VPS.**
     - **`/root/crystal/backups` tem 99 GB.** Dois completos das fotos e anexos (`crystal_uploads-…-completo`): 26 GB
       (02/12) e 22 GB (22/11). Oito dumps do banco do app de 3,7 GB (quatro só de 03/12: o das 03:30 e três manuais).
       Diferenciais de 2 a 3 GB de novembro.
     - **Causa confirmada no script** (`fora_enviar`, versão `97b5ad2` que roda na VPS): o envio ao R2 é um PUT só e o
       script **recusa arquivo acima de 4,9 GB** ("grande demais… Ficou só na VPS"). Antes disso ele ainda cifra o
       arquivo inteiro numa cópia temporária, que é o que estourou o disco.
     - **Efeito:** os completos semanais das fotos e anexos não vão para fora **pelo menos desde 08/11**. Métricas do
       mês (Hostinger): nos dias de completo (08/11, 15/11, 22/11, 02/12) o disco sobe de 11 a 26 GB e a saída de rede
       do dia fica em 5 a 9 GB. No R2 só há os diferenciais, que **não restauram nada sem o completo**. Hoje as fotos,
       áudios e vídeos enviados no app só existem no disco da VPS. Os bancos estão fora, completos, todo dia.
     - **Próximo a quebrar:** o dump do banco do app tem 3,7 GB e o limite é 4,9 GB. Quando passar, o backup do banco
       também para de sair, com a mesma mensagem que ninguém lê (o cron das 03:30 não avisa ninguém).
     - **Domingo 06/12 às 03:30 há completo novo** (26 GB, mais 26 GB de cópia temporária antes da recusa): com os
       ~44 GB livres de hoje menos três noites, o disco encheria de novo. **Mitigação passada ao dono (apagar o que
       sobra na VPS):** os dois dumps manuais de 03/12 (18:42 e 19:14), os dumps de 30/11 a 02/12 (estão no R2), e
       toda a cadeia antiga das fotos (`crystal_uploads-202611*` e o diferencial de 01/12), que o completo de 02/12
       substitui. Libera perto de 58 GB.
     - **Conserto a fazer no `bootstrap-vps.sh` (próximo trabalho, nada feito ainda):** enviar arquivo grande em
       partes de 4 GB (cifra em fluxo, uma parte em disco por vez); guardar na VPS 3 dias do dump grande e só o
       completo mais novo das fotos; conferir espaço antes de começar; `backup-conferir` mostrar o último completo de
       cada tipo no R2; `app-subir` mostrar o erro do `docker pull`; o cron avisar quando o backup fecha INCOMPLETO.
       **Atenção:** a VPS roda o script do commit `97b5ad2` (3.438 linhas); o do topo da branch é o da revisão de
       24/10 (4.582 linhas), nunca publicado. Decidir se o conserto sai como remendo sobre o `97b5ad2` ou junto com a
       publicação da versão de 24/10 (README › "Revisão de segurança de 24/10").
     - **O `backup-conferir` de hoje:** 600 objetos no R2; último de 04/12 03:38 (bancos e diferenciais). Confere com
       as métricas: 5,2 GB de saída às 04h.
211. **07/12: o mesmo pedido de liberação do item 207 chegou de novo (`pep***@gmail.com`).** Conferido, sem mudar
     nada: a linha "Liberação manual" de 04/12 segue ativa, sem bloqueio, e o login pelo e-mail responde
     `liberado = true`. Se o cliente não consegue entrar, a causa é outra (código que não chega, e-mail digitado
     diferente do que ele usa). Pedido ao dono: o que aparece na tela dele. O nome segue o provisório "Cliente".
212. **07/12: o dono foi subir a `sha-0b9a409` e mandou a saída dos dois primeiros passos. Os dois bloqueios seguem.**
     - **Disco em 96% (9,4 GB livres).** `/root/crystal/backups` com 130 GB: três completos das fotos (27 GB de 06/12,
       26 GB de 02/12, 22 GB de 22/11) e onze dumps do banco do app de 3,7 GB (30/11 a 07/12). A limpeza passada em
       04/12 (item 210) não foi feita, e o completo de domingo entrou como previsto.
     - **`docker pull` ainda `denied`.** O token novo do `ghcr.io` ainda não foi posto na VPS (`app-ghcr`).
     - **Limpeza passada agora** (listar, apagar, conferir): `crystal_uploads-202611*` e
       `crystal_uploads-2026120[1-5]T*` (o completo de 06/12 substitui tudo isso na VPS), e os dumps do banco do app de
       30/11 a 04/12 (`crystal_web_chat-2026113*` e `crystal_web_chat-2026120[1-4]T*`; os de 03/12 19:28 e 04/12 estão
       confirmados no R2, os manuais de 18:42 e 19:14 são repetidos). Ficam: o completo de 06/12, o diferencial de
       07/12 e os dumps de 05, 06 e 07/12. Deve liberar perto de 95 GB.
     - **Não sei se os envios de 06 e 07/12 ao R2 fecharam** (o disco estava quase cheio). A conferir com
       `backup-conferir` depois da limpeza; o passo de backup antes da subida refaz o envio dos bancos de qualquer jeito.
     - **Continua valendo o item 210:** nenhum completo das fotos chega ao R2 (limite de 5 GB); conserto do script
       ainda não feito, aguardando o dono escolher remendo ou versão de 24/10.
213. **07/12: "denied de novo" no `docker pull`, sem mais detalhe.** Passei ao dono um comando só de leitura que
     mostra, sem revelar o token: se há credencial do `ghcr.io` guardada no Docker da VPS, o usuário, o tipo do token
     (clássico `ghp_` ou fine-grained `github_pat_`), a conta a que ele pertence e as permissões que o GitHub lista
     (`X-OAuth-Scopes`). Leitura do resultado: sem credencial = o `app-ghcr` não gravou; 401 = token vencido ou
     colado errado; fine-grained = não serve para o `ghcr.io`; sem `read:packages` = gerar de novo com a caixa
     marcada; conta diferente de LFcrystal766 = gerar na conta dona das imagens.
214. **07/12: causa do `denied` achada, e UM TOKEN DO GITHUB VAZOU NO CHAT (trocar).**
     - **Saída do diagnóstico do item 213:** tipo do token `fine-grained` (`github_pat_…`, 93 caracteres), conta
       LFcrystal766, nenhuma permissão clássica listada. E o campo "usuário guardado" veio com o próprio token.
     - **Dois erros no `app-ghcr`:** (1) na pergunta do usuário o dono colou o token em vez de dar Enter; (2) o token
       é do tipo fine-grained, que o `ghcr.io` não aceita. Por isso o `docker login` passou e o `pull` dá `denied`.
     - **Vazamento, e a falha foi minha:** o comando que passei imprimia o "usuário guardado" sem máscara, por supor
       que ali estaria só o nome da conta. Como o token estava nesse campo, ele saiu inteiro na saída que o dono colou
       no chat. **O valor NÃO está neste repositório** e não deve ser escrito em lugar nenhum. Regra da casa: vazou,
       troca. Pedido ao dono: apagar esse token no GitHub (Settings › Developer settings › Personal access tokens ›
       Fine-grained tokens) antes de qualquer outra coisa.
     - **Lição para os próximos diagnósticos:** nunca imprimir campo de credencial, nem o que "deveria" ser só o nome;
       mostrar só prefixo de 4 letras e tamanho.
     - **Conserto:** token CLÁSSICO (`ghp_…`) só com `read:packages`, na conta LFcrystal766; `app-ghcr` com Enter na
       primeira pergunta e o token só na segunda; `docker pull` para conferir.
215. **07/12: token do `ghcr.io` resolvido.** `app-ghcr` com Enter no usuário e o token clássico na segunda pergunta:
     `ok docker login ghcr.io como LFcrystal766`. O `docker pull …-api:sha-0b9a409` passou a baixar as camadas (a
     saída colada parou no meio do download). Falta confirmar: o token vazado do item 214 foi apagado no GitHub; o
     disco foi limpo (estava em 96%, 9,4 GB livres: o backup antes da subida precisa de uns 8 GB e as imagens de
     mais uns 2); e então seguir o roteiro (conferir o que está no ar, superadmin, backup, `app-subir`, memória,
     conferência).
216. **07/12 (~15:00 UTC): `sha-0b9a409` NO AR.** Saída do `app-subir` colada pelo dono: as três imagens baixadas,
     `api.env` aceito, os cinco serviços 1/1, os três do app em `sha-0b9a409` sem rollback, HTTPS 200 em `app.` e em
     `/healthz`, base de alunos respondendo. Passo da memória feito nos dois serviços (os dois "converged").
     - **Conferido daqui:** `/auth/modo` com `"cpf":false`; `/healthz` ok; `/me/idioma-pais` sem login responde 401
       (na versão anterior a rota não existia e dava 404): é a versão nova.
     - **Entrou no ar:** Enquetes de volta (estavam fora desde 20/11), enviar Mensagem sem código por e-mail, silêncio
       pelo horário de Brasília, idioma e país no primeiro acesso (chave DESLIGADA), ficha com idioma e país, os
       ajustes de layout. Migração `yip1_01_idioma_pais` aplicada pelo `app-subir`.
     - **Não confirmado pelo dono:** se o backup rodou antes da subida; se os três e-mails de superadmin foram gravados
       antes do `app-subir` (senão seguem só com o `marketing@` até a próxima subida); os limites de memória
       (`docker service inspect`); o `df -h /` depois da limpeza; se o token vazado (item 214) foi apagado.
     - **Volta:** `app-subir sha-7e9de25` + passo da memória (fica sem Enquetes e sem a tela). Sem volta de banco.
217. **07/12 (~15:10 UTC): conferência depois da subida, tudo certo.** Memória: `crystal_app_app_crystal 2684354560`
     e `crystal_app_app_api 2147483648`. `SUPERADMIN_EMAILS` no `api.env` com os três (Letícia, o de equipe do Luiz e
     `marketing@`): a pendência de 20/11 está fechada. Disco em **55%, 88 GB livres** (a limpeza dos backups antigos
     foi feita). Com isso o completo de domingo 13/12 cabe (27 GB + 27 GB de cópia temporária); o conserto do script
     de backup (item 210) continua necessário, porque nenhum completo chega ao R2.
     - **Falta do dono:** conferir no celular (Enquetes, chave em Teste, tela no iPhone, depois Ligado); confirmar que
       o token vazado foi apagado e que houve backup antes da subida; decidir o conserto do backup.

218. **10/12 (~01:30 UTC; 09/12 à noite em Brasília): "créditos do OpenRouter foram gastos demais hoje, por quê?"**
     Investigado só com leitura (registros do Supabase e o GitHub do app). **O gasto em dólar não dá para ver daqui:**
     ele fica na tabela `uso_turnos` do banco `crystal_agente`, na VPS, e no painel do OpenRouter. O que ficou provado:
     - **Não foi volume.** Compras por dia (32 em 09/12; 34 e 40 nos dias anteriores), logins por hora e conversas por
       hora iguais aos dias anteriores. A base de regras não mudou desde 21/10 (27 trechos, 17.941 caracteres).
     - **ERRO MEU, de 07/12: a `sha-0b9a409` TIROU A CRYSTAL 3.0 DO AR POR DOIS DIAS.** Outra sessão tinha publicado a
       Crystal 3.0 em 22/11 (branch `crystal/motor-3-app`, só o serviço da Crystal, `sha-5401962`) e o interruptor
       `op_crystal_motor` estava gravado no banco como `3.0`. A `painel/espanhol` nasceu da `280a1d7`, que não conhece
       esse valor: valor desconhecido vira `atual`, sem erro na tela nem no log. De **07/12 12:05 até 09/12 16:55
       (Brasília)** todos os clientes foram atendidos pelo motor antigo (alma antiga, 3 buscas na base por mensagem;
       nos registros: `crystal_hybrid_search` de 1 para 200–360 por hora). Eu não conferi a `main` nem as branches novas
       antes de preparar a versão. É a quinta vez que uma publicação de linha antiga tira trabalho do ar (10/11, 11/11,
       13/11, 20/11 e 07/12).
     - **Corrigido pela outra sessão em 09/12 ~16:55 (Brasília):** branch `crystal/motor-3-volta` (= `painel/espanhol`
       + Crystal 3.0), a `main` do app em `625b1fe`. A API segue com idioma e país (`/me/idioma-pais` responde 401) e o
       login sem CPF. A tag exata no ar não dá para ver daqui: pedir `docker service ls` ao dono.
     - **Segundo efeito do mesmo erro:** `CRYSTAL_RETENCAO_DIAS` só existia no serviço (10 anos, decisão do dono de
       13/11) e o `app-subir` a apagou. De 07 a 09/12 a limpeza rodou com 180 dias. Se havia mensagem com mais de 180
       dias (conversa antiga importada do WhatsApp), pode ter sido apagada. A outra sessão pôs 3650 como padrão no
       código (`16f60fd`). Falta conferir no log se algo foi apagado (comando entregue ao dono).
     - **Suspeitos do gasto, em ordem:** (1) testes com modelo juiz caro na mesma conta do OpenRouter (a bancada da
       Crystal 3.0 usa `anthropic/claude-sonnet-5.5`; uma rodada de conferência custou US$ 21,83 em 22/11); (2) os dois
       dias no motor antigo (prompt maior e uma chamada de busca a mais por mensagem); (3) a volta da 3.0 às 16:55, que
       refaz o perfil de cada cliente na primeira mensagem (gravações de memória de 15–30 para 60–117 por hora).
       Custo normal medido pela outra sessão: cerca de US$ 0,001 por resposta na 3.0, modelo `openai/gpt-6-luna`.
     - **Entregue ao dono:** um comando só de leitura para a VPS (gasto por dia, por motor, tipo e modelo; hora a hora;
       quem mais gastou; as tags no ar; o que a limpeza apagou). Com a saída dele a causa fecha.
     - **REGRAS NOVAS, valem para toda sessão (estão no `CLAUDE.md` do app, seção "Antes de publicar"):**
       a base de todo trabalho é a **`origin/main` do app**, nunca uma branch antiga; antes de gerar imagem,
       `git merge-base --is-ancestor origin/main HEAD` tem de dar certo; publicar **serviço a serviço** com
       `docker service update --with-registry-auth --image`, na ordem crystal, api, web (o `app-subir` refaz a stack e
       apaga limites de memória e variáveis postas à mão); depois de publicar, rodar `scripts/conferir-producao.sh`.
       **Nunca mais subir `sha-0b9a409`, `sha-7e9de25`, `sha-2b645e9` nem nenhuma tag anterior a 09/12:** todas mandam
       os clientes para o motor antigo. Os roteiros antigos de `crystal-em-casa/publicar-*.md` ficam só como histórico.

219. **10/12: saída do comando do item 218 colada pelo dono. O APP NÃO GASTOU A MAIS EM 09/12.**
     - **Gasto do app por dia (tabela `uso_turnos`, hora de Brasília):** 01/12 US$ 10,76; 02/12 10,63; 03/12 9,96;
       04/12 9,82; 05/12 8,45; 06/12 9,45; 07/12 8,44; 08/12 8,12; **09/12 9,29** (5.808 respostas). Média de US$ 9,44
       por dia, perto de US$ 285 por mês, cerca de US$ 0,0016 por resposta.
     - **Os três suspeitos do item 218 dentro do app caíram:** o motor antigo custou o mesmo por resposta (US$ 0,00104
       contra US$ 0,00113 da 3.0, os dois no `openai/gpt-6-luna`); a volta da 3.0 não deu pico (perfil: 64 a 121 por
       hora, US$ 0,23 a 0,39 por hora, igual a um dia normal); nenhum cliente passou de US$ 0,28 em 24 h.
     - **Se o painel do OpenRouter mostrar bem mais que US$ 9 a 10 em 09/12, a diferença veio de fora do app** (testes
       de bancada com modelo juiz, outra chave na mesma conta). Falta o dono dizer o número que viu e, se for maior,
       olhar a página Activity por modelo.
     - **Para onde vai o dinheiro (09/12):** respostas no `gpt-6-luna` US$ 6,25; reescrita de perfil e resumo no
       `anthropic/claude-haiku-4.5` US$ 2,67 (US$ 0,0033 cada, três vezes o preço de uma resposta); 24 chamadas por
       dia no Haiku como `turno` do motor atual, US$ 0,23 (uma por hora, origem a conferir); Dores US$ 0,12.
     - **Achado: o cache das instruções quase não funciona.** Em 09/12 a 3.0 mandou 20,5 milhões de tokens de entrada
       e só 0,6 milhão veio do cache (3%); em 06/12, 1,2 de 44,7. São uns 8.700 tokens de entrada por resposta, pagos
       inteiros. É a maior alavanca para baixar a conta, mas mexe na montagem da Crystal (`apps/crystal`, trabalho da
       outra sessão): só com autorização do dono. Não investigado ainda.
     - **Não saiu na colagem:** a primeira linha (`docker service ls`, colou com caracteres a mais e deu "command not
       found") e a última (o que a limpeza apagou). Pedi de novo, uma linha por vez.

220. **10/12: "Investiga o cache" (pedido do dono). Causa achada na cobrança; falta um teste de 2 centavos para escolher o conserto.**
     - **No ar (colado pelo dono):** os três serviços em **`sha-625b1fe`** (a `main` do app).
     - **O que a cobrança mostra, com conta que fecha no centavo em 4 linhas de `uso_turnos`:** o `openai/gpt-6-luna`
       custa US$ 0,10 por milhão de tokens de entrada, US$ 0,50 de saída, **US$ 0,125 para gravar no cache e US$ 0,01
       para ler dele** (lista pública do OpenRouter). Em 06, 08 e 09/12, o custo dos turnos é igual a "toda a entrada a
       US$ 0,125 + saída a US$ 0,50" (ex.: 09/12, motor atual: 27,0 × 0,125 + 0,38 × 0,50 = US$ 3,57, o valor cobrado).
       Ou seja: **pagamos 25% a mais em quase todo o texto enviado (gravação) e só 2 a 3% volta como leitura com
       desconto.** A documentação do OpenRouter confirma: do GPT-5.6 em diante a gravação é cobrada em todo pedido,
       mesmo no cache automático, seja ele lido depois ou não.
     - **Por que quase nunca lê (hipótese, a confirmar no teste):** o modelo tem 6 fornecedores (OpenAI, Azure, Vertex,
       Bedrock e duas variantes) e cada pedido cai em um deles ao acaso; o cache é de cada fornecedor. O OpenRouter só
       fixa o fornecedor por conversa, e a "conversa" é a primeira mensagem de sistema inteira, que na Crystal muda a
       cada pedido (alma + exemplos + perfil + data e hora num texto só). O código só marca cache para modelos da
       Anthropic (`montagem.ts`, `ehAnthropic`).
     - **Texto fixo da 3.0:** `apps/crystal/prompt/crystal-3.md`, 25.141 caracteres (uns 6,5 a 7 mil tokens) de cerca
       de 8.700 tokens de entrada por resposta: uns 75% de cada pedido são iguais para todo mundo.
     - **Consertos possíveis (documentação do OpenRouter, prompt caching):** (a) `session_id` fixo no pedido, para todos
       os pedidos irem ao mesmo fornecedor; (b) cache explícito: `prompt_cache_options: {mode: "explicit", ttl: "30m"}`
       no pedido e `prompt_cache_breakpoint: {mode: "explicit"}` na parte de texto da alma; (c) no mínimo, desligar a
       gravação automática (`prompt_cache_options: {mode: "explicit"}` sem marca), que tira os 25% sem risco.
     - **Economia estimada (a confirmar):** só (c): cerca de US$ 1,10 por dia (US$ 33 por mês). Com a alma lida do
       cache em quase todo pedido: cerca de US$ 4 por dia (US$ 120 por mês, de uns US$ 285).
     - **Segunda alavanca, decisão do dono:** perfil e resumo usam `anthropic/claude-haiku-4.5` (US$ 1,8 a 3,2 por dia,
       US$ 0,0033 por reescrita). No `gpt-6-luna` custaria um décimo; muda a qualidade da memória, não mexi.
     - **Teste entregue ao dono:** `crystal-em-casa/diagnostico/teste-cache.mjs` (commit `592e180`, sha256 começa em
       `16ffbb2e264b8768`). Roda dentro do container da Crystal com a chave que já está lá, nunca impressa: 15 pedidos
       com texto inventado, 5 jeitos (como hoje; sessão fixa; marca + sessão; marca sem sessão; cache desligado),
       imprime fornecedor, tokens lidos e gravados e custo. Cerca de US$ 0,02 e 1,5 minuto. Ensaiado aqui contra um
       servidor falso; nunca rodou de verdade.
     - **Depois do teste:** preparar a mudança em branch nascida da `origin/main` do app (`apps/crystal/src/montagem.ts`
       e `openrouter.ts`), com testes, e entregar para publicar serviço a serviço. Mexe na Crystal: o dono autorizou
       investigar; publicar é outro pedido.
     - **Limpeza da memória (item 218):** o log não mostrou nenhuma linha de "apagadas" desde 07/12, mas o log dos
       containers antigos pode já não existir. `criado_em` guarda a data original das conversas importadas, então a
       dúvida vale. Pedi ao dono a contagem de mensagens com mais de 180 dias e a data da mais antiga.

221. **10/12: o dono mandou só uma imagem, o extrato do cartão de um cliente de Angola (Afonso, `afo***@gmail.com`).**
     O extrato mostra uma compra concluída em "PAYPAL *LF" de US$ 54,85 em 10/12 às 07:31 (hora de Luanda), mais uma
     cobrança de US$ 1,12 e um reembolso de US$ 0,80 do PayPal (parecem a verificação do cartão). Li como "pagou pelo
     PayPal e ficou sem acesso", o mesmo caso dos itens 207 e 211: o PayPal não tem integração (item 208).
     - **Conferido:** o e-mail não estava em `crystal_compras`, nem nada parecido pelo nome.
     - **Feito (mudança em produção, sem pedido escrito):** `app_aluno_corrigir_cadastro('liberar_manual', …)` com o
       e-mail e o nome do extrato → `liberado`, `contact_id` `4b636187-5164-4789-9240-1c6468705fc6`. Sem `referencia`:
       a função só aceita número de transação (a primeira tentativa, com texto livre, deu `REFERENCIA_INVALIDA` e não
       gravou nada).
     - **Não conferido:** se o dinheiro entrou na conta do PayPal. Daqui não há acesso ao PayPal; o extrato é do
       cartão do cliente. Para desfazer: bloquear esse contato no painel.
     - **Segue aberto:** PayPal sem integração; cada compra por lá precisa de liberação à mão.

222. **17/12: "pessoas relatando problemas com o áudio, que não está dando para transcrever".** Investigado só com
     leitura; a causa ainda não está provada (o log e o banco ficam na VPS).
     - **Como funciona:** a API manda o áudio ao Groq (`whisper-large-v3-turbo`, `TRANSCRIPTION_API_KEY` no serviço
       `crystal_app_app_api`). Falha do serviço (rede, tempo, 401, 429, 5xx): a bolha fica em erro com o código C07 e
       "Tentar de novo". Áudio vazio, 400/413/415/422 ou **sem chave**: a Crystal responde a frase fixa "não entendi o
       áudio". O código do áudio não muda desde 09/12 (só o espanhol: idioma automático na conta em espanhol).
     - **Groq:** página de status pública "All Systems Operational" em 17/12, os dois Whisper operacionais.
     - **Suspeitos, em ordem:** (1) a chave sumiu do serviço numa publicação (o `app-subir` de 07/12 já apagou variável
       posta à mão, item 218); (2) limite do plano do Groq (no gratuito: 2.000 pedidos e 28.800 segundos de áudio por
       dia, 7.200 por hora), que dá 429 a partir de certa hora até virar o dia; (3) chave revogada ou conta sem crédito
       (401/403).
     - **Entregue ao dono:** `crystal-em-casa/diagnostico/audio.sh` (commit `396599d`, sha256 começa em
       `1332f3c0425d0bba`), só leitura: versões, variáveis `TRANSCRIPTION_` (da chave só o começo e o tamanho), avisos de
       transcrição no log por dia, código e status, falhas por hora, um teste de 1 s de apito ao Groq com a chave do
       container (mostra o HTTP e os limites) e, no banco, áudios por dia, quantos ficaram sem texto, falhas C07 e o
       formato dos arquivos. Ensaiado aqui com log de exemplo e servidor falso.
     - **Novidade na `main` do app (outra sessão):** `e233f315` (15/12) "alma lida do cache no GPT-5.6+ (marcador
       explícito)" e `9113d197` (o 400 com o marcador refaz sem ele). É o conserto do cache do item 220, feito pela
       outra sessão; o teste `teste-cache.mjs` não é mais necessário. Se já está no ar, o passo 1 do diagnóstico mostra.
     - **Saída parcial do diagnóstico (17/12):** no ar API e web `sha-b6e78e1`, Crystal `sha-9113d19` (o conserto do
       cache já está publicado). `TRANSCRIPTION_API_KEY` presente no serviço, começa com `gsk_`, 56 caracteres (formato
       certo de chave do Groq): o suspeito 1 (chave sumida) cai. A saída parou no passo 3 (leitura de 4 dias de log,
       que pode demorar); pedi os passos 5 e 6 à parte e o log só do container atual.
     - **CAUSA ACHADA (17/12, saída do dono): a conta do Groq está limitada a 100 transcrições por DIA.** O teste
       direto deu 200 com `x-ratelimit-limit-requests: 100` (o Groq diz que esse cabeçalho é sempre "por dia"),
       `remaining-requests: 0`, `reset-requests: 24h` e 1.800 segundos de áudio por hora. Log do container: 116 vezes
       HTTP 429 em 17/12 (e 1 vez 413). No banco: até 13/12 quase nenhuma falha com 324 a 695 áudios por dia; desde
       14/12 a falha C07 (65, 175, 81, 91 por dia). O volume caiu de ~600 para ~160 áudios por dia (os clientes
       desistem). 97% dos áudios são `webm` (Android e Chrome); o formato não é a causa.
     - **Por que mudou em 14/12: não se sabe daqui.** Ou a conta caiu do plano pago para o gratuito (cartão, cobrança),
       ou o Groq baixou o limite. A tabela pública de limites do Groq hoje mostra 100 pedidos por dia para os dois
       Whisper (não deu para ver se é a do plano gratuito ou a do pago).
     - **Saídas, sem mexer no código:** (1) o dono abre console.groq.com › Settings › Limits e Billing, confere o plano
       e sobe para o pago (US$ 0,04 por hora de áudio; ~5 h por dia ≈ US$ 0,20 por dia) ou pede limite maior; (2) trocar
       para a OpenAI, que usa o mesmo formato: `TRANSCRIPTION_API_URL=https://api.openai.com/v1/audio/transcriptions`,
       `TRANSCRIPTION_MODEL=gpt-4o-mini-transcribe` (ou `whisper-1`) e uma chave da OpenAI, com
       `docker service update --env-add` só no serviço da API (nunca `app-subir`), a chave lida com `read -rs` para não
       ficar no histórico. Depois do conserto, o cliente com C07 toca em "Tentar de novo" e o áudio é transcrito.
     - **Decisão do dono (17/12): ficar no Groq, plano pago** (a OpenAI sairia ~US$ 1 por dia; o Groq pago ~US$ 0,20).
       Nada muda no servidor se a chave for da mesma organização do Groq. Depois de subir o plano, conferir com o passo
       5 do `audio.sh` que `x-ratelimit-limit-requests` passou de 100. Se continuar 100 (a tabela pública não deixa
       claro o limite do plano pago para o Whisper), pedir limite maior no Groq ou ir para a OpenAI (comandos prontos:
       `app-definir` de `TRANSCRIPTION_API_URL`, `TRANSCRIPTION_MODEL` e `TRANSCRIPTION_API_KEY` + `docker service update
       --env-add` só na API, lendo a chave do `.externos`).

223. **17/12: "vamos de OpenRouter, o plano do Groq está fora do ar".** Achado: o OpenRouter tem o mesmo endpoint da
     OpenAI e do Groq, `POST /api/v1/audio/transcriptions` (multipart: `file`, `model`, `language`, `response_format`;
     resposta `{"text", "usage"}`), com 37 modelos de transcrição. O `openai/whisper-large-v3-turbo` lá (fornecedores
     Groq, DeepInfra e Prime Intellect) custa US$ 0,0000033 por segundo, **cerca de US$ 0,012 por hora de áudio**
     (~US$ 0,06 por dia no volume de dezembro). **A API do app já fala esse formato: troca sem código, só configuração.**
     - **Regra do CLAUDE.md em jogo:** "a chave do OpenRouter vai só para o `crystal.env`, nunca para o `api.env`".
       Proposta: uma chave NOVA, só da transcrição, com limite de crédito no OpenRouter (a da Crystal nunca sai de
       onde está). Precisa do OK explícito do dono para essa exceção. A alternativa que respeita a regra ao pé da
       letra é a API mandar o áudio à Crystal e ela transcrever: muda código nos dois serviços e leva horas.
     - **Roteiro pronto:** `crystal-em-casa/diagnostico/transcricao-openrouter.sh` (commit `288e319`, sha256 começa
       em `ae1b013a1a907470`). Pede a chave sem mostrar; testa com 1 s de apito de dentro do container da API sem
       mudar nada; só com `SIM` aplica `docker service update --env-add` (URL, modelo, chave, preço 0,012) só na API;
       guarda no `/root/crystal/app/.externos` com cópia do antigo; confere no container novo. Volta:
       `docker service rollback crystal_app_app_api`. Ensaiado aqui com Docker e OpenRouter falsos (caminho certo,
       chave errada e texto que não é chave).
     - **17/12: o dono LIBEROU a exceção** (chave separada do OpenRouter, só da transcrição, com limite de crédito, no
       serviço da API). Registrada no `CLAUDE.md`, em "Regras que não mudam". Próximo passo do dono: criar a chave no
       OpenRouter (Keys › Create key, limite de US$ 5 por mês) e rodar o roteiro na VPS.
     - **17/12: o dono decidiu usar a MESMA chave do OpenRouter da Crystal** (recomendei uma separada com limite: vazou,
       gasta todo o saldo, e apagar derruba a Crystal junto). `CLAUDE.md` atualizado com isso. O roteiro ganhou o modo
       `USAR_CHAVE_DA_CRYSTAL=1`: lê `OPENROUTER_API_KEY` do serviço `crystal_app_app_crystal` (ou do container), sem
       mostrar. Ensaiado com Docker e OpenRouter falsos pelos dois caminhos. **Trocar a chave da Crystal no futuro exige
       trocar a `TRANSCRIPTION_API_KEY` da API também.**
     - **17/12, saída do dono:** o teste com a chave da Crystal PASSOU (`openrouter.ai`, `openai/whisper-large-v3-turbo`,
       HTTP 200, texto devolvido, custo US$ 0,0000033 pelo segundo de apito). Ele respondeu `sim` em minúsculas e o
       roteiro, que só aceita `SIM`, não mudou nada. Pedi para rodar de novo com `SIM` em maiúsculas.
     - **17/12: o dono rodou de novo e digitou `SIM`.** A saída parou em "== 3. Aplicando só no serviço da API" (o
       `docker service update` espera a API nova subir; a saída dele vai para /dev/null). Falta a conferência do fim.
     - **17/12 ~17:59 (hora da VPS): TROCA FEITA E CONFERIDA.** Serviço da API atualizado só por
       `docker service update --env-add` (sem `app-subir`): `TRANSCRIPTION_API_URL=https://openrouter.ai/api/v1/audio/transcriptions`,
       `TRANSCRIPTION_MODEL=openai/whisper-large-v3-turbo`, `TRANSCRIPTION_API_KEY` = a chave da Crystal (73 caracteres),
       `TRANSCRIPTION_PRICE_PER_HOUR_USD=0.012`. Guardado no `/root/crystal/app/.externos` (cópia do antigo em
       `.externos.antes-openrouter-20261217-1759`). Conferência no container novo: HTTP 200 e texto devolvido.
       Volta: `docker service rollback crystal_app_app_api` (volta ao Groq com o limite de 100 por dia).
     - **Falta:** um áudio de verdade no app (fala de alguns segundos) e, umas horas depois, conferir no log que não há
       mais 429 nem falha C07 nova (comando entregue ao dono). Quem recebeu C07 toca em "Tentar de novo".

224. **17/12: "juntar num único arquivo .env todas as chaves de API, tokens, webhooks e secrets... e subir aqui"**
     (o dono deu permissão total, ciente dos riscos). Os valores estão na VPS, que daqui não alcanço.
     - **Feito:** `crystal-em-casa/diagnostico/recolher-segredos.sh` (commit `f3014c1`, sha256 começa em
       `a9ed6c198715e208`). Roda na VPS: junta os arquivos de `/root/crystal` (`.segredos`, `.externos`, `*.env`,
       `.backup-fora`, `.vigia`, `.painel-ips`, as stacks), o login do Docker no ghcr, as variáveis de cada serviço do
       Docker, as credenciais do n8n DECIFRADAS (`n8n export:credentials --decrypted`), os webhooks do n8n (URL inteira),
       os webhooks, robôs e canais do Chatwoot e os endereços das Edge Functions do Supabase que recebem webhook, num
       único `crystal-tudo.env` (chave repetida com o mesmo valor entra uma vez; com valor diferente, ganha
       `__<fonte>`). No fim, uma lista do que fica fora da VPS (Cloudflare, Hostinger, GitHub, Supabase anon e access
       token, segredos das Edge Functions, Assiny, PayPal, Stape) para preencher à mão.
     - **Segurança:** nenhum valor na tela (só os nomes); o que está em claro fica em `/dev/shm` e é apagado no fim; o
       `.env` sai cifrado com senha escolhida na hora (`age -p`, ou `openssl` se o `age` faltar) em
       `/root/crystal-tudo-<data>.env.age`. Ensaiado aqui com dados e Docker falsos: 0 valores na tela.
     - **"Subir aqui":** não vai para o GitHub (o repositório é PÚBLICO: robôs varrem chaves em segundos). Recomendei ao
       dono guardar no Bitwarden em vez de mandar no chat.
     - **Supabase (lido daqui):** 15 Edge Functions; webhooks de entrada sem verificação de JWT: `crystal_assiny_webhook_ingest`,
       `crystal_guru_webhook_ingest`, `crystal_paypal_webhook_ingest` (e os processadores e o `crystal_dlq_replay`).
       pg_cron 3, 4 e 5 (processadores) desligados desde 28/11; nenhuma função ou gatilho do banco chama URL de fora.
     - **17/12:** o dono baixou o roteiro na VPS e o sha256 conferiu (`a9ed6c198715e208`). Falta rodar.
     - **17/12 ~20:27 (hora da VPS): roteiro rodado.** 40 arquivos, 17 serviços, credenciais e fluxos do n8n, webhooks;
       **256 chaves** em `/root/crystal-tudo-20261217-2027.env.age` (20 KB, cifrado). Nomes conferidos daqui (sem
       valores). Achados no inventário: fluxo ativo "Crystal · compra e reembolso da **Hotmart**" e credencial
       "Hotmart · hottok" no n8n (não havia registro disso aqui); 4 credenciais "Header Auth account" sem nome claro;
       credenciais e fluxo da "Crystal provisória (OpenRouter)" ainda ativos no n8n; `.vigia` com TOKEN e CHAT (alerta
       pelo Telegram).
     - **Fora do arquivo, por natureza:** a chave PRIVADA do `age` dos backups (só no Bitwarden, de propósito), as senhas
       de entrada do Portainer, do n8n e do Chatwoot (ficam nos bancos com hash, não há como ler) e as contas de fora da
       VPS (lista no fim do arquivo).
     - **ATENÇÃO:** o dono rodou o `scp` e o `age -d` DENTRO da VPS. O `scp` só deu a ajuda (precisa rodar no
       computador); o `age -d` decifrou e deixou **`/root/crystal-tudo.env` EM CLARO no disco da VPS**. Pedi: `chmod 600`,
       copiar para o Bitwarden e `shred -u` nele e no `.age`.

225. **18/12: suporte: cliente Valdir (`v***@hotmail.com`) não entra; a equipe pediu 3 ou 4 códigos e ele digita certo e
     no prazo.** Supabase: compra `active` de 17/12 09:57, `app_verificar_login_email` responde liberado (`t`). A base
     não é o problema.
     - **Mecânica que explica "código certo que não entra":** quando o app recusa a entrada por motivo da conta
       (desligada, inativa, fora do lote, equipe, e-mail desconhecido no app), a tela mostra o pedido de código igual,
       mas o desafio é "fantasma" (A1, 24/10): nenhum código confere e o cliente vê "código inválido". O motivo real fica
       em `auth_events` (e na ficha do cliente no painel). Outra causa possível: cada "Pegar código" novo pode trocar o
       código do desafio que a tela dele espera (`codigo-suporte.ts`: desafio de antes de 06/11 ou sem código cifrado
       ganha código novo e zera tentativas), e ele digita um anterior.
     - **Entregue ao dono:** consulta só de leitura no banco do app (conta: papel, status, motivo de desligamento,
       senha, consentimento; e as últimas 30 entradas em `auth_events`). Esperando a saída.

226. **18/12: "preciso também do login e senha do Portainer e do Chatwoot".** As senhas de entrada só existem como hash
     (não há como ler de volta); o caminho é trocar por uma nova. Feito `crystal-em-casa/diagnostico/senhas-paineis.sh`
     (`chatwoot`: lista os usuários e troca a senha de um, Enter = o `ADMIN_EMAIL` do `.segredos` do atendimento, pede
     `SIM`, senha de 24 caracteres pelo `rails runner`, só na tela; `portainer`: acha o serviço e o volume `/data`, pede
     `SIM`, para o Portainer, roda `portainer/helper-reset-password:2.45.4` no volume e sobe de novo com as mesmas
     cópias). Ensaiado com Docker falso (os dois caminhos e e-mail errado). O login do Chatwoot é o `ADMIN_EMAIL` (já
     no `.env` do item 224).
     - **18/12, o dono perguntou como ficou.** A saída da consulta nunca chegou. Daqui (Supabase): compra segue `active`
       e não há memória da Crystal para esse cliente (`crystal_memoria_unica` vazio para ele): sinal fraco de que ele
       ainda não conversou. Pedi de novo a consulta ou a ficha no painel.
     - **18/12: saída da consulta. CAUSA: não é bloqueio.** Conta no app `user`, `active`, sem motivo de desligamento,
       criada em 17/12, **sem senha** (`password_hash` vazio) e **nunca entrou** (`last_seen_at` vazio). Entradas:
       7× `login_senha_fail` (17/12 16:17 a 22:11), 8× `otp_sent`, 4× `otp_wrong` (três em 13 s às 18:46, logo depois de
       um código novo) e nenhum `login_ok`, `otp_expired` ou bloqueio. Leitura: ele tenta pela tela de e-mail + senha,
       sem ter criado senha, e provavelmente digita o código no campo de SENHA; quando vai à tela do código, digita um
       código antigo (cada pedido novo troca o anterior). Os dois códigos de 18/12 (08:46 e 15:45) nem foram digitados.
     - **Orientação dada ao suporte:** tocar em "Primeiro acesso: criar senha", digitar o e-mail, usar só o código do
       e-mail mais novo (ou o que o suporte pegar na ficha, sem pedir outro), digitar na tela do código e criar a senha.
     - **Melhoria possível no app (não feita):** na tela de senha, quando a conta ainda não tem senha, dizer "você ainda
       não criou sua senha: toque em Primeiro acesso" em vez do erro genérico. Hoje o erro é igual de propósito (não
       revelar quem é cliente); precisa de decisão do dono.
     - **18/12: o dono insistiu que o código que chega não funciona e pediu uma senha cadastrada por aqui.** Conferido no
       código: o código é guardado e reaproveitado por 15 min (`OTP_TTL_S=900`), o campo limpa espaços e o e-mail mostra
       o código no assunto; não achei defeito. Os registros apontam para código antigo (com 8 e-mails iguais, o Hotmail
       agrupa a conversa e mostra o mais velho em cima), mas sem prova.
     - **Feito:** `crystal-em-casa/diagnostico/senha-cliente.sh EMAIL` (commit `f01fb77`, sha256 começa em
       `2465e72eabbaa2e8`): confere que há UMA conta de cliente (papel `user`, sem revisão), pede `SIM`, gera
       "Crystal" + 6 números, calcula o scrypt dentro do container da API (mesmo formato do app) e grava só
       `password_hash`; a senha aparece só na tela. Ensaiado num Postgres local: cliente ok, equipe recusada, e-mail
       inexistente e e-mail malformado recusados; o hash gerado passa no `verifyPassword` do próprio app.

227. **18/12: "preciso liberar acesso desse usuário" (`w***@gmail.com`).** Não está em `crystal_compras`; o
     `liberar_manual` respondeu `email_na_base` (nada gravado): é cliente da **base antiga** (`leticia_crystal_customers`,
     cadastro de 23/05/2026, nome Willian) e o `app_verificar_login_email` já responde liberado (`t`). Não há o que
     liberar na base. Se ele não entra, o mais provável é o mesmo caso do item 225 (sem senha, tentando pela tela de
     senha): orientação "Primeiro acesso: criar senha" ou senha provisória com `senha-cliente.sh` (só se a conta já
     existir no app).
     - **18/12: o dono rodou o `senha-cliente.sh` e não havia conta dele no app** (nunca entrou). O roteiro ganhou
       `--criar ID_DA_BASE "Nome" +telefone`: procura conta ligada ao contato da base (`crystal_contact_id`); se achar
       com outro e-mail, passa a usar o e-mail da base (como o login faz); se não, cria a conta igual à do primeiro
       acesso (id novo, nome, e-mail, `user`, `active`, contato e telefone da base) já com a senha provisória. Ensaiado
       num Postgres local (criar, contato com outro e-mail, argumentos inválidos). Comando com os dados dele dado só no
       chat (nome, telefone e id da base vieram do `app_verificar_login_email`).
     - **18/12: o dono disse "Valdir não deu certo"**, sem a saída do roteiro nem o erro que o cliente vê. Pedi as duas
       coisas e passei a consulta das entradas dele (só leitura) para ver se a senha foi gravada e o que o app respondeu.
     - **18/12, saída do dono:** o Valdir TEM senha gravada (`tem_senha t`), conta `active`, ainda sem o OK na política e
       sem nunca ter entrado; 4× `login_senha_fail` às 21:03–21:13 (a senha digitada não confere). O hash foi testado
       contra o `verifyPassword` do app no ensaio; o mais provável é a senha "Crystal" + números digitada errado (o "C"
       maiúsculo; campo de senha não põe maiúscula sozinho). **Mudança no roteiro:** senha só com 10 números, e no fim o
       roteiro testa a senha nova na própria API (`POST /auth/senha` de dentro do container; 409/200 = funciona, 401 =
       não confere, 403 = conta barrada). Ensaiado com API falsa e Postgres local. Pedi para rodar de novo para o Valdir.
     - **Willian (item 227):** o dono rodou a versão antiga sem `--criar` (0 contas, nada mudou). Mandei de novo o
       comando com `--criar`.

