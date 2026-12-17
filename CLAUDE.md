# Migração do crystalnowpp.com.br

Saída do site da AZAN (hospeda.info, cPanel `jupiter`) para a Hostinger, com o
Cloudflare na frente, em três degraus reversíveis. O plano completo, item a
item, está no artefato "Virada Cloudflare do Crystal" (link no README). A
situação mais recente está em `artefato/overview-2026-09-28.html` e em
`PROXIMOS-PASSOS.md`.

## Onde estamos (28/09/2026)

- **Degrau 1 feito** entre 18 e 22/09: NS no Cloudflare (`aldo`/`jule`), zona
  `c8f015c8ed7347f8900aa90d6701a15c` ativa, tudo cinza, valores iguais aos da
  AZAN. Certificado de borda ativo para apex e `*.`.
- **Degrau 2 FEITO em 15/11/2026 às 23:55 BRT** (fora da janela, por ordem do dono). Apex, AAAA e `www` laranja na
  frente da AZAN; `server.`, `mail.`, `ftp.` e o app cinza; SPF sem `+a`. `validar` e `saude` ok. Relatório em
  `auditorias/2026-11-16/RELATORIO.md`. Volta: `scripts/cloudflare-degrau2.sh cinza --aplicar`.
  **Fechado em 16/11 às 12:00 BRT** (conferências de 23:55, 00:30, 07:00 e 12:00 ok, sem volta). Pendentes: Origin CA
  no cPanel antes de 26/12, regra do `fbclid` em redirecionamento, Page Rules não conferidas.
- **Revisão de segurança de 16/11** (pedido do dono): resumo e ordem do que fazer em
  `auditorias/2026-11-16/seguranca/00-resumo.md`. **Este repositório estava público no GitHub em 16/11**: os
  relatórios `00`, `01`, `04` e `05` ficaram fora do git (`.git/info/exclude`) até o dono deixá-lo privado. Numa sessão
  nova: conferir a visibilidade; se já for privado e os arquivos existirem na pasta, tirar a linha do `exclude`,
  commitar e dar push; se a pasta não os tiver, pedir ao dono os que ele recebeu em 16/11. Nenhum relatório com passo a
  passo de falha vai para repositório público.
- **Chamado #RAI-374885** aberto na AZAN em 28/09 para liberar os IPs do
  Cloudflare e ler `CF-Connecting-IP`. **Respondido em 28/09 15:57 e encerrado:** a liberação é global na rede da
  AZAN ("90% dos clientes usam Cloudflare"). A resposta só chegou ao repositório em 16/11. O degrau 2 está liberado
  do lado da AZAN.
- **Fatura AZAN**: mensal, R$ 99,90, próxima prevista para 14/10/2026. Não cancelar.
- **Sem agência desde 09/10**: tudo passa a ser nosso (compra e reembolso no nosso n8n). Nada é
  combinado com o Tuan. A Crystal do WhatsApp será encerrada: todo mundo vai para o app.
  Ordem do corte em `PROXIMOS-PASSOS.md`.
- **Transcrição de áudio pelo OpenRouter desde 17/12/2026** (o Groq gratuito parou em 100 por dia em 14/12): variáveis
  `TRANSCRIPTION_*` no serviço da API e no `.externos`, modelo `openai/whisper-large-v3-turbo`. Ver item 223.
- **APP: LER ANTES DE PUBLICAR (10/12).** O que está no ar é a **`main` do app** (`625b1fe` em 09/12 = Crystal 3.0 +
  idioma e país + login sem CPF), publicada por outra sessão em 09/12 ~16:55 BRT. A tag exata só se vê na VPS
  (`docker service ls`). **Base de todo trabalho novo: `origin/main` do app, nunca uma branch antiga.** Antes de gerar
  imagem: `git merge-base --is-ancestor origin/main HEAD` tem de dar certo. Publicar **serviço a serviço**
  (`docker service update --with-registry-auth --image`, ordem crystal, api, web); o `app-subir` refaz a stack e apaga
  limites de memória e variáveis postas à mão (foi assim que `CRYSTAL_RETENCAO_DIAS` sumiu). Depois, rodar
  `scripts/conferir-producao.sh` do app. O interruptor do motor fica no banco (`op_crystal_motor`: `atual`, `2.0`,
  `3.0`): versão que não conhece o valor manda todos ao motor antigo, sem erro. **Nunca subir `sha-0b9a409`,
  `sha-7e9de25`, `sha-2b645e9` nem tag anterior a 09/12.** Os roteiros `crystal-em-casa/publicar-*.md` são histórico.
  Regras completas no `CLAUDE.md` do app, seção "Antes de publicar". Ver item 218 do CONTINUAR.
