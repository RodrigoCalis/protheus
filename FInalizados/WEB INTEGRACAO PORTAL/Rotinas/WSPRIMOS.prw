#INCLUDE "protheus.ch"
#INCLUDE "totvs.ch"
#INCLUDE "restful.ch"
#INCLUDE "tbiconn.CH"
#INCLUDE "topconn.ch"
#INCLUDE "FwMVCDef.ch"
#INCLUDE "FWEditPanel.CH"

#DEFINE HORASERVER           Time()
#DEFINE DATASERVER           Date()
#DEFINE LOG_DIRECTORY        "\cLog_AFIP_Protheus"
#DEFINE MSGEXECAUTO          "Problema na Integração. "
#DEFINE LOG_INTEGRACAO       " em " + DTOC(DATASERVER) + " as " + HORASERVER + " pela Rotina WSPRIMOS - Integracao Portal Ecoprimos x Protheus"
#DEFINE LOG_JSON             "Erro na Integração"
#DEFINE ENTER                "<br>"

Static cMail          := GetNewPar("ZZ_WSECO01","cristiano.carlos@totvs.com.br") // Informar os Emails para erro na integracao
Static cDirFiles      := GetNewPar("ZZ_WSECO02","\wsrest\log_integracao\")       // Informar pasta para salvar log da integracao
Static cAssuntoMail   := "[PROTHEUS] Problema Integração Portal ECOPRIMOS x Protheus - "
Static cBodyMail      := "Segue erro ocorrido na Integração Portal ECOPRIMOS x Protheus: " + ENTER

/*/{Protheus.doc} WSPRIMOS
Webservice para integração de dados do portal da ECOPRIMOS x Protheus.
Integração dos dados do cadastro de Produto, Complemento de Produto e Indicadores.
http://http://192.168.0.249:8143/rest/WSPRIMOS
@type function
@version 12.1.2410
@author Cristiano Pedroni
@since 20/01/2024
@return
/*/

WSRESTFUL WSPRIMOS Description "Webservice REST - Integração Portal ECOPRIMOS x Protheus" FORMAT "application/json"

	WSMETHOD POST PRODUTO DESCRIPTION "Integração Portal Ecoprimos x Protheus - Produto" PATH "/WSPRIMOS/PRODUTO/"

END WSRESTFUL

/* 
Método para inclusão do Cadastro de Produto - Rotina MATA010.

Exemplo:
Endpoint: WSPRIMOS/PRODUTO
Request (Body):
{
    "codigo": "AI0100046",
	"descricao": "PRODUTO TESTE TOTVS 4",
    "tipo": "AI",
	"unidade": "PC",
    "armazem": "02",
	"grupo": "AI01",
	"segundaunidade": "",
	"fatorconversao": 0,
	"tipoconversao": "M",
	"rastro": "N",
	"ncm": "84229010",
	"origem": "0",
	"prazovalidade": 0,
	"notaminima": 0,
	"contacontabil": "",
	"contadespesaadm": "",
	"contadespesacomercial": "",
	"contacustodireto": "",
	"contacustoindireto": "",
	"contacustoservico": "",
	"enderecopadrao": "",
	"irrf": "N",
	"inss": "N",
	"pis": "2",
	"csll": "2",
	"centrocusto": "",
	"aliquotaipi": 0,
	"aliquotaiss": 0,
	"codigoiss": "",
	"descricaocientifica": "PRODUTO TESTE TOTVS 4 - COMPLEMENTO DE PRODUTO",
	"indarmazem": "02",
	"indqtdembalagem": 20,
	"indestoqueminimo": 100,
	"indestoqueseguranca": 250,
	"indentrega": 10,
	"indtipoprazo": "",
	"indestoquemaximo": 1200,
	"indaliqipi": 0,
	"indorigem": "",
	"indgrupotributacao": "",
	"indcontroleendereco": "N",
	"indfilial": "0401",
	"indaliqiss": 0,
	"indcodigoiss": "",
    "indloteeconomico": 50
}
*/
WSMETHOD POST PRODUTO WSRECEIVE WSRESTFUL WSPRIMOS

Local cJson    := Self:GetContent()
Local oJsonRet := u_PRIMOSPRODUTO(cJson)

Self:SetContentType("application/json")
Self:SetResponse(oJsonRet:ToJson())

FreeObj(oJsonRet)

Return(.T.)

/*
Funcao responsavel pela integracao do cadastro de Produto (Rotina MATA010).
*/
User Function PRIMOSPRODUTO(cJson)

	Local aArea             := GetArea()
	Local oCadastro         := ClassCadastros():New()
	Local oJson             := JsonObject()    :New()
	Local oJsonRet          := JsonObject()    :New()
	Local lRet              := .T.
	Local lContinua         := .T.
	Local lExisteUni        := .T.
	Local lExisteNcm        := .T.
	Local aProduto          := {}
	Local aNcm              := {}
	Local aLinhaNcm         := {}
	Local aUnidade          := {}
	Local aLinhaUnid        := {}
	Local aDadosSB5         := {}
	Local aDadosSBZ         := {}
	Local aDadosIte         := {}
	Local cSubject          := cAssuntoMail
	Local cBody             := cBodyMail
	Local cFil              := FWCodFil()
	Local cError            := ""
	Local cMensLog          := " - Método: PRODUTO"
	Local MsgErro           := LOG_JSON
	Local cLog              := ""
	Local cDadosLog         := ""
	Local cTime             := SUBSTR(HORASERVER,1,5)
	Local dData             := DATASERVER
	Local cProduto          := ""
	Local cDescricao        := ""
	Local cTipo             := ""
	Local cUnidade          := ""
	Local cArmazem          := ""
	Local cGrupo            := ""
	Local cSegUnidade       := ""
	Local cTipoConv         := ""
	Local cRastro           := ""
	Local cNcm              := ""
	Local cOrigem           := ""
	Local cContaContabil    := ""
	Local cConDespAdm       := ""
	Local cConDespCom       := ""
	Local cConCusDireto     := ""
	Local cConCusIndireto   := ""
	Local cConCusServico    := ""
	Local cEndPadrao        := ""
	Local cIrrf             := ""
	Local cInss             := ""
	Local cPis              := ""
	Local cCsll             := ""
	Local cCCusto           := ""
	Local cCodigoIss        := ""
	Local cDescCientifica   := ""
	Local cIndArmazem       := ""
	Local cIndTipoprazo     := ""
	Local cIndOrigem        := ""
	Local cIndGrptributacao := ""
	Local cIndContendereco  := ""
	Local cIndFilial        := ""
	Local cIndCodigoiss     := ""
	Local cStatus           := ""
	Local cCodMens          := "0"
	Local cDescMensagem     := ""
	Local cLogInt           := ""
    Local cInt              := "PRODUTO"
	Local nFatorConv        := 0
	Local nPrazoValidade    := 0
	Local nNotaMinima       := 0
	Local nAliqIpi          := 0
	Local nAliqIss          := 0
	Local nIndQtdembalagem  := 0
	Local nIndEstminimo     := 0
	Local nIndEstseguranca  := 0
	Local nIndEntrega       := 0
	Local nIndEstmaximo     := 0
	Local nIndAliqipi       := 0
	Local nIndAliqiss       := 0
	Local nIndLoteEconomico := 0

	Private nRecnoSB1       := 0
	Private cRotina         := ""
	Private cErroExAuto     := ""

	IF !ExistDir(LOG_DIRECTORY)
		MakeDir(LOG_DIRECTORY)
	EndIF

	oJson:FromJson(cJson)

	cError  := oJson:FromJson(cJson)
	IF !Empty(cError)
		oJsonRet[ 'StatusIntegracao' ]  := "ERRO"
		oJsonRet[ 'CodigoMensagem' ]    := "1"
		oJsonRet[ 'DescricaoMensagem' ] := MsgErro + "JSON inválido"
		oJsonRet[ 'Log' ]               := "ERRO NO ARQUIVO JSON - METODO PRODUTO"
		Return(oJsonRet)
		lContinua := .F.
	EndIf

	If lContinua

		cProduto             := oJson:GetJsonObject("codigo")
		cDescricao           := oJson:GetJsonObject("descricao")
		cTipo                := oJson:GetJsonObject("tipo")
		cUnidade             := oJson:GetJsonObject("unidade")
		cArmazem             := oJson:GetJsonObject("armazem")
		cGrupo               := oJson:GetJsonObject("grupo")
		cSegUnidade          := oJson:GetJsonObject("segundaunidade")
		nFatorConv           := oJson:GetJsonObject("fatorconversao")
		cTipoConv            := oJson:GetJsonObject("tipoconversao")
		cRastro              := oJson:GetJsonObject("rastro")
		cNcm                 := oJson:GetJsonObject("ncm")
		cOrigem              := oJson:GetJsonObject("origem")
		nPrazoValidade       := oJson:GetJsonObject("prazovalidade")
		nNotaMinima          := oJson:GetJsonObject("notaminima")
		cContaContabil       := oJson:GetJsonObject("contacontabil")
		cConDespAdm          := oJson:GetJsonObject("contadespesaadm")
		cConDespCom          := oJson:GetJsonObject("contadespesacomercial")
		cConCusDireto        := oJson:GetJsonObject("contacustodireto")
		cConCusIndireto      := oJson:GetJsonObject("contacustoindireto")
		cConCusServico       := oJson:GetJsonObject("contacustoservico")
		cEndPadrao           := oJson:GetJsonObject("enderecopadrao")
		cIrrf                := oJson:GetJsonObject("irrf")
		cInss                := oJson:GetJsonObject("inss")
		cPis                 := oJson:GetJsonObject("pis")
		cCsll                := oJson:GetJsonObject("csll")
		cCCusto              := oJson:GetJsonObject("centrocusto")
		nAliqIpi             := oJson:GetJsonObject("aliquotaipi")
		nAliqIss             := oJson:GetJsonObject("aliquotaiss")
		cCodigoIss           := oJson:GetJsonObject("codigoiss")
		cDescCientifica      := oJson:GetJsonObject("descricaocientifica")
		cIndArmazem          := oJson:GetJsonObject("indarmazem")
		nIndQtdembalagem     := oJson:GetJsonObject("indqtdembalagem")
		nIndEstminimo        := oJson:GetJsonObject("indestoqueminimo")
		nIndEstseguranca     := oJson:GetJsonObject("indestoqueseguranca")
		nIndEntrega          := oJson:GetJsonObject("indentrega")
		cIndTipoprazo        := oJson:GetJsonObject("indtipoprazo")
		nIndEstmaximo        := oJson:GetJsonObject("indestoquemaximo")
		nIndAliqipi          := oJson:GetJsonObject("indaliqipi")
		cIndOrigem           := oJson:GetJsonObject("indorigem")
		cIndGrptributacao    := oJson:GetJsonObject("indgrupotributacao")
		cIndContendereco     := oJson:GetJsonObject("indcontroleendereco")
		cIndFilial           := oJson:GetJsonObject("indfilial")
		nIndAliqiss          := oJson:GetJsonObject("indaliqiss")
		cIndCodigoiss        := oJson:GetJsonObject("indcodigoiss")
		nIndLoteEconomico    := oJson:GetJsonObject("indloteeconomico")

		lExisteUni  := oCadastro:GetUnidade(cFil,cUnidade)
		lExisteNcm  := oCadastro:GetNcm(cFil,cNcm)

		cLog := "Registro incluido " + LOG_INTEGRACAO + cMensLog

		If lRet

			// Dados da Tabela SB1 (Produto)
			aProduto := {}
			aadd(aProduto, {"B1_COD"    , cProduto       , Nil})
			aadd(aProduto, {"B1_DESC"   , cDescricao     , Nil})
			aadd(aProduto, {"B1_TIPO"   , cTipo          , Nil})
			aadd(aProduto, {"B1_UM"     , cUnidade       , Nil})
			aadd(aProduto, {"B1_LOCPAD" , cArmazem       , Nil})
			aadd(aProduto, {"B1_GRUPO"  , cGrupo         , Nil})
			aadd(aProduto, {"B1_SEGUM"  , cSegUnidade    , Nil})
			aadd(aProduto, {"B1_CONV"   , nFatorConv     , Nil})
			aadd(aProduto, {"B1_TIPCONV", cTipoConv      , Nil})
			aadd(aProduto, {"B1_RASTRO" , cRastro        , Nil})
			aadd(aProduto, {"B1_POSIPI" , cNcm           , Nil})
			aadd(aProduto, {"B1_ORIGEM" , cOrigem        , Nil})
			aadd(aProduto, {"B1_PRVALID", nPrazoValidade , Nil})
			aadd(aProduto, {"B1_NOTAMIN", nNotaMinima    , Nil})
			aadd(aProduto, {"B1_CONTA"  , cContaContabil , Nil})
			aadd(aProduto, {"B1_ZZCTA1" , cConDespAdm    , Nil})
			aadd(aProduto, {"B1_ZZCTA3" , cConDespCom    , Nil})
			aadd(aProduto, {"B1_ZZCTA2" , cConCusDireto  , Nil})
			aadd(aProduto, {"B1_ZZCTA4" , cConCusIndireto, Nil})
			aadd(aProduto, {"B1_ZZCTA5" , cConCusServico , Nil})
			aadd(aProduto, {"B1_ZZENDER", cEndPadrao     , Nil})
			aadd(aProduto, {"B1_IRRF"   , cIrrf          , Nil})
			aadd(aProduto, {"B1_INSS"   , cInss          , Nil})
			aadd(aProduto, {"B1_PIS"    , cPis           , Nil})
			aadd(aProduto, {"B1_CSLL"   , cCsll          , Nil})
			aadd(aProduto, {"B1_CC"     , cCCusto        , Nil})
			aadd(aProduto, {"B1_IPI"    , nAliqIpi       , Nil})
			aadd(aProduto, {"B1_ALIQISS", nAliqIss       , Nil})
			aadd(aProduto, {"B1_CODISS" , cCodigoIss     , Nil})
			aadd(aProduto, {"B1_ZZLOG"  , cLog           , Nil})
			aadd(aProduto, {"B1_ZZDTINC", dData          , Nil})
			aadd(aProduto, {"B1_ZZHRINC", cTime          , Nil})

			// Dados da Tabela SAH (unidade de medida)
			If !(lExisteUni)
				aLinhaUnid := {}
				aadd(aLinhaUnid, {"AH_UNIMED", cUnidade                    , Nil})
				aadd(aLinhaUnid, {"AH_UMRES" , cUnidade                    , Nil})
				aadd(aLinhaUnid, {"AH_DESCPO", "Unidade integracao WS Rest", Nil})
				aadd(aUnidade  , aLinhaUnid)
			EndIf

			// Dados da Tabela SYD (NCM)
			If !(lExisteNcm)
				aLinhaNcm := {}
				aadd(aLinhaNcm, {"YD_TEC"    , cNcm, Nil})
				aadd(aLinhaNcm, {"YD_UNID"   , "UN", Nil})
				aadd(aLinhaNcm, {"YD_PER_II" , 1   , Nil})
				aadd(aLinhaNcm, {"YD_PER_IPI", 2   , Nil})
				aadd(aLinhaNcm, {"YD_ICMS_RE", 3   , Nil})
				aadd(aLinhaNcm, {"YD_PER_PIS", 4   , Nil})
				aadd(aLinhaNcm, {"YD_VLU_PIS", 5   , Nil})
				aadd(aLinhaNcm, {"YD_RED_PIS", 6   , Nil})
				aadd(aLinhaNcm, {"YD_PER_COF", 7   , Nil})
				aadd(aLinhaNcm, {"YD_VLU_COF", 8   , Nil})
				aadd(aLinhaNcm, {"YD_RED_COF", 9   , Nil})
				aadd(aLinhaNcm, {"YD_ICMS_PC", 10  , Nil})
				aadd(aLinhaNcm, {"YD_MAJ_COF", 11  , Nil})
				aadd(aLinhaNcm, {"YD_MAJ_PIS", 12  , Nil})
				aadd(aLinhaNcm, {"YD_PER_IE" , 13  , Nil})
				aadd(aNcm     , aLinhaNcm)
			EndIf

			// Dados da Tabela SB5 (Complemento de Produto)
			aAdd(aDadosSB5,cProduto)
			aAdd(aDadosSB5,cDescCientifica)

			// Dados da Tabela SBZ (Indicador de Produto)
			aDadosIte := {}
			aadd(aDadosIte, {"BZ_FILIAL" , cIndFilial       , Nil})
			aadd(aDadosIte, {"BZ_LOCPAD" , cIndArmazem      , Nil})
			aadd(aDadosIte, {"BZ_QE"     , nIndQtdembalagem , Nil})
			aadd(aDadosIte, {"BZ_EMIN"   , nIndEstminimo    , Nil})
			aadd(aDadosIte, {"BZ_ESTSEG" , nIndEstseguranca , Nil})
			aadd(aDadosIte, {"BZ_PE"     , nIndEntrega      , Nil})
			aadd(aDadosIte, {"BZ_TIPE"   , cIndTipoprazo    , Nil})
			aadd(aDadosIte, {"BZ_EMAX"   , nIndEstmaximo    , Nil})
			aadd(aDadosIte, {"BZ_IPI"    , nIndAliqipi      , Nil})
			aadd(aDadosIte, {"BZ_ORIGEM" , cIndOrigem       , Nil})
			aadd(aDadosIte, {"BZ_GRTRIB" , cIndGrptributacao, Nil})
			aadd(aDadosIte, {"BZ_LOCALIZ", cIndContendereco , Nil})
			aadd(aDadosIte, {"BZ_ALIQISS", nIndAliqiss      , Nil})
			aadd(aDadosIte, {"BZ_CODISS" , cIndCodigoiss    , Nil})
			aadd(aDadosIte, {"BZ_LE"     , nIndLoteEconomico, Nil})
			aAdd(aDadosSBZ,aDadosIte)

		EndIf

		If lRet
			lRet := ExecProd(cJson,aProduto,aUnidade,aNcm,aDadosSB5,aDadosSBZ)
		EndIf

		IF lRet
			cStatus := "OK"
			cDescMensagem := "Produto " + Alltrim(cProduto) + " incluido com sucesso"
			oJsonRet[ 'StatusIntegracao' ]  := cStatus
			oJsonRet[ 'CodigoMensagem' ]    := cCodMens
			oJsonRet[ 'DescricaoMensagem' ] := cDescMensagem
			oJsonRet[ 'Log' ]               := cLogInt
		Else
			cSubject += "PRODUTO - " + cRotina + cDadosLog
			cBody    += cDadosLog + ENTER + cErroExAuto
			cStatus       := "ERRO"
			cCodMens      := '1'
			cDescMensagem := MSGEXECAUTO + cRotina
			cLogInt       := cErroExAuto
			oJsonRet[ 'StatusIntegracao' ]  := cStatus
			oJsonRet[ 'CodigoMensagem' ]    := cCodMens
			oJsonRet[ 'DescricaoMensagem' ] := cDescMensagem
			oJsonRet[ 'Log' ]               := cLogInt
		EndIf

	EndIf

	// Grava log da Integracao do WebService REST (Tabela ZZ1).
	u_GravaLogRest(cJson,cInt,cProduto,cStatus,cCodMens,cDescMensagem,cLogInt,nRecnoSB1,@lRet,@cErroExAuto)

	FreeObj(oJson)
	FreeObj(oCadastro)
	RestArea(aArea)

Return(oJsonRet)

/*
Funcao para executar a rotina automatica do cadastro de Produto (MATA010).
*/
Static Function ExecProd(cJson,aProduto,aUnidade,aNcm,aDadosSB5,aDadosSBZ)

	Local lRet := .T.
	Local nOpc := 3

	BEGIN TRANSACTION

		// Executa rotina automatica QIEA030 (Cadastro de Unidade de Medida - SAH)
		If lRet .and. Len(aUnidade) > 0
			u_GravaUnidade(aUnidade[1],nOpc,@lRet,@cErroExAuto)
			If !(lRet)
				cRotina  := "ExecAuto da rotina QIEA030 - Inclusao"
			EndIf
		EndIf

		// Executa rotina automatica EICA130 (Cadastro de NCM - SYD)
		If lRet .and. Len(aNcm) > 0
			u_GravaNcm(aNcm[1],nOpc,@lRet,@cErroExAuto)
			If !(lRet)
				cRotina  := "ExecAuto da rotina EICA130 - Inclusao"
			EndIf
		EndIf

		// Executa rotina automatica MATA010 (Cadastro de Produto - SB1 / Cadastro de Indicadores - SBZ)
		If lRet
			u_GravaProduto(aProduto,aDadosSBZ,@lRet,@cErroExAuto,@nRecnoSB1)
			If !(lRet)
				cRotina  := "ExecAuto da rotina MATA010 - Inclusao" 
			EndIf
		EndIf

		// Executa rotina automatica MATA180 (Cadastro Complemento de Produto - SB5)
		If lRet
			u_GravaComplemento(aDadosSB5,@lRet,@cErroExAuto)
			If !(lRet)
				cRotina  := "ExecAuto da rotina MATA180 - Inclusao" 
			EndIf
		EndIf

		If !(lRet)
			DisarmTransaction()
		EndIf

	END TRANSACTION

Return(lRet)


/*
Função para validar o JSON da integração do cadastro de Produto sem utilizar o serviço do WebService REST.
*/
/*
User Function TSTPRODUTO()

	Local cJson := ""
	Local oJson := JsonObject():New()

	oJson['codigo'] := "AI0100042"
	oJson['descricao'] := "TALHA MANUAL CAPACIDADE 2 TONELADAS 5 METROS DE CORRENTE"
	oJson['tipo'] := "AI"
	oJson['unidade'] := "PC"
	oJson['armazem'] := "02"
	oJson['grupo'] := "AI01"
	oJson['segundaunidade'] := ""
	oJson['fatorconversao'] := 0
	oJson['tipoconversao'] := "M"
	oJson['rastro'] := "N"
	oJson['ncm'] := "84229010"
	oJson['origem'] := "0"
	oJson['prazovalidade'] := 0
	oJson['notaminima'] := 0
	oJson['contacontabil'] := ""
	oJson['contadespesaadm'] := ""
	oJson['contadespesacomercial'] := ""
	oJson['contacustodireto'] := ""
	oJson['contacustoindireto'] := ""
	oJson['contacustoservico'] := ""
	oJson['enderecopadrao'] := ""
	oJson['irrf'] := "N"
	oJson['inss'] := "N"
	oJson['pis'] := "2"
	oJson['csll'] := "2"
	oJson['centrocusto'] := ""
	oJson['aliquotaipi'] := 0
	oJson['aliquotaiss'] := 0
	oJson['codigoiss'] := ""
	oJson['descricaocientifica'] := "TALHA MANUAL CAPACIDADE 2 TONELADAS 5 METROS DE CORRENTE"
	oJson['indarmazem'] := "02"
	oJson['indqtdembalagem'] := 0
	oJson['indestoqueminimo'] := 0
	oJson['indestoqueseguranca'] := 0
	oJson['indentrega'] := 0
	oJson['indtipoprazo'] := ""
	oJson['indestoquemaximo'] := 0
	oJson['indaliqipi'] := 0
	oJson['indorigem'] := ""
	oJson['indgrupotributacao'] := ""
	oJson['indcontroleendereco'] := "N"
	oJson['indfilial'] := "0401"
	oJson['indaliqiss'] := 0
	oJson['indcodigoiss'] := ""
	oJson['indloteeconomico'] := 50

    cJson := oJson:ToJson()

	RpcSetType( 3 )
	rpcSetEnv("01", "0401", "ws.ecoprimos", "Ecoprimos@!2025")
	//cJson := MemoRead("C:\temp\produto.json")
	u_PRIMOSPRODUTO(cJson)
	RpcClearEnv()

Return()
*/

