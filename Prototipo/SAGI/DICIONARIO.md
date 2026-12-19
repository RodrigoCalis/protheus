# Integração Protheus x SAGI / ECOTEC — Dicionário, parâmetros e configuração

Checklist do que deve ser criado **manualmente no Configurador (SIGACFG)** e no `appserver.ini`
para a integração SAGI / ECOTEC (MIT044). Registre nas colunas **Status / Criado em / Obs.** o que
foi efetivamente criado em cada ambiente.

- Referências: [MIT044](../../docs/MIT044-Integracao-Protheus-SAGI-ECOTEC.md) (§3 — dicionário),
  [Design](../../docs/plans/2026-10-06-integracao-sagi-ecotec-design.md).
- Legenda de status: `[ ]` pendente · `[x]` criado · `[-]` não aplicável / substituído (explicar em Obs.).

| Ambiente | Responsável | Data | Obs. |
|---|---|---|---|
| Homologação | | | |
| Produção | | | |

---

## 1. Tabela ZZ3 — De/Para Filiais SAGI

> **28/10/2026:** o SAGI **não usa mais** a ZZ3 — a empresa/filial vem no header `tenantID` da
> requisição REST. A tabela permanece apenas como fallback da filial informada pelo ECOTEC
> (`Z5_FILIAL` que não exista no SM0).

### 1.1 SX2

| Item | Valor | Status | Criado em | Obs. |
|---|---|---|---|---|
| Alias | `ZZ3` | [ ] | | |
| Descrição | `De/Para Filiais SAGI` | [ ] | | |
| Modo (empresa/unidade/filial) | **Compartilhado** — `C` / `C` / `C` | [ ] | | |
| `X2_UNICO` | `ZZ3_FILIAL+ZZ3_FILSAG` | [ ] | | |

### 1.2 SX3

| Campo | Tipo | Tam | Título | Obrig. | Browse | Obs. | Status | Criado em | Obs. ambiente |
|---|---|---|---|---|---|---|---|---|---|
| `ZZ3_FILIAL` | C | 4 | Filial | | | Campo padrão de filial | [ ] | | |
| `ZZ3_FILPRO` | C | 4 | Filial Protheus | Sim | Sim | F3 `DLB`; Valid `ExistCpo("SM0", cEmpAnt+M->ZZ3_FILPRO)` | [ ] | | |
| `ZZ3_FILSAG` | C | 20 | Filial SAGI | Sim | Sim | Código da filial no SAGI | [ ] | | |

### 1.3 SIX

| Ordem | Chave | Status | Criado em | Obs. |
|---|---|---|---|---|
| 1 | `ZZ3_FILIAL+ZZ3_FILPRO` | [ ] | | |
| 2 | `ZZ3_FILIAL+ZZ3_FILSAG` | [ ] | | |

---

## 2. Tabela ZZ0 — Monitor de Integração

### 2.1 SX2

| Item | Valor | Status | Criado em | Obs. |
|---|---|---|---|---|
| Alias | `ZZ0` | [ ] | | |
| Descrição | `Monitor Integracao SAGI` | [ ] | | |
| Modo (empresa/unidade/filial) | **Exclusivo** — `E` / `E` / `E` | [ ] | | |
| `X2_UNICO` | `ZZ0_FILIAL+ZZ0_ID` | [ ] | | |

> Se a ZZ0 **já existir** no ambiente (MIT044 §6 item 12 — possível uso pela integração de
> cadastros Protheus → SAGI), **não recriar**: conferir estrutura e registrar divergências em Obs.

### 2.2 SX3

**Todos os campos não editáveis (visual)** — a tela do monitor é somente consulta; a gravação é
feita por código (API / Job).