- **Em 14/10 (~09:25 UTC)**: **painel novo no ar**, app em `sha-9ec8151` (onda 4 + limite semanal de imagens + crédito
  do pacote; volta `sha-3773e2e` com o SQL de volta da onda 4). **Em 21/10 (~11:00 UTC): onda 6 no ar, `sha-c45a71a`** (onda 5 + B01 + banners desligados + Laboratório + #reset;
  volta `sha-9ec8151` com o SQL de preparação de `publicar-prd.md`). **Em 21/10 (tarde): onda 6.1 no ar, `sha-2bba5dc`** (autonomia do suporte: nome, CPF, liberar e recomeçar; SQL `app_aluno_corrigir_cadastro` aplicado; volta `sha-c45a71a`). **Em 22/10 (~19:30 UTC): `sha-c93b8e2`** (custo por aluno em Operação › Crystal + Next.js 15.5.28 de segurança; volta `sha-2bba5dc`). **Em 23/10 (~18:40 UTC): `sha-92e3031`** (simulação do custo por aluno ao escolher outro modelo; volta `sha-c93b8e2`). **Em 23/10 (~19:10 UTC): `sha-2c6e864`** (modelos de raciocínio: raciocínio mínimo, espaço de resposta, reserva na resposta vazia, aviso no seletor; volta `sha-92e3031`). **Em 23/10 (~21:30 UTC): `sha-088d07d`** (trava de vazamento em camadas, inclusive outras línguas, e modelo separado que lê as imagens, `op_crystal_modelo_imagem`; volta `sha-2c6e864`). **Em 03/11 (~00:30 UTC): `sha-20da7ee` subiu e VOLTOU (~01:40 UTC)** (a Crystal estourou o heap, saída 134, ao agregar `uso_turnos` inteiro: 398 mil linhas em 30 dias). **Em 03/11 (~14:35 UTC): `sha-20da7ee` NO AR de novo, com folga de memória por `docker service update`** (passo 4b do roteiro; repetir depois de cada `app-subir` até a correção no código) (segurança de 24/10 + UX ondas 1–3 + Motor 2.0 só para admins marcados, promoção travada; teto por cliente US$ 1,00; branch `painel/motor2`; volta `REF=97b5ad2… app-subir sha-088d07d`, sem volta de banco; roteiro `crystal-em-casa/publicar-tudo-motor2.md`). M10/M11 ainda não feitos. **Em 05/11 subiu `sha-1db2e16`** (branch `painel/dores-fase-2`, a "Dores", feita por outra sessão: Análise, leituras da IA, disparo de avisos por dor; migrações `wad1`–`wad3`; o CI dela estava vermelho no e2e). **Em 06/11 ~16:50 UTC o dono subiu `sha-d8f6dfc` (login sobre a `20da7ee`), que tirou a Dores do ar; pedido: voltar para `sha-1db2e16` + 4b.** **Versão certa PRONTA e com CI inteiro verde (06/11 19:20 UTC): `sha-cd2705a`** (branch `painel/dores-login` = `1db2e16` + login + correção do CI da Dores; sem SQL novo; volta `sha-1db2e16`; roteiro `crystal-em-casa/publicar-login-codigo.md`, com o passo da memória). Ver itens 103–104 do CONTINUAR. **Em 09/11: versão nova PRONTA, `sha-e3e75c5`** (branch `painel/video-login` = Dores + login + pacote de imagens + memória do WhatsApp + vídeo nas mensagens, que fica 48 h depois do envio; CI inteiro verde; 2 migrações aditivas; roteiro `crystal-em-casa/publicar-video-login.md`; a `painel/video-disparos` sozinha não sobe, porque tira o login). Ver item 119. **Em 13/11 ~14:07 UTC o dono subiu `sha-8ed06f8`, que TIROU do ar a versão da outra sessão** (API `sha-b5eb55c`, Crystal `sha-b3d02f1`, web `sha-44f4dcd`, branch `fix/notificacao-abre-conversa-ios`: mídia, visualização única, exclusão de disparos, notificação; migração `wmm1_01`). Volta: `docker service update --image` nas 3 tags antigas. Versão certa: `painel/integrado-rafa` **`sha-8c4510c`** (= 44f4dcd + Rafa + CPF opcional + teste firme; sem migração nova; gate, audit e e2e do login verdes; o e2e completo tem 18 falhas de mídia que já existiam na versão da outra sessão; PODE SUBIR; roteiro `crystal-em-casa/publicar-integrado.md`; volta = as 3 tags antigas). Ver itens 138–140. **Em 13/11 (noite): versão com e-mail + senha `sha-8562647` PRONTA, PODE SUBIR** (gate, audit, e2e do login com a senha e imagens verdes; branch `painel/login-senha` = `sha-8c4510c` + login do cliente com e-mail e senha; primeiro acesso e esqueci a senha pelo código no e-mail; código por e-mail como opção; sem CPF na tela; sem migração; chave `LOGIN_SENHA` direto no `.externos`, porque o `app-definir` não aceita esse nome nem `LOGIN_CPF`; volta `sha-8c4510c`; roteiro `crystal-em-casa/publicar-login-senha.md`; substitui a `sha-8c4510c`). Ver itens 143–144. **Em 15/11 ~18:40 UTC: `sha-2e2e745` NO AR** (os três serviços na tag nova, HTTPS ok, passo da memória feito; branch `painel/dossies-senha` = login com senha + Dossiês; **base de todo trabalho novo**; roteiro `crystal-em-casa/publicar-dossies-senha.md`). **Antes dela estavam no ar os Dossiês da outra sessão**, montados na VPS com `app-construir` (por isso sem rastro no `imagens-vps`): API e Crystal `sha-1c859a9`, web `sha-bcfca1f`. Os dois commits estão dentro da `2e2e745f`: nada se perdeu. **Volta = essas 3 tags** com `docker service update --no-resolve-image --image`, nunca a `sha-8c4510c` nem a `sha-8562647`, que tiram os Dossiês. `op_dossie` desligado de fábrica; migrações `wdc1_01`/`wdc2_01` já aplicadas. Ver itens 145–146. **Em 20/11 (~13:50 UTC): `sha-7e9de25` NO AR, MAS TIROU AS ENQUETES** (antes dela estavam no ar API `sha-7d6dbed` e web `sha-0856897` da `painel/disparo-sem-codigo` de 18/11, não a `2e2e745`; correção: `painel/enquete-reset` **`sha-2b645e9` PRONTA, PODE SUBIR** = as duas juntas; roteiro `crystal-em-casa/publicar-enquete-reset.md`; ver itens 186–188) (**em 07/12 (~15:00 UTC): `sha-0b9a409` subiu e ficou até 09/12 ~16:55 BRT; ERRO: tirou a Crystal 3.0 do ar por dois dias (não conhece o `op_crystal_motor = 3.0`); NÃO é mais a base nem serve de volta, ver o item "APP: LER ANTES DE PUBLICAR" acima e o item 218**; Enquetes de volta; branch `painel/espanhol` = `sha-2b645e9` + idioma e país no primeiro acesso, chave `op_idioma_pais` desligada de fábrica, migração aditiva `yip1_01_idioma_pais`; **substitui a `sha-2b645e9` e a `sha-3ba0577`** (a primeira do dia; a `0b9a409` é ela + ficha com idioma e país, contas antigas fora do primeiro acesso, layout a 360 px e `ffmpeg` no e2e do CI; sobe por cima, sem migração nova; **CI inteiro verde**, 514 testes de navegador e 0 falhas); roteiro `crystal-em-casa/publicar-idioma-pais.md`; volta `sha-7e9de25` + passo da memória, sem volta de banco; ver itens 198, 201 e 216) (os três serviços na tag nova, HTTPS ok, `/auth/modo` com `"cpf":false`; **base de todo trabalho novo**; volta `sha-2e2e745` + passo da memória) (era a `sha-6180988` de 19/11, que nunca teve imagem; + Next.js 15.5.29 e effect 3.22.4 dos alertas de 20/11; branch `painel/reset-poscompra` = `2e2e745f` + /reset limpa a tela + formulário depois da compra, `op_pos_compra` desligado; migração aditiva `xpc1_01_pos_compra`; portão completo local verde, menos 4 falhas do `mobile-audit` que também falham na `2e2e745`; GitHub Actions bloqueado desde 19/11, então imagens pelo GitHub depois da cobrança ou `app-construir` na VPS; roteiro `crystal-em-casa/publicar-reset-poscompra.md`, com superadmin `marketing@` e `LOGIN_CPF=desligado`; volta `sha-2e2e745`). Ver item 174. **Em 13/11: versão nova `sha-25afaf7` (CI rodando)** (= `sha-8ed06f8` + CPF opcional: em branco leva ao código; cliente de fora do Brasil entra; roteiro `crystal-em-casa/publicar-suporte-rafa.md`; NÃO subir a `sha-8ed06f8` nem a `sha-a860e69`, que exigem CPF). Ver itens 135–136. **Em 12/11: versão nova PRONTA e com CI inteiro verde, `sha-8ed06f8`** (branch `painel/suporte-rafa` = `sha-a860e69` + suporte "Rafa": nome padrão, textos sem artigo e e-mails de aviso lendo `support_name` do painel; sem migração; volta `sha-92e785f`; roteiro `crystal-em-casa/publicar-suporte-rafa.md`; substitui a `sha-a860e69`). Ver itens 132–134. **Em 11/11: versão nova PRONTA, `sha-a860e69`** (branch `painel/login-cpf` = `sha-28dbd23` + login com e-mail + CPF: CPF guardado e certo entra sem código, sem CPF vem o código e o CPF fica na conta; Supabase já aplicado; CI inteiro verde; sem migração do app; volta `sha-92e785f`; roteiro `crystal-em-casa/publicar-login-cpf.md`). Ver item 131. **Em 10/11 (tarde): versão nova PRONTA, `sha-28dbd23`** (branch `painel/masculino` = `sha-92e785f` + painel no masculino, "o cliente"; só texto; CI inteiro verde; sem migração; volta `sha-92e785f`; roteiro `crystal-em-casa/publicar-masculino.md`). Ver item 124. **Em 10/11 (~16:43 UTC): `sha-92e785f` NO AR** (os três serviços na tag nova, HTTPS ok; base de todo trabalho novo; a `painel/video-disparos` sozinha nunca sobe). Antes: **`sha-92e785f` PRONTA e com CI inteiro verde** (`painel/suporte-codigo` = `sha-e3e75c5` + "Pegar código de acesso" na ficha para o suporte; mesmo roteiro, já com a tag nova; vídeo do suporte entregue). Ver item 120. Backup à mão agora só dos bancos (bootstrap `97b5ad2`). **Revisão geral de segurança de 24/10 (86 achados, 72 fechados): correções PRONTAS e NÃO publicadas**: app em `sha-3c343df` (branch `painel/onda6-custo-aluno-2`), infra/n8n juntados até `fcd8955` (bootstrap sha256 `5fcf467…`, `STACKS_COMMIT=8d7379f`); resumo em `auditorias/2026-10-24/seguranca/00-resumo.md`, roteiro em `crystal-em-casa/README.md` › "Revisão de segurança de 24/10" e `crystal-em-casa/n8n/README.md`. **Check de UX/UI de 25/10:** relatório e PRD de execução (U01–U58, 3 ondas, depois do `sha-3c343df`) em `auditorias/2026-10-25/ux/`; PRD também em `docs/ux/` da branch `docs/prd-ux-2026-10-25` do app. **Execução do PRD (27/10): onda 1 (U01–U23) PRONTA e NÃO publicada**: `sha-c71b41c` (branch `painel/ux-onda-1`, já com a segurança de 24/10; volta `sha-088d07d`; roteiro `auditorias/2026-10-25/ux/execucao/publicar-onda-1.md`). **Onda 2 (U24–U47, U59 "cliente, nunca aluna") PRONTA em 28/10**: `painel/ux-onda-2` em `bad27a7` (sem imagem: GitHub Actions bloqueado por cobrança desde 28/10; lista do iPhone em `auditorias/2026-10-25/ux/execucao/onda-2-conferir-em-aparelho.md`). **Onda 3 (U48–U58) PRONTA em 29/10: o PRD inteiro está feito** em `painel/ux-onda-3` `466886d` (ondas 1+2+3 + segurança; sem imagem até o GitHub Actions voltar; roteiro `auditorias/2026-10-25/ux/execucao/publicar-prd-completo.md`). Harness da execução guardado em `crystal-em-casa/ux-harness/`. Correção do iPhone antigo + trava contra vazamento da base (16–17/10): `sha-8308e71`, sem SQL. Detalhes em `CONTINUAR-EM-OUTRA-CONTA.md`.
