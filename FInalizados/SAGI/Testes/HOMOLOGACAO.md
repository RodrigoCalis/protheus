# Homologação — Integração Protheus x SAGI / ECOTEC

Roteiro de homologação ponta a ponta (MIT044). Registrar resultado **OK/NOK** e a evidência
(print, trecho do `console.log`, nº do pedido, `ZZ0_ID`) em cada linha.

- Referências: [DICIONARIO.md](../DICIONARIO.md) · [MIT044](../../../docs/MIT044-Integracao-Protheus-SAGI-ECOTEC.md) ·
  [Design](../../../docs/plans/2026-10-06-integracao-sagi-ecotec-design.md)
- **Situação em 07/10/2026:** todo o código foi escrito e revisado, mas **nada foi compilado nem executado**
  (sem acesso ao AppServer). A primeira compilação é parte desta homologação — ver
  [Riscos a confirmar](#5-riscos-a-confirmar-na-compilação--homologação).
- ⚠️ Rodar **somente em base de homologação**: várias suítes e cenários incluem pedidos reais.

| Ambiente | Executado por (Key User / Analista) | Data | Build AppServer / RPO | Obs. |
|---|---|---|---|---|
| Homologação | | | | |

---

## 1. Pré-requisitos

| # | Item | Como conferir | OK? |
|---|---|---|---|
| P1 | Dicionário criado conforme [DICIONARIO.md](../DICIONARIO.md): ZZ0, ZZ3, campos `C7_ZZ*`/`C5_ZZ*`, índices `SAGIORD`/`SAGIMED` | SIGACFG / `X3_` / `SIX` | [ ] |
| P2 | Campos `C7_ZZORDEM`, `C7_ZZTICKE`, `C7_ZZLOG`, `C5_ZZCONT`, `C5_ZZMED`, `C5_ZZLOG` **editáveis** (`X3_VISUAL = A`, sem `X3_WHEN` restritivo) | SX3 — senão o ExecAuto ignora/recusa (cenário 20) | [ ] |
| P3 | `X3_RELACAO` de `C5_NUM` e `C7_NUM` anotado (usa `GetSXENum`?) | SX3 — explica salto de numeração (cenário 18) | [ ] |
| P4 | Jobs/agendamentos com empresa/filial nos parâmetros (`SSAGIJOB`/`SECOTECJOB`/`SPRCECOTEC` no Schedule ou `U_JSAGIJOB`/`U_JECOTECJOB`/`U_JPRCECOTEC` com `Parm1=01`/`Parm2=0101`) | Sem eles o Job aborta com "Empresa/Filial nao informadas..." (ver DICIONARIO.md §5.1) | [ ] |
| P5 | REST TLPP configurado na porta 8143 (`[HTTPV11]`/`[HTTPREST]`/`[HTTPURI]`, `Security=0`) e AppServer reiniciado | `GET /rest/WSSAGI/PING` (cenário 14) | [ ] |
| P6 | Confirmado com a infra que `Security=0` não abre a `AGENDAMENTOTMS` (mesmo socket?) | Ver DICIONARIO.md §5.2 | [ ] |
| P7 | REST aceita o header `tenantID` (`"empresa,filial"`, ex.: `01,0501`) para as empresas/filiais que o SAGI vai usar (empresas habilitadas no `PrepareIn`) e há um Job `SAGIJOB` em cada uma dessas filiais. A ZZ3 (`U_ZZ3CAD`) **não** é usada pelo SAGI — só como fallback do `Z5_FILIAL` do ECOTEC | cenários 5 e 14 | [ ] |
| P8 | Parâmetros: `MV_ZZSGCND` (condição padrão do PC). ECOTEC (default no fonte, criar só para mudar): `MV_ZZECURL` (criar **vazio** para desabilitar a importação), `MV_ZZECPTH`, `MV_ZZECLOG`, `MV_ZZECTOK`, `MV_ZZECSEN`, `MV_ZZECCND`, `MV_ZZECNAT`, `MV_ZZECTES` | SX6 / DICIONARIO.md §4 | [ ] |
| P8a | Clientes das medições ECOTEC cadastrados no SA1 com o **CNPJ** (`A1_CGC`) e com `A1_COND` (ou `MV_ZZECCND`); produtos `SV*` no SB1 com `B1_TS` (ou `MV_ZZECTES`) | SA1 / SB1 | [ ] |
| P8b | Servidor do AppServer alcança `https://apiecotecgestao.ecoprimos.com.br:37999` (firewall / SSL) | `curl` a partir do servidor | [ ] |
| P9 | Defines `TST_*` no topo de `SagiTestes.tlpp` ajustados à base (empresa, filial, fornecedor, cliente, produtos, TES, condição, natureza) | Fornecedor `TST_FORNECE` precisa ter `A2_COND` ou `MV_ZZSGCND` preenchido | [ ] |
| P10 | Cadastros dos payloads de exemplo (`payload_pc.json`, `payload_pv.json`) existentes: fornecedor/cliente `000001/01`, produtos `MP0001`/`PA001`, TES `501`, condição `001`, natureza `10101` | Ajustar os JSONs se a base usar outros códigos | [ ] |
| P11 | TDS-VSCode encontra os includes TLPP — o VS Code mostrou **`C2090 File not found tlpp-core.th`** | Incluir na configuração de *includes* do TDS (servers.json / settings) a pasta de includes do mesmo build do AppServer que contém `tlpp-core.th` e `tlpp-rest.th` | [ ] |
| P12 | Schedules `SSAGIJOB`/`SECOTECJOB`/`SPRCECOTEC` e Jobs `U_JSAGIJOB`/`U_JECOTECJOB`/`U_JPRCECOTEC` **ainda não ativos** durante as suítes (o `LockByName` faria o ciclo do teste ser ignorado) | Ativar só no cenário 13 | [ ] |

---

## 2. Compilação

Compilar nesta ordem (dependências primeiro). Esperado: **sem erros**.

| Ordem | Fonte | Resultado | Obs. |
|---|---|---|---|
| 1 | `SagiUtil.tlpp` | | |
| 2 | `SagiConfig.tlpp` | | |
| 3 | `SagiFila.tlpp` | | |
| 4 | `EcotecClient.tlpp` | | |
| 5 | `SagiPedCompra.tlpp` | | |
| 6 | `SagiPedVenda.tlpp` | | |
| 7 | `SagiRest.tlpp` | | Se `tlpp-rest.th` não for encontrado, remover o include (ver riscos) |
| 8 | `SagiProcFila.tlpp` | | |
| 9 | `SAGIJOB.tlpp` | | |
| 10 | `ECOTECJOB.tlpp` | | |
| 11 | `processaEcotec.tlpp` | | |
| 12 | `ZZ3CAD.tlpp` | | MVC em `.tlpp` — ver riscos |
| 13 | `ZZ0MON.tlpp` | | MVC em `.tlpp` — ver riscos |
| 14 | `Testes/SagiTestes.tlpp` | | |

Após compilar: cadastrar menus `U_ZZ3CAD` / `U_ZZ0MON` / `U_PRCECOTEC` (DICIONARIO.md §6).

---

## 3. Suítes automatizadas

Executar via SmartClient → Programa inicial `U_<suite>` → ambiente de homologação, e ler o
`console.log` do AppServer. Cada asserção gera `  ok    : ...` ou `  FALHA : ...`; o fim esperado é
`[<suite>] OK - todos os testes passaram`.

| Suíte | O que testa | Efeito na base | Saída esperada | Resultado |
|---|---|---|---|---|
| `U_TSAGIUTL` | `LerPayload` (inclusive item não-objeto), `JsonStr`/`JsonNum`, `ChaveNegocio`, `ItemFormatado` (vazio, não numérico, `"00"` → sequência), `TextoLogPedido` (data `dd/mm/aaaa`) | nenhum | `[TSAGIUTL] OK - todos os testes passaram` | |
| `U_TSAGICFG` | De/Para ZZ3 (`FilialProtheus`, fallback do ECOTEC), `FilialEcotec`, `MV_ZZSGCND` | nenhum | `[TSAGICFG] OK - ...` | |
| `U_TSAGIFIL` | `Enfileirar` (ID 32 sem hífens, `P`, `INCLUSAO`, `HH:MM`), `Erro`, `Reprocessar` (só `E`), `Sucesso` | cria e **apaga** 1 registro ZZ0 de teste (só o próprio, conferido pelo ID) | `[TSAGIFIL] OK - ...` | |
| `U_TSAGIECO` | `Habilitado`/`Buscar` com `MV_ZZECURL` criado vazio; `Converter` (lista `PEDIDO`, descarta não-objeto), `Medicao`, `Contrato`, `ChaveDocto` (contrato longo preserva a medição), `Aprovada`, `ModeloNF`, `Entidade` | nenhum (não chama a API) | `[TSAGIECO] OK - ...` (sem `MV_ZZECURL` vazio, os 2 primeiros asserts são pulados) | |
| `U_TSAGIPC` | PC válido + campos ZZ, duplicidade, fornecedor inexistente, item repetido | ⚠️ **inclui 1 PC real** | `[TSAGIPC] OK - ...` | |
| `U_TSAGIPV` | PV válido + campos ZZ e `C5_XPEDEMB`, duplicidade, produto inexistente (erro do ExecAuto), item repetido | ⚠️ **inclui 1 PV real** | `[TSAGIPV] OK - ...` | |
| `U_TSAGIJOB` | Job SAGI: registro válido → `I`, JSON inválido → `E` (`TENTAT=1`) sem derrubar o lote, registro de origem `ECOTEC` **não** processado (continua `P`) | ⚠️ **inclui 1 PC real**, deixa 2 registros ZZ0 de teste (o de origem ECOTEC é apagado) e **processa toda a fila `P`/`R` de origem SAGI**. **Não rodar com o Schedule `SSAGIJOB` ativo** | `[TSAGIJOB] OK - ...` | |

---

## 4. Roteiro com o Key User

Envio via Postman ou `curl` (exemplo):

```bash
curl -i -X POST "http://<host>:8143/rest/WSSAGI/PEDIDOCOMPRA" \
     -H "Accept: application/json" \
     -H "tenantID: 01,0101" \
     -H "Content-Type: application/json; charset=utf-8" \
     --data-binary @payload_pc.json
```

> O JSON **não** traz `filial`: a empresa/filial de destino vem do header `tenantID` (`"empresa,filial"`).

"Processar fila" = Monitor `U_ZZ0MON` → Outras Ações → **Processar fila agora** (executa `SAGIJOB`, `ECOTECJOB` — importação — e o processamento ECOTEC; ou aguardar o Schedule).
Só a fila ECOTEC: menu `U_PRCECOTEC`. Só a importação ECOTEC: `U_ECOTECJOB` (ou o Job/Schedule).

| # | Cenário | Como | Esperado | Resultado (OK/NOK) | Evidência |
|---|---|---|---|---|---|
| 1 | PC (spec) | `curl` com `payload_pc.json` → Processar fila | 201 com `id`; ZZ0 `SAGI/SC7/P` → `I` + "Sucesso: Pedido SC7 <nº> gerado"; SC7 com `C7_ZZORDEM`/`C7_ZZTICKE`/`C7_ZZLOG` em todos os itens | | |
| 2 | PV produto (spec) | `curl` em `/PEDIDOVENDA` com `payload_pv.json` → Processar fila | 201; ZZ0 `SC5` → `I` + nº PV; SC5 com `C5_ZZCONT`/`C5_ZZMED`/`C5_ZZLOG`, `C5_LOJAENT` = loja | | |
| 3 | PV serviço ECOTEC (spec) | medição aprovada disponível na API → `U_ECOTECJOB` → menu `U_PRCECOTEC` | importação: ZZ0 `ECOTEC/SC5/P` na filial do `Z5_FILIAL`, `ZZ0_DOCTO` = `contrato/medicao`, `ZZ0_JSON` = JSON do `PEDIDO`; processamento: `I` + "Sucesso: Pedido SC5 <nº> gerado"; SC5 com cliente do CNPJ, `C5_ZZCONT`/`C5_ZZMED`, `C5_TIPO` = `Z5_TIPO`, `C5_ZOBSMED` = `Z5_OBSMEDIC`; SC6 com `C6_QTDVEN` = `Z6_QTDCOB`, `C6_PRCVEN` = `Z6_PRCUNIT`, `C6_ZMODNF` = `Z5_MODNF` | | |
| 3a | Reimportação ECOTEC | rodar `U_ECOTECJOB` de novo com a mesma medição na API | log "importados: 0 \| ignorados: n"; nenhum registro novo na ZZ0 | | |
| 3b | Medição não aprovada | API devolve `Z5_APROVADA = false` | log "Medicao ECOTEC <x> nao aprovada ..."; não grava ZZ0 (importa quando vier aprovada) | | |
| 3c | Cliente/TES ECOTEC | CNPJ inexistente no SA1; produto sem `B1_TS` e `MV_ZZECTES` vazio | `E` "Cliente com CNPJ ... nao cadastrado no SA1" / "TES nao definida para o produto ..."; nenhum PV | | |
| 3d | Z5_MODNF sem implementação | medição aprovada com `Z5_MODNF` diferente de `NFS` → `U_ECOTECJOB` → `U_PRCECOTEC` | importação grava a ZZ0 com `ZZ0_ENTIDA` em branco; processamento registra "Z5_MODNF '<x>' sem processamento implementado" e vai para `E` ao atingir `MV_ZZTENTA`; nenhum PV | | |
| 3e | Z5_MODNF ausente | medição aprovada sem `Z5_MODNF` | erro "Z5_MODNF nao informado: tipo de processamento nao definido"; nenhum PV | | |
| 3f | Vários contratos | `Z6_CONTRATO` = `7781, 8377` | PV com `C5_ZZCONT` = `7781, 8377`; `ZZ0_DOCTO` = `7781, 8377/<medição>`; reimportação não duplica. Lista com mais de 20 posições: erro "excede o tamanho do campo C5_ZZCONT", com a medição preservada no `ZZ0_DOCTO` | | |
| 3g | Preço inválido | `Z6_PRCUNIT` zerado ou ausente | erro "Preco unitario (Z6_PRCUNIT) invalido no item ..."; nenhum PV | | |
| 4 | JSON inválido | `payload_invalido.json` (sem `itens`) e um corpo malformado | 400 `{"erro":"Estrutura invalida..."}` / `"JSON invalido..."`; nada na ZZ0 | | |
| 5 | Filial pelo `tenantID` | `curl` com `payload_pc.json` e header `tenantID: 01,<filial>` (repetir com 2 filiais diferentes e uma inexistente) → Processar fila em cada filial | 201; ZZ0 gravada com `ZZ0_FILIAL` = filial do header; só o Job **dessa filial** gera o PC (SC7 na filial do header). Filial inexistente: anotar o retorno do REST (não deve gravar ZZ0 em filial errada). Payload antigo com `filial` no cabeçalho: a tag é ignorada | | |
| 6 | Duplicidade | reenviar o payload do cenário 1 → Processar fila | 201; Job → `E` "Duplicado: ja existe o pedido de compra <nº>..."; Reprocessar desse registro exibe o alerta de duplicidade | | |
| 7 | Sem condição | fornecedor sem `A2_COND` e `MV_ZZSGCND` vazio | `E` "Condicao de pagamento nao definida para o fornecedor ..." | | |
| 8 | Cadastro inválido | produto inexistente | `E` com mensagem do ExecAuto; `TENTAT=1` | | |
| 9 | Reprocessar | corrigir cadastro do cenário 8 → Reprocessar → Processar fila | `E` → `R` → `I`; Reprocessar recusa registro que não está em `E` | | |
| 10 | Concorrência | dois `U_SAGIJOB` simultâneos (2 SmartClients) | segundo loga `[SAGIJOB] ... Job ja em execucao - ciclo ignorado` | | |
| 11 | ECOTEC fora | `MV_ZZECURL` apontando para host inválido → `U_ECOTECJOB` | log `[ECOTECJOB] ... Falha no POST ECOTEC: HTTP ...` (timeout 30 s); nada importado; `U_PRCECOTEC` continua processando a fila ECOTEC já existente; `SAGIJOB` não é afetado | | |
| 12 | Balança | PV com `integra_balanca = "S"` (e repetir com `"N"`) | `C5_XPEDEMB` = S/N; fluxo de embarque igual ao PV manual (PEs `M410ALOK`, `MTA440C9`, `MTA450I`, `MTA456L`) | | |
| 13 | Schedule | ativar Schedule `SSAGIJOB` (ou Job `U_JSAGIJOB`) e aguardar a execução; idem `SECOTECJOB` (importação, 1 por empresa) e `SPRCECOTEC` (processamento, 1 por filial) | registros `P` da origem de cada Job processados sem intervenção; log `[SAGIJOB]`/`[PRCECOTEC] ... Ciclo concluido - ...` e `[ECOTECJOB] ... Importacao concluida - ...` | | |
| 14 | PING | `GET /rest/WSSAGI/PING` | 200 `{"status":"ok","empresa":"01","filial":"0101"}` (valida porta, URI e `PrepareIn`) | | |
| 15 | Item repetido | payload PC/PV com dois itens `"item":"01"` | 201; Job → `E` "Item <nº> repetido no payload ..."; **nenhum número SXE consumido** | | |
| 16 | ~~De/Para ≠ filial do Job~~ | **Removido em 28/10/2026:** o SAGI não usa mais De/Para ZZ3; a filial vem do header `tenantID` (cenário 5) | — | | |
| 17 | Acentos (UTF-8) | payload com texto acentuado (ex.: `"ordem_pesagem":"AÇÃO1"`) enviado em UTF-8 | `ZZ0_JSON` e `C7_ZZORDEM` gravados com os acentos corretos (sem `Ã§`/`?`) | | |
| 18 | Numeração SXE | gerar 3 PCs e 3 PVs seguidos (com um erro de ExecAuto no meio) | PC: números **sem buracos** (erro faz rollback da reserva); PV: possível **salto** de 1 número por pedido se `X3_RELACAO` de `C5_NUM` usar `GetSXENum` (anotar P3); `LOGRET` sempre com o número **realmente gravado** | | |
| 19 | PV SAGI sem contrato/medição | payload PV **via REST (origem SAGI)** com `contrato` e `medicao` vazios | sem checagem de duplicidade; `I` com nº obtido de `SC5->C5_NUM` (fallback) — conferir que é o pedido gravado. (Origem ECOTEC sem chave: ver cenário 24) | | |
| 20 | Campos ZZ não editáveis | (negativo, só se P2 não estiver OK) campo `C5_ZZ*`/`C7_ZZ*` com `X3_VISUAL = V` | ExecAuto ignora ou recusa o campo → corrigir o SX3 para `A` antes de seguir | | |
| 21 | Processar com Schedule ativo | com o Schedule rodando, Monitor → Processar fila agora | aviso "Job ja em execucao (Job/Schedule): SAGIJOB, ECOTECJOB (importacao) e/ou PRCECOTEC (processamento) - ciclo nao executado..."; idem no menu `U_PRCECOTEC` com o `SPRCECOTEC` rodando | | |
| 22 | Erro interno na API | (opcional) derrubar acesso à ZZ0 / forçar exceção | 500 com mensagem genérica; detalhe + pilha só no `console.log` (`[SagiRest] ...`) | | |
| 23 | ~~Empresa do REST ≠ `[SAGI]`~~ | **Removido em 09/10/2026:** não há mais seção `[SAGI]` no ini; a empresa do REST é a do `PrepareIn` | — | | |
| 24 | ECOTEC sem medição | API devolve `PEDIDO` sem `Z5_MEDICAO` (importação ignora com log); ou registro ZZ0 ECOTEC editado sem `Z5_MEDICAO` → `U_PRCECOTEC` | `E` "Pedido ECOTEC sem Z5_MEDICAO: sem chave de duplicidade, nao processado ..."; nenhum PV gerado | | |
| 25 | Monitor x filiais | registros em filiais diferentes → Monitor em uma filial → Processar fila agora | o browse e o processamento cobrem **só a filial corrente** (ZZ0 exclusiva; `LerFila` filtra `ZZ0_FILIAL`); registros das outras filiais continuam `P` até o Job/Monitor rodar nelas | | |
| 26 | Observação do pedido | payload PC e PV com `cabecalho.obspedido` preenchido; repetir com a tag ausente e com texto maior que o campo | PC: `C7_OBS` em todos os itens; PV: `C5_MENNOTA`. Tag ausente ou em branco: campo não preenchido, pedido gerado. Texto maior que o campo: truncado no tamanho do SX3, pedido gerado | | |
| 27 | Tipo de frete do PV | payload PV com `cabecalho.tipoFrete` = `"C"` (e `"f"` minúsculo); repetir com a tag ausente, em branco, com valor inválido (`"X"`) e com valor maior que o campo (`"CIF"`) | `C5_TPFRETE` = `C` / `F`. Tag ausente ou em branco: campo não enviado ao ExecAuto (valor padrão do Protheus), pedido gerado. Valor inválido: erro do MATA410 na ZZ0. Maior que o campo: `E` "Tipo de frete 'CIF' excede o tamanho do campo C5_TPFRETE (1)" | | |
| 28 | Condição de pagamento do PV | payload PV sem a tag `cabecalho.condicao_pagamento` (e repetir com ela em branco); depois com cliente sem `A1_COND` | `C5_CONDPAG` = `A1_COND` do cliente, pedido gerado. Tag preenchida continua tendo prioridade sobre o cadastro. Tag e `A1_COND` vazios: erro do MATA410 (campo obrigatório) na ZZ0 | | |
| 29 | Tipo de frete do PC | payload PC com `cabecalho.tipoFrete` = `"F"` (e `"c"` minúsculo), com 2+ itens; repetir com a tag ausente, em branco, com valor inválido (`"X"`) e com valor maior que o campo (`"FOB"`) | `C7_TPFRETE` = `F` / `C` em **todos** os itens do pedido. Tag ausente ou em branco: campo não enviado ao ExecAuto (valor padrão do Protheus), pedido gerado. Valor inválido: conferir o comportamento do MATA121 (o `RetTipoFrete` pode não converter o valor; registrar o resultado). Maior que o campo: `E` "Tipo de frete 'FOB' excede o tamanho do campo C7_TPFRETE (1)" | | |

---

## 5. Riscos a confirmar na compilação / homologação

| # | Risco | Onde | Se ocorrer |
|---|---|---|---|
| R1 | `tlpp-rest.th` não encontrado (as annotations podem já vir de `tlpp-core.th`) | `SagiRest.tlpp` | Remover o `#include "tlpp-rest.th"` |
| R2 | MVC em `.tlpp` não localizado por `FWLoadModel`/`VIEWDEF.` | `ZZ3CAD`, `ZZ0MON` | Renomear para `.prw` e converter para cp1252 (sem mudança de lógica; trocar `ecoprimos.sagi.SagiFila()` se o `.prw` não aceitar nome qualificado) |
| R3 | Passagem por referência (`@cErro`) para parâmetro tipado | `LerPayload` | Remover o tipo de `cErro` na assinatura |
| R4 | `Static nFalhas` em `.tlpp` (variável estática de módulo) | `SagiTestes.tlpp` | Trocar por `Private` aberta em `Abrir` |
| R5 | ~~`cNumEmp` não declarada como Private no contexto do Job~~ | — | **Removido em 09/10/2026:** o Job não troca mais de filial (`TrocaFilial` removido) |
| R6 | `DisarmTransaction` sem `EndTran` no `Catch` (fontes-padrão não chamam `EndTran` após desarmar em tratamento de erro) | `SagiProcFila:Processar` (SAGIJOB) e `processaEcotec:ProcessarRegistro` | Validar com exceção forçada dentro do ExecAuto: nada gravado e próximo registro processa normal. Se a transação ficar aberta (`InTransact()` = .T. após o `Catch`), avaliar `EndTran()` |
| R7 | `GetAutoGRLog()` acumulando mensagens entre ExecAutos do mesmo lote | `ErroExecAuto` | Conferir que o `LOGRET` do 2º erro não traz a mensagem do 1º; se trouxer, limpar o log antes de cada ExecAuto |
| R8 | `Security=0` vale para todo o socket REST | `appserver.ini` | Se a `AGENDAMENTOTMS` estiver no mesmo socket, usar socket/porta dedicada ao SAGI |
| R9 | Campos obrigatórios extras no MATA121/MATA410 (TES/armazém do PC, etc.) | Cenários 1 e 2 | Não inventar valores: decidir com o cliente (inicializador SX3 ou `MV_`) e registrar no design |
| R10 | `nModulo` ajustado por entidade no Job (2=SIGACOM para PC, 5=SIGAFAT para PV) | `SagiProcFila:Processar` (SAGIJOB) e `processaEcotec` (5 fixo) | Validar MATA121/MATA410 via Schedule e via Monitor (usuário do Monitor precisa de acesso às duas rotinas); conferir que o módulo do usuário volta ao normal após "Processar fila agora" |
| R11 | Schedule chamando `U_SSAGIJOB`/`U_SECOTECJOB`/`U_SPRCECOTEC` sem `SchedDef` (o próprio fonte faz `PREPARE`/`RESET ENVIRONMENT` com a empresa/filial recebidas em `aEmpFil`) | `SAGIJOB.tlpp`, `ECOTECJOB.tlpp`, `processaEcotec.tlpp` | Conferir no console o log "Ambiente preparado - Empresa .. / Filial .."; se `aEmpFil` vier vazio, o job aborta com "Empresa/Filial nao informadas..." |
| R12 | `FWRest:SetTimeOut` inexistente no build do cliente | `EcotecClient.tlpp` | Falha em runtime capturada pelo `Try` do `ImportarEcotec` no `ECOTECJOB` (ECOTEC nunca importa): remover a chamada ou usar o método equivalente do build |
| R13 | `FWRest:Post` com corpo vazio (`SetPostParams("")`) e HTTPS na porta 37999 (SSL/certificado) | `EcotecClient:Buscar` | Log `Falha no POST ECOTEC: HTTP ...`: conferir SSL do AppServer (`[SSLConfigure]`) e se a API exige `Content-Type`; comparar com o cURL de referência |
| R14 | `Z5_CLIENTE` não é o código Protheus (cliente localizado pelo CNPJ) e `Z5_FILIAL` é a filial Protheus (senão usa De/Para ZZ3) | `processaEcotec:PosicionarCliente`, `SagiConfig:FilialEcotec` | Se a base tiver cliente sem CNPJ ou CNPJ repetido em lojas, definir a regra com o cliente |
| R15 | Token `MV_ZZECTOK` com default no fonte (o valor do cURL parece ser `usuario:senha` em Base64) | `SagiConfig.tlpp` | Avaliar trocar por credencial de serviço e manter só no SX6 (fonte versionado no git) |
| R16 | `Z5_TIPO` diferente de `N` usa `C5_TIPO` do payload, mas o participante continua sendo localizado no SA1 (tipos `D`/`B` usam SA2 no padrão) | `processaEcotec:MontarPayload` | Definir a regra com o cliente se esses tipos forem enviados |
| R17 | Duplicidade depende do texto de `Z6_CONTRATO`: lista em outra ordem ou com contrato a mais gera outra chave (`ZZ0_DOCTO` e `C5_ZZCONT`+`C5_ZZMED`) | `ECOTECJOB:JaImportado`, `SagiPedVenda:PedidoExistente` | Confirmar com o ECOTEC que a lista é estável para a mesma medição; senão, deduplicar só pela medição |

---

## 6. Aceite

| Item | Responsável | Data | Assinatura / Obs. |
|---|---|---|---|
| Suítes automatizadas OK | | | |
| Roteiro do Key User OK (exceto cenário 3 — ECOTEC) | | | |
| Pendências abertas registradas na MIT044 §8 | | | |
