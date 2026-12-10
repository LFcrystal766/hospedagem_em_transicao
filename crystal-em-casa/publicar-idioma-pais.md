# Publicar: idioma e país no primeiro acesso + Enquetes de volta (02/12/2026)

> **NÃO USAR MAIS (10/12/2026). Fica só como histórico.** A `sha-0b9a409` não conhece a Crystal 3.0: publicada em
> 07/12, mandou todos os clientes para o motor antigo por dois dias e apagou variáveis postas à mão no serviço. O que
> está no ar desde 09/12 é a `main` do app, que já tem idioma e país. A volta para `sha-7e9de25` descrita abaixo também
> não vale. Regras de publicação: `CLAUDE.md` do app, seção "Antes de publicar"; resumo no item 218 do
> `CONTINUAR-EM-OUTRA-CONTA.md`.

- **Versão:** branch `painel/espanhol`, imagem **`sha-0b9a409`** (commit `0b9a409`).
- **Pedido do dono (01–02/12):** quem entra no app pela primeira vez escolhe o idioma que fala e, em seguida, o país
  onde mora. Quem já está no app segue em português e não vê nada novo.
- **O que tem:**
  - tudo da `sha-2b645e9` (Enquetes, enviar Mensagem sem código por e-mail, /reset, formulário depois da compra);
  - a tela nova de idioma e país, **desligada de fábrica**.
- **Substitui o roteiro `publicar-enquete-reset.md`:** esta versão já traz as Enquetes de volta. Não é preciso subir a
  `sha-2b645e9` antes.

## Antes (técnica)

- **Esta é a segunda versão do dia.** A primeira foi a `sha-3ba0577` (18:05 UTC). A `sha-0b9a409` é ela mais as
  correções pedidas pelo dono à noite. **Se a `sha-3ba0577` já subiu, é só subir esta por cima:** não tem migração
  nova, e o passo 0 passa a esperar `sha-3ba0577` no lugar de `sha-7e9de25`.
- **O que entrou a mais:**
  - a ficha do cliente (aba Resumo) mostra o idioma, o país e a data da escolha, ou que a tela ainda espera resposta;
  - conta criada antes de 15/10 nunca conta como primeiro acesso (antes dessa data o app não registrava a última
    atividade, então não dava para saber quem já usava);
  - a lista de países vale pelo que mostra, mesmo se a roda do iPhone antigo fechar sem avisar a troca;
  - painel › Mensagens em celular estreito (360 px): as opções "Mensagem na conversa" e "Só notificação" não passam
    mais da tela;
  - início: o botão "Conversa" travado ganhou folga com a letra Grande.
- **Imagens:** `imagens-vps` run 46977637989 (02/12, 21:44 UTC).
- **Conferido aqui:** lint; tipos; 501 testes do pacote comum, 2.816 da API e 3.016 do web; 6 testes num Postgres 16
  de verdade; no navegador, a tela de idioma no Chrome **e no motor do Safari (iPhone 15 simulado)**, os testes de mídia
  nos dois e os quatro de layout.
- **As 18 falhas antigas do GitHub:**
  - 14 eram de mídia e só aconteciam no GitHub: o teste de navegador rodava sem o `ffmpeg`, que a API usa para ler
    áudio e vídeo. Não era defeito do app (a imagem de produção sempre teve o `ffmpeg`). O pacote entrou no teste;
  - 4 eram de layout e foram corrigidas (os dois últimos itens da lista acima).
- **CI (run 46977621953, fechado em 02/12 às 22:57 UTC): tudo verde.** audit, tipos, lint, testes, e2e do login só
  com e-mail e o e2e completo: 514 passaram, 0 falharam, 58 pulados. As 18 falhas antigas sumiram.
- **Pode subir.**

## O que muda para o cliente