- **Frente paralela, o app da Crystal**: VPS Hostinger KVM 4 (`177.7.61.136`). Em 06/10:
  app em `sha-74092e0` (09/10, no ar: memória única ligada, SQL aplicado; volta: `sha-c320aa0`): alma da agência (prompt v2.2 + busca na base do Supabase), login
  só com o e-mail da compra + código (`LOGIN_MODO=email`; CPF opcional), lotes (`ROLLOUT_GATE`),
  webhook de reembolso da Assiny, painel de alunos e da base, painel gerencial, legenda na foto,
  memória de chegada do WhatsApp com modo complementar, área Operação no /equipe e silêncio no
  WhatsApp (chave desligada) (08/10);
  Chatwoot v4.18.0-ce em `atendimento.` com a Crystal como robô e o canal do app ligado
  (`CHAT_TRANSPORT=chatwoot`, 06/10 à noite), base de alunos no Supabase. Situação e roteiros em `crystal-em-casa/`.

## Primeira coisa a fazer numa sessão nova

0. Se a sessão é continuação de outra conta, ler antes `CONTINUAR-EM-OUTRA-CONTA.md` (estado de 13/10,
   o que estava em andamento e a primeira mensagem a usar).
1. Conferir quais variáveis existem (sem imprimir valores):
   `env | grep -E 'CLOUDFLARE|CPANEL|STAPE|WP_APP|SUPABASE|HOSTINGER' | sed 's/=.*//'`