| Campo | Tipo | Tam | Dec | Título | Obs. | Status | Criado em | Obs. ambiente |
|---|---|---|---|---|---|---|---|---|
| `ZZ0_FILIAL` | C | 4 | | Filial | Campo padrão de filial | [ ] | | |
| `ZZ0_ID` | C | 32 | | ID | Gravado como `FWUUIDV4()` **sem hífens** (32 caracteres) | [ ] | | |
| `ZZ0_OPER` | C | 20 | | Operação | `INCLUSAO` (nesta fase) / `ALTERACAO` | [ ] | | |
| `ZZ0_DTINC` | D | 8 | | Data Inclusão | `dDataBase` | [ ] | | |
| `ZZ0_HRINC` | C | 5 | | Hora Inclusão | `Left(Time(),5)` | [ ] | | |
| `ZZ0_DTPROC` | D | 8 | | Data Processamento | Preenchido pelo Job | [ ] | | |
| `ZZ0_HRPROC` | C | 5 | | Hora Processamento | Preenchido pelo Job | [ ] | | |
| `ZZ0_ENTIDA` | C | 3 | | Entidade | `SC7` / `SC5` (ECOTEC: conforme `Z5_MODNF`; em branco para tipo sem processamento implementado) | [ ] | | |
| `ZZ0_DOCTO` | C | 20 | | Documento | Chave de negócio do registro | [ ] | | |
| `ZZ0_CLIFOR` | C | 60 | | Clie / For | Tag `clifor` do cabeçalho do JSON (SAGI). Visual (`X3_VISUAL = V`); gravado pelo `SagiFila:Enfileirar` | [ ] | | |
| `ZZ0_TPPEDI` | C | 12 | | Clie / For | Tag `tipoped` do cabeçalho do JSON (SAGI). Visual (`X3_VISUAL = V`); gravado pelo `SagiFila:Enfileirar` | [ ] | | |
| `ZZ0_STATUS` | C | 1 | | Status | CBox: `I=Integrado;P=Pendente;E=Erro;R=Reprocessar` | [ ] | | |
| `ZZ0_JSON` | M | 10 | | Arquivo Json | Payload recebido | [ ] | | |
| `ZZ0_LOGRET` | M | 10 | | Log retorno | Mensagem de sucesso / erro do ExecAuto | [ ] | | |
| `ZZ0_ORIGEM` | C | 15 | | Origem | `SAGI` / `ECOTEC` (/`PROTHEUS`) | [ ] | | |
| `ZZ0_USER` | C | 25 | | Usuário | `cUserName` | [ ] | | |
| `ZZ0_TENTAT` | N | 3 | 0 | Tentativas | Incrementado pelo Job em erro | [ ] | | |

### 2.3 SIX

| Ordem | Chave | Status | Criado em | Obs. |
|---|---|---|---|---|
| 1 | `ZZ0_FILIAL+ZZ0_ID` | [ ] | | |
| 2 | `ZZ0_FILIAL+ZZ0_STATUS+DTOS(ZZ0_DTINC)+ZZ0_HRINC` | [ ] | | |

---

## 3. Campos customizados em SC7 e SC5

### 3.1 SX3

Todos com contexto **Real** e **editáveis** (X3_VISUAL = A, sem X3_WHEN restritivo), preenchidos pela integração.

> **Nota:** Campos visuais/bloqueados podem ser ignorados ou recusados pelo ExecAuto (MATA121/MATA410); a proteção contra alteração manual, se desejada, deve ser feita depois de validada a gravação em homologação.

| Campo | Tipo | Tam | Título | Contexto | Obs. | Status | Criado em | Obs. ambiente |
|---|---|---|---|---|---|---|---|---|
| `C7_ZZORDEM` | C | 20 | Ord. Pesagem | Real | Editável (X3_VISUAL = A, sem X3_WHEN restritivo) | [ ] | | |
| `C7_ZZTICKE` | C | 20 | Ticket Pesag. | Real | Editável (X3_VISUAL = A, sem X3_WHEN restritivo) | [ ] | | |
| `C7_ZZLOG` | C | 200 | Log Integr. | Real | Editável (X3_VISUAL = A, sem X3_WHEN restritivo) | [ ] | | |
| `C5_ZZCONT` | C | 20 | Contrato SAGI | Real | Editável (X3_VISUAL = A, sem X3_WHEN restritivo). ECOTEC pode enviar lista (`7781, 8377`); lista maior que o campo gera erro no registro | [ ] | | |
| `C5_ZZMED` | C | 20 | Medicao SAGI | Real | Editável (X3_VISUAL = A, sem X3_WHEN restritivo) | [ ] | | |
| `C5_ZZLOG` | C | 200 | Log Integr. | Real | Editável (X3_VISUAL = A, sem X3_WHEN restritivo) | [ ] | | |

### 3.2 SIX (índices de duplicidade — usados pelo Job via SQL)

| Tabela | Nickname | Chave | Status | Criado em | Ordem gerada | Obs. |
|---|---|---|---|---|---|---|
| SC7 | `SAGIORD` | `C7_FILIAL+C7_ZZORDEM+C7_ZZTICKE` | [ ] | | | |
| SC5 | `SAGIMED` | `C5_FILIAL+C5_ZZCONT+C5_ZZMED` | [ ] | | | |

### 3.3 Conferências no ambiente (preencher)

| Item | Esperado | Valor encontrado | Status | Obs. |
|---|---|---|---|---|
| `C5_XPEDEMB` existe | Sim (usado nos PEs de Faturamento: `M410ALOK`, `MTA440C9`, `MTA450I`, `MTA456L`) | Tipo: ___ Tam: ___ | [ ] | |
| Tamanho real de `C7_ITEM` | (verificar no SX3) | Tam: ___ | [ ] | Usado pelo Job para numerar itens do PC |
| Tamanho real de `C6_ITEM` | (verificar no SX3) | Tam: ___ | [ ] | Usado pelo Job para numerar itens do PV |
| `X3_RELACAO` de `C5_NUM` e `C7_NUM` | GetSXENum? — anotar | Conteúdo: ___ | [ ] | Impacta a numeração (possível salto de número por pedido) |