- **Com a chave desligada (como sobe):** nada.
- **Com a chave ligada:**
  - o cliente que abre o app pela primeira vez vê, logo depois de entrar, "Escolha o seu idioma" (Português ou
    Español) e depois "Em que país você mora?";
  - o país da compra já vem marcado, quando a base sabe; o cliente pode trocar. Sem ele, a lista abre em "Escolha o
    país" (o idioma do celular não marca país: celular em inglês na Argentina marcaria Estados Unidos);
  - depois da escolha, o app segue como hoje (início, tutorial, perfil);
  - quem já tinha aberto o app antes de a chave ligar nunca vê a tela.
- **O que ainda NÃO muda:** as telas do app e a Crystal continuam em português para todos. A escolha fica guardada na
  conta. Telas em espanhol e a Crystal respondendo em espanhol são as fases seguintes do plano "Crystal em Espanhol".

## Banco

- **Uma migração nova, só aditiva:** `yip1_01_idioma_pais`. Quatro colunas vazias em `users` (`idioma`, `pais`,
  `idioma_pais_pedido_em`, `idioma_pais_em`). Nenhuma linha existente muda.
- O `app-subir` aplica a migração sozinho. Por isso o **backup vem antes**, e só depois de o backup terminar.
  - A migração espera no máximo 5 segundos pela tabela de contas. Se algo a estiver segurando (um backup ainda
    rodando), ela falha inteira e nada muda. Se o `app-subir` parar com erro de migração, **pare** e mande a saída
    para o Claude.
- **Supabase:** nada a aplicar. A tela lê o país da compra pela função `app_cliente_local`, que já existe desde 30/11.

## Subir (no terminal da VPS, um por vez)

**0. Conferir o que está no ar.** Têm de aparecer os três serviços em `sha-7e9de25` (ou os três em `sha-3ba0577`, se
a primeira versão do dia já subiu). Se aparecer outra tag em qualquer
um deles, **pare** e mande a saída para o Claude:

```bash
cd /root
bash bootstrap-vps.sh app-status
```

**1. Superadmin com a lista inteira.** Em 20/11 a lista ficou só com a `marketing@`. Grave os três e-mails, separados
por vírgula e sem espaço: o da Letícia, o de equipe do Luiz e o da `marketing@`. O e-mail de equipe do Luiz não fica
neste repositório, que é público: está na conversa com o Claude.

```bash
bash bootstrap-vps.sh app-definir SUPERADMIN_EMAILS
grep '^SUPERADMIN_EMAILS=' /root/crystal/app/.externos
```

- Tem de aparecer a linha com os três.

**2a. Se o disco estiver cheio (aconteceu em 03/12: o backup parou com "no space left on device" e o `app-subir`
com "não baixou"), libere espaço antes.** Os backups do banco do app ficam 14 dias na VPS, cerca de 3,6 GB cada. A
cópia de fora (R2) guarda os mesmos arquivos. O primeiro comando só lista o que sairia; o segundo apaga os com mais de
3 dias; o terceiro mostra o espaço:

```bash
find /root/crystal/backups -maxdepth 1 -name 'crystal_web_chat-*.sql.gz' -mtime +3 | sort
find /root/crystal/backups -maxdepth 1 -name 'crystal_web_chat-*.sql.gz' -mtime +3 -delete
df -h /
```

**2. Espaço em disco, backup e subida.** O disco estava em 92,6% em 28/11. O backup ocupa cerca de 3,6 GB: se o
primeiro comando mostrar menos de 8 GB livres, **pare** e mande a saída para o Claude.

```bash
df -h /
bash bootstrap-vps.sh backup
REF=97b5ad29d2b998163bc31654cbc2c00aa8017d7e bash bootstrap-vps.sh app-subir sha-0b9a409
```

**3. Passo da memória (sempre, depois de cada `app-subir`).**

```bash
docker service update --limit-cpu 1 --limit-memory 2560M --env-add NODE_OPTIONS=--max-old-space-size=2048 crystal_app_app_crystal
docker service update --limit-memory 2048M --env-add NODE_OPTIONS=--max-old-space-size=1536 crystal_app_app_api
docker service inspect crystal_app_app_crystal crystal_app_app_api --format '{{.Spec.Name}} {{.Spec.TaskTemplate.Resources.Limits.MemoryBytes}}'
```