2. Com `CLOUDFLARE_API_TOKEN`: `scripts/cloudflare-degrau2.sh foto` e depois
   `scripts/cloudflare-degrau2.sh preparar` (simulação). Mostrar o resultado e
   aplicar com `--aplicar`. Tudo em `preparar` só age com a nuvem laranja.
3. Registrar cada rodada em `auditorias/<data>/` e atualizar o overview.
4. Pedido do dono (16/10): a cada passo, atualizar `CONTINUAR-EM-OUTRA-CONTA.md` e, ao fim de cada resposta,
   entregá-lo como arquivo baixável (SendUserFile com `display: attach`).

## Regras que não mudam

- `server.crystalnowpp.com.br` (Stape, `35.199.71.234`) fica **sempre cinza**.
  Laranja nele derruba GTM, CAPI e o webhook de Purchase. `mail.` e `ftp.` também.
- **URL que responde 301 nunca recebe fbclid, utm ou gclid.** O LiteSpeed grava
  o 301 com a query de teste para todo mundo (aconteceu em 11/09).
- **Laranja só na janela 02:00–05:00 BRT**, com a vigia ligada e o time avisado.
  Rollback do degrau 2: `scripts/cloudflare-degrau2.sh cinza --aplicar`.
- Não mexer na zona da AZAN nem nos NS no Registro.br. Não seguir o "aponte
  seus DNS" da Hostinger nem ligar a integração Cloudflare do hPanel.
