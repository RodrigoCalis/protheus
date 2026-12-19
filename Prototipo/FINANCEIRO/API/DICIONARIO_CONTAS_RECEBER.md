# API Contas a Receber (SE1) — Dicionário, parâmetros e configuração

Checklist do que deve ser conferido/criado no **Configurador (SIGACFG)** e no `appserver.ini`
para a API `SagiContasReceber` (inclusão direta de títulos no SE1, sem fila ZZ0 e sem Job).

- Fonte: `SagiContasReceber.tlpp`
- Dependência: `SagiUtil.tlpp` (`U_JsonStr`, `U_JsonNum`, `U_CodLojaPorCnpj`, `U_ErroExecAuto`) deve estar no RPO.
- Legenda de status: `[ ]` pendente · `[x]` conferido/criado · `[-]` não aplicável (explicar em Obs.).

| Ambiente | Responsável | Data | Obs. |
|---|---|---|---|
| Homologação | | | |
| Produção | | | |

---

## 1. Endpoint

| Item | Valor |
|---|---|
| Método / URL | `POST /WSSAGI/CONTASRECEBER` |
| Content-Type | `application/json` (UTF-8) |
| Header de ambiente | `tenantID: <empresa>,<filial>` (ex.: `01,0501`) — define a empresa/filial do `E1_FILIAL` |
| Header de acesso (opcional) | `x-access-token: <token>` — exigido somente se `MV_ZZCRTOK` estiver preenchido |
| Rotina de gravação | ExecAuto `FINA040` (opção 3 — inclusão) |
| Job / fila | **Não há.** Cada requisição grava direto no SE1 |

### 1.1 Códigos de resposta

| HTTP | Significado |
|---|---|
| 201 | Todos os títulos incluídos |
| 207 | Inclusão parcial (ver `resultados` por título) |
| 422 | Nenhum título incluído |
| 400 | Payload vazio/inválido, lista vazia ou acima de 100 títulos |
| 401 | Acesso negado (token inválido, quando `MV_ZZCRTOK` está ativo) |
| 500 | Falha interna (consultar o log do AppServer) |

---

## 2. Payload (por título)

Aceita um único título (objeto) ou vários (`{"titulos": [ ... ]}`), no máximo **100** por requisição.
Cada título é processado de forma independente: erro em um não desfaz os demais.

| Tag JSON | Campo SE1 | Obrig. | Observação |
|---|---|---|---|
| `titulo` | `E1_NUM` | Sim | Não pode exceder o tamanho de `E1_NUM` |
| `parcela` | `E1_PARCELA` | Não | |
| `prefixo` | `E1_PREFIXO` | Não | |
| `tipo` | `E1_TIPO` | Sim | Ex.: `NF`. Validado pelo próprio `FINA040` |
| `valor` | `E1_VALOR` | Sim | Maior que zero; decimal com **ponto** |
| `vencimento` | `E1_VENCTO` | Sim | `AAAA-MM-DD`, `DD/MM/AAAA` ou `AAAAMMDD` |
| `vencimento_real` | `E1_VENCREA` | Não | Padrão: próximo dia útil do vencimento. Não pode ser menor que `vencimento` |
| `vlrreal` | `E1_VLRREAL` | Não | Padrão: igual a `valor` |
| `cnpj` | `E1_CLIENTE` / `E1_LOJA` | Sim | Busca `SA1_CGC` (índice 3 da SA1); cliente não encontrado ou bloqueado (`A1_MSBLQL = 1`) gera erro |
| `historico` | `E1_HIST` | Não | Truncado no tamanho do campo |
| `origem` | `E1_ORIGEM` | Não | Só é enviado se informado (ver atenção abaixo) |
| `filial` | `E1_FILIAL` | Não | Se informada, deve ser igual à filial do `tenantID`; senão erro |
| `filorig` | `E1_FILORIG` | Não | Padrão: filial corrente (`cFilAnt`) |
| `natureza` | `E1_NATUREZ` | Não | Padrão: `A1_NATUREZ` do cliente; sem nenhuma das duas → erro |
| `emissao` | `E1_EMISSAO` | Não | Padrão: data atual |

> **Atenção `E1_ORIGEM`:** valor diferente de `FINA040` pode bloquear a alteração/exclusão do título
> pela tela padrão do Contas a Receber. Só informar a tag se isso for desejado.

**Duplicidade:** chave do índice 1 do SE1 (`E1_FILIAL+E1_PREFIXO+E1_NUM+E1_PARCELA+E1_TIPO`).
Título já existente retorna erro com o RECNO encontrado.

### 2.1 Exemplo de requisição

```http
POST /rest/WSSAGI/CONTASRECEBER
tenantID: 01,0501
Content-Type: application/json
```

```json
{
  "titulos": [
    {
      "prefixo": "SAG",
      "titulo": "000123",
      "parcela": "1",
      "tipo": "NF",
      "valor": 1500.50,
      "vencimento": "2026-12-30",
      "vencimento_real": "2026-12-30",
      "vlrreal": 1500.50,
      "cnpj": "12.345.678/0001-90",
      "historico": "Medicao 45 / Contrato 7781"
    }
  ]
}
```