---

## 4. Parâmetros (SX6)

| Parâmetro | Tipo | Conteúdo inicial | Descrição | Status | Criado em | Conteúdo homolog. | Conteúdo produção |
|---|---|---|---|---|---|---|---|
| `MV_ZZSGCND` | C | `001` (**definir com o cliente**) | Cond. pagto padrão do PC SAGI quando `A2_COND` vazio | [ ] | | | |
| `MV_ZZTENTA` | N | `3` | Tentativas antes de o registro ZZ0 ficar em `E` (já usado pela `SagiFila`) | [ ] | | | |
| `MV_ZZPVLOC` | C | `01` | Armazém (`C6_LOCAL`) dos itens do PV (já usado pelo `SagiPedVenda`) | [ ] | | | |
| `MV_ZZECURL` | C | `https://apiecotecgestao.ecoprimos.com.br:37999` | Host da API ECOTEC. **Criado com conteúdo vazio desabilita a importação** | [ ] | | | |
| `MV_ZZECPTH` | C | `/1.0.0/api/gestaocacamba/sagi/integracao-medicao-nfs` | Path do recurso de medições (POST) | [ ] | | | |
| `MV_ZZECLOG` | C | `integracao.protheus` | Header `x-access-login` | [ ] | | | |
| `MV_ZZECTOK` | C | `Z3VzdGF2by5hZm9uc286R2Vla2VyQDc4OQ==` | Header `x-access-token` (se > 250 caracteres, avaliar outra origem) | [ ] | | | |
| `MV_ZZECSEN` | C | `protheus` | Header `x-access-senha` | [ ] | | | |
| `MV_ZZECCND` | C | (vazio) | Cond. pagto do PV ECOTEC quando `A1_COND` do cliente vazio (sem os dois → `E`) | [ ] | | | |
| `MV_ZZECNAT` | C | (vazio) | Natureza do PV ECOTEC quando `A1_NATUREZ` do cliente vazio | [ ] | | | |
| `MV_ZZECTES` | C | (vazio = usa `B1_TS` do produto) | TES dos itens do PV ECOTEC (sem TES → `E`) | [ ] | | | |

> Os parâmetros ECOTEC são lidos com `SuperGetMV` + `AllTrim` e têm **valor default no fonte**
> (`SagiConfig`): sem o parâmetro no SX6, vale o default da tabela. Criar o parâmetro só é necessário
> para mudar o valor (ex.: outra URL em homologação, credenciais diferentes, ou vazio para desabilitar).
> **Atenção:** se `MV_ZZECPTH` já existir no SX6 do ambiente, o conteúdo dele prevalece sobre o default:
> atualize-o para o novo path (`integracao-medicao-nfs`). O `UPDSAGI` cria `MV_ZZECURL` e `MV_ZZECPTH`
> com conteúdo vazio, então ambos precisam ser preenchidos nos ambientes em que ele foi executado.

---

## 5. appserver.ini (homologação)

### 5.1 Jobs da integração (empresa/filial por parâmetro)

São três rotinas independentes:

| Job | Faz | Schedule (rotina) | Job no appserver.ini (`Main`) | Menu | Semáforo |
|---|---|---|---|---|---|
| `SAGIJOB` | processa a fila ZZ0 de origem `SAGI` | `SSAGIJOB` | `U_JSAGIJOB` | — | empresa + filial |
| `ECOTECJOB` | **só importa**: POST na API ECOTEC → grava cada `PEDIDO` na ZZ0 (origem `ECOTEC`, status `P`) | `SECOTECJOB` | `U_JECOTECJOB` | — | **empresa** (grava a ZZ0 de todas as filiais) |
| `processaEcotec` | processa a fila ZZ0 de origem `ECOTEC` da filial → PV (MATA410) | `SPRCECOTEC` | `U_JPRCECOTEC` | `U_PRCECOTEC` | empresa + filial |

> **ECOTECJOB:** basta **um** Job/agendamento por empresa (a API devolve as medições de todas as
> filiais e cada uma é gravada na ZZ0 da filial do `Z5_FILIAL`). **processaEcotec:** um por filial,
> como o `SAGIJOB`.

Não existe seção própria da integração no ini. Cada Job é configurado **individualmente**, com
empresa e filial passadas por parâmetro (sem elas o Job aborta e loga
`Empresa/Filial nao informadas nos parametros do Job/Schedule`). Duas formas:

- **Schedule** (SIGACFG): rotinas `SSAGIJOB` / `SECOTECJOB`, com a empresa/filial do agendamento — ver §6.
- **Job no appserver.ini** (um bloco por Job e empresa/filial):

> **Um Job/agendamento por filial:** cada execução lê **somente** a ZZ0 da filial em que roda
> (`ZZ0_FILIAL = FWxFilial("ZZ0")`). Toda filial que recebe registros (filiais enviadas pelo SAGI no
> header `tenantID` e filiais `Z5_FILIAL` do ECOTEC) precisa do seu Job.


```ini
[SAGIJOB_01]
Main=U_JSAGIJOB
Environment=<ambiente>
nParms=2
Parm1=01
Parm2=0101
RefreshRate=300

[ECOTECJOB_01]
Main=U_JECOTECJOB
Environment=<ambiente>
nParms=2
Parm1=01
Parm2=0101
RefreshRate=300

[PRCECOTEC_01]
Main=U_JPRCECOTEC
Environment=<ambiente>
nParms=2
Parm1=01
Parm2=0101
RefreshRate=300

[OnStart]
Jobs=SAGIJOB_01,ECOTECJOB_01,PRCECOTEC_01
RefreshRate=300
```

> Com `MV_ZZECURL` criado **vazio**, o `ECOTECJOB` não chama a API (loga "ECOTEC desabilitado").
> O `processaEcotec` continua processando o que já estiver na fila.

| Item | Status | Configurado em | Valores usados / Obs. |
|---|---|---|---|
| Job/agendamento configurado em homologação (empresa/filial) | [ ] | | |
| Job/agendamento configurado em produção (empresa/filial) | [ ] | | |

### 5.2 REST TLPP — porta 8143

Modelo **a validar com a infraestrutura** / TDN "REST TLPP - Configuração":

```ini
[HTTPV11]
Enable=1
Sockets=HTTPREST

[HTTPREST]
Port=8143
URIs=HTTPURI
Security=0        ; decisão D5: sem autenticação. ATENÇÃO: vale para TODOS os endpoints deste socket

[HTTPURI]
URL=/rest
PrepareIn=01
Instances=1,2
```

> **Empresa/filial (28/10/2026):** o SAGI envia o header `tenantID: <empresa>,<filial>` (ex.: `01,0501`)
> e o REST prepara o ambiente nessa empresa/filial; a ZZ0 é gravada nessa filial. Toda empresa que o
> SAGI usar precisa estar habilitada no `PrepareIn` (ex.: `PrepareIn=01,02` ou `All`).
>
> **Atenção:** se a `AGENDAMENTOTMS` já usa a mesma porta/socket com autenticação, `Security=0`
> a deixaria aberta. Confirmar com a infra antes (alternativa: socket/porta dedicada para o SAGI).

| Item | Status | Configurado em | Obs. |
|---|---|---|---|
| Confirmado com a infra se a porta/socket é compartilhada com `AGENDAMENTOTMS` | [ ] | | |
| Seções REST configuradas (homologação) | [ ] | | Porta / socket efetivos: |
| AppServer reiniciado e endpoint `/rest` respondendo | [ ] | | |

---

## 6. Menus e Schedule (após Tasks 2/10/11)

Só cadastrar depois que as rotinas estiverem compiladas no RPO.

| Item | Detalhe | Status | Criado em | Obs. |
|---|---|---|---|---|
| Menu `U_ZZ3CAD` (De/Para Filiais — usado só como fallback da filial do ECOTEC) | SIGAFAT e SIGACOM → Atualizações | [ ] | | |
| Menu `U_ZZ0MON` (Monitor Integração SAGI) | SIGAFAT e SIGACOM → Atualizações | [ ] | | |
| Schedule rotina `SSAGIJOB` (ou Job `U_JSAGIJOB` no appserver.ini) | Recorrência sugerida: 5 min. Empresa/filial obrigatórias; **um agendamento por filial** (o Job só lê a ZZ0 da própria filial) | [ ] | | |
| Schedule rotina `SECOTECJOB` (ou Job `U_JECOTECJOB` no appserver.ini) | Importação API ECOTEC → ZZ0. Empresa/filial obrigatórias; **um agendamento por empresa** (semáforo por empresa) | [ ] | | |
| Menu `U_PRCECOTEC` (Processar fila ECOTEC) | SIGAFAT → Atualizações (ou Miscelânea) | [ ] | | |
| Schedule rotina `SPRCECOTEC` (ou Job `U_JPRCECOTEC` no appserver.ini) | Processamento da fila ECOTEC → PV. Empresa/filial obrigatórias; **um agendamento por filial** (só lê a ZZ0 da própria filial). Agendar após o `SECOTECJOB` | [ ] | | |