- Segredos só em variável de ambiente. Nunca em arquivo do repositório nem no chat.
- Não publicar nada no GTM: a migração não exige mudança lá.
- `painel.`, `editor.`, `webhook.`, `app.`, `api.` e `atendimento.` (VPS da Crystal) ficam
  **cinza** enquanto o Traefik emitir o certificado por HTTP. Laranja neles só
  depois da stack no ar, com decisão explícita. Não são a mesma Hostinger do
  site: é uma VPS, não o hPanel.
- Segredos do app na VPS (`/root/crystal/app/.segredos`): `ENCRYPTION_KEY`,
  `CPF_SALT` e `CRYSTAL_CHAVE_CIFRA` nunca mudam depois de o banco ter dado.
  O mesmo vale para o Chatwoot (`/root/crystal/atendimento/.segredos`):
  `SECRET_KEY_BASE` e as três `ACTIVE_RECORD_ENCRYPTION_*`.
- A nossa Crystal (`app_crystal`) não tem rota pública; a chave do OpenRouter vai só
  para o `crystal.env`, nunca para o `api.env`.
  **Exceção autorizada pelo dono em 17/12/2026:** a MESMA chave do OpenRouter da Crystal também fica no serviço da API,
  como `TRANSCRIPTION_API_KEY`, para a transcrição de áudio (decisão dele, contra a recomendação de uma chave separada
  com limite). Trocar a chave da Crystal exige trocar esta junto, senão o áudio para. Ver item 223 do CONTINUAR.