### 2.2 Exemplo de resposta (201)

```json
{
  "total": 1,
  "incluidos": 1,
  "erros": 0,
  "resultados": [
    {
      "indice": 1,
      "titulo": "000123",
      "parcela": "1",
      "prefixo": "SAG",
      "tipo": "NF",
      "ok": true,
      "recno": 4821,
      "cliente": "000045",
      "loja": "01",
      "filial": "0501"
    }
  ]
}
```

### 2.3 Exemplo de resposta (207 — parcial)

```json
{
  "total": 2,
  "incluidos": 1,
  "erros": 1,
  "resultados": [
    { "indice": 1, "titulo": "000123", "ok": true, "recno": 4821 },
    { "indice": 2, "titulo": "000124", "ok": false,
      "erro": "Cliente com CNPJ 99999999000199 nao cadastrado no SA1" }
  ]
}
```

---

## 3. Campos SE1 (SX3) — conferências no ambiente

Esta API **não cria tabelas nem campos novos**; confirmar que os campos abaixo existem e estão em uso.

| Campo | Esperado | Valor encontrado | Status | Obs. |
|---|---|---|---|---|
| `E1_VLRREAL` | Existe e **em uso** (`X3_USADO`); caso contrário o ExecAuto ignora o campo | Tam: ___ Dec: ___ | [ ] | |
| `E1_FILORIG` | Existe e em uso | Tam: ___ | [ ] | |
| `E1_ORIGEM` | Existe (padrão Protheus) | Tam: ___ | [ ] | |
| `E1_HIST` | Existe (padrão) | Tam: ___ | [ ] | Histórico é truncado neste tamanho |
| `E1_NUM` | Tamanho real | Tam: ___ | [ ] | Número maior que o campo gera erro |
| `A1_NATUREZ` | Preenchida nos clientes que não enviarem `natureza` | — | [ ] | Sem natureza no payload e no cliente → erro |
| `A1_CGC` (índice 3 da SA1) | Índice `A1_FILIAL+A1_CGC` disponível | — | [ ] | Usado por `U_CodLojaPorCnpj` |
| Tipos de título (SX5 tabela 05) | Tipos usados pelo cliente cadastrados (ex.: `NF`) | Tipos: ___ | [ ] | |

---

## 4. Parâmetros (SX6)

| Parâmetro | Tipo | Conteúdo inicial | Descrição | Status | Criado em | Conteúdo homolog. | Conteúdo produção |
|---|---|---|---|---|---|---|---|
| `MV_ZZCRTOK` | C | (vazio = sem autenticação) | Token exigido no header `x-access-token` da API de Contas a Receber. **Recomendado preencher**, pois a API grava no financeiro | [ ] | | | |

> Sem o parâmetro no SX6, o default do fonte é vazio (API aberta, como a de vendas).
> Validar com a infra/dev o método de leitura de header (`oRest:getHeaderRequest()`) antes de ativar o token.

---

## 5. appserver.ini / REST

Não exige Job nem schedule. Usa a **mesma configuração REST** da API de vendas (porta 8143, `[HTTPURI]`).

| Item | Status | Configurado em | Obs. |
|---|---|---|---|
| Empresa do `tenantID` habilitada no `PrepareIn` do `[HTTPURI]` | [ ] | | Ex.: `PrepareIn=01,02` ou `All` |
| `Security=0` revisado (socket compartilhado com outras APIs) | [ ] | | Esta API **grava no financeiro**; considerar `MV_ZZCRTOK` ou socket/porta dedicada |
| Fonte `SagiContasReceber.tlpp` compilado no RPO | [ ] | | Junto com `SagiUtil.tlpp` |
| AppServer reiniciado e endpoint `/rest/WSSAGI/CONTASRECEBER` respondendo | [ ] | | |

---

## 6. Testes sugeridos em homologação

| # | Cenário | Resultado esperado | Status | Obs. |
|---|---|---|---|---|
| 1 | Título válido com todos os campos | 201, `ok: true`, título visível no Contas a Receber (FINA040) | [ ] | |
| 2 | Mesmo título reenviado | 422, erro "Duplicado" com RECNO | [ ] | |
| 3 | CNPJ inexistente no SA1 | 422, erro de cliente não cadastrado | [ ] | |
| 4 | `vencimento_real` menor que `vencimento` | 422, erro de data | [ ] | |
| 5 | Lista com 1 título válido e 1 inválido | 207, um `ok: true` e um `ok: false` | [ ] | |
| 6 | Sem `natureza` e cliente sem `A1_NATUREZ` | 422, erro de natureza | [ ] | |
| 7 | `E1_VLRREAL` gravado conforme enviado | Conferir no SE1 após a inclusão | [ ] | Se vier zerado, campo não está em uso no SX3 |
| 8 | `E1_FILORIG` e `E1_FILIAL` corretos | Filial do `tenantID` | [ ] | |
| 9 | Token inválido com `MV_ZZCRTOK` preenchido | 401 | [ ] | Só se o token for ativado |