- **Certo:** `crystal_app_app_crystal 2684354560` e `crystal_app_app_api 2147483648`.

**4. Conferir.**

```bash
bash bootstrap-vps.sh app-status
curl -s https://api.crystalnowpp.com.br/auth/modo
docker exec $(docker ps -qf name=crystal_app_app_postgres | head -1) psql -U crystal -d crystal_web_chat -c "select count(*) as contas, count(idioma) as com_idioma from users;"
```

- **Certo:**
  - os três serviços em `sha-0b9a409`;
  - `"cpf":false` na linha do `curl`;
  - a última consulta responde sem erro, com `com_idioma` em `0` (a coluna existe e está vazia).

## Ligar a tela (no painel, depois de subir)

Em **Configurações › Produto › Idioma e país no primeiro acesso**. São três posições:

1. **Desligado** (como sobe): ninguém vê a tela.
2. **Teste (só a equipe):** cada conta da equipe vê a tela uma vez, ao abrir o app (o endereço do app, não o painel).
   Cliente nenhum vê. Use para conferir no iPhone.
3. **Ligado:** o cliente que entra pela primeira vez passa a ver. Vale na hora, sem reiniciar nada. O painel pede a
   palavra LIGAR e o código por e-mail. Teste e Desligado gravam direto.

- **Ordem sugerida:** Teste → conferir no iPhone → Ligado.
- **Para desligar:** volte a chave para Desligado. A tela some para todos na próxima abertura do app. As escolhas já
  feitas ficam guardadas.

## Conferir depois (no celular)

1. **Painel › Mensagens:** a seção Enquetes aparece, com as enquetes antigas e o placar.
2. **Configurações › Produto:** o campo "Idioma e país no primeiro acesso" aparece, em Desligado.
3. **Em Teste, abrindo o app com a conta da equipe:** aparece "Escolha o seu idioma"; depois de escolher o país, entra
   no início normal; fechando e abrindo de novo, a tela não volta.
   - No iPhone, confira a lista de países: abrir, rolar, escolher o primeiro da lista (Argentina) e tocar em OK. O
     teste automático roda no Chrome e no motor do Safari, e a tela já se protege se a roda fechar sem avisar a troca;
     ainda assim, vale olhar uma vez no aparelho.
4. **Depois de Ligado:** uma compra nova, no primeiro acesso, vê a tela.
5. **Depois que um cliente escolher:** Painel › Clientes › ficha dele › aba Resumo mostra a linha "Idioma e país"
   (a ficha é só de cliente; a conta da equipe usada no Teste não tem ficha).

## Ver as escolhas (VPS, só leitura)

```bash
docker exec $(docker ps -qf name=crystal_app_app_postgres | head -1) psql -U crystal -d crystal_web_chat -c "select idioma, pais, count(*) from users where idioma_pais_em is not null group by 1, 2 order by 3 desc;"
```

- `ZZ` no país quer dizer "Outro país".

## Volta

- **Só a tela:** chave em Desligado, no painel. Não precisa de terminal.
- **Para a `sha-3ba0577`** (se ela já estava no ar; fica sem as correções da noite): `app-subir sha-3ba0577` e o passo
  da memória.
- **A versão inteira, para a `sha-7e9de25`** (fica sem as Enquetes e sem a tela):
  `REF=97b5ad2… bash bootstrap-vps.sh app-subir sha-7e9de25` e o passo da memória.
- **Sem volta de banco:** as quatro colunas novas podem ficar; a versão anterior não as lê.
  - **Nunca tirar as colunas com esta versão no ar.** Ela lê as quatro em toda conta: sem elas, todo mundo cai em
    erro. Se um dia for preciso tirar, a ordem está no arquivo da migração (primeiro a versão anterior nos três
    serviços, depois as colunas).