## Segurança sempre (pedido em 29/09)

Toda mudança leva em conta ataque e malware, sem precisar pedir:

- Segredo nunca no chat, no repositório, em URL ou em log. Vazou, troca.
- Menor privilégio: token só com o escopo necessário, chave `service_role` só no
  servidor, função SQL em vez de acesso à tabela, webhook sempre assinado.
- Superfície mínima na VPS: só 22, 80 e 443 abertas; nada de porta de banco ou do
  Docker exposta; painéis (Portainer, n8n) com senha forte e 2FA onde houver.
  `painel.` (Portainer) só para IPs liberados: `bootstrap-vps.sh painel-restringir`.
- Atualização de segurança automática e bloqueio de força bruta no SSH
  (`bootstrap-vps.sh seguranca`); imagens com versão fixa, nunca `latest`.
- Backup fora da VPS (ransomware apaga o que está na máquina): R2 cifrado com age,
  chave privada só no Bitwarden, trava de 30 dias no bucket (`backup-fora-config`).
- Entrada de fora é sempre validada; nada de `curl | bash` de origem que não seja
  este repositório com commit fixo.
- 2FA em todas as contas: GitHub, Hostinger, Cloudflare, Supabase, OpenRouter,
  Resend, Bitwarden.

## Onde está cada coisa

| Caminho | O que é |
|---|---|
| `scripts/auditoria-so-leitura.sh` | Auditoria só GET/DNS. Rodar de fora: o proxy deste ambiente retermina TLS |
| `scripts/cloudflare-degrau2.sh` | Degrau 2 inteiro, com simulação, backup antes de gravar e rollback |
| `scripts/cloudflare-crystal-vps-dns.sh` | DNS da VPS da Crystal (`painel`, `editor`, `webhook`, cinza). `conferir` roda sem token |
| `crystal-em-casa/` | Frente do app: guia e stacks da agência, situação da VPS |
| `crystal-em-casa/stacks-app/` | Stack do app web (`LFcrystal766/crystal-web-chat`) na VPS, subida pelo `bootstrap-vps.sh app-subir`, e o Portainer restrito (`painel-restringir`) |
| `crystal-em-casa/publicar-prd.md` | Roteiro de publicação das 3 etapas do PRD na VPS: comandos, tags, conferência em aparelho, volta |
| `crystal-em-casa/stacks-app/20-atendimento.yaml` | O nosso Chatwoot (no lugar do LendChat) em `atendimento.`, com a Crystal como robô: `atendimento-subir`, `atendimento-configurar`, `app-canal` |
| `crystal-em-casa/n8n/compra-assiny.json` | Fluxo do nosso n8n: compra da Assiny → `app_compras.sql` no Supabase → app liberado, boas-vindas e reembolso |
| `auditorias/<data>/` | Evidências de cada rodada |
| `pedidos/` | Chamado da AZAN e prompt do Cowork |
| `artefato/` | Cópia do plano e o overview |

## O que existe fora deste repositório

As sessões "TASK-DNS-001" e "DNS-002" (18 a 21/09) fizeram o degrau 1 a partir
do MacBook, na pasta `hospedagem-crystal-dns` (6 scripts, linha de base de 45
páginas, commit `c437fa3`). Ela não está no GitHub. Se aparecer, conciliar com
`scripts/cloudflare-degrau2.sh` antes de usar os dois.
