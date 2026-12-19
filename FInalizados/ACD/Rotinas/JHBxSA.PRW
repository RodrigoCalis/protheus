#include "totvs.ch"
#include "topconn.ch"
#include "apvt100.ch"

#define FINALIZADO "C"

/*
Autor: 	Guilherme Ricci - TOTVS IP - 15/03/2017
Uso:	Baixa de Pre-requisicoes (Solic. Armazem) via coletor
*/

User Function ECOXSA()

	Local cTM 			:= Alltrim(GetMV("ZZ_TMBXSA",,""))
	Local nLinha 		:= 0

	Private cNumSA		:= ""
	Private cProd		:= ""
	Private nQtd		:= 1
	Private nQtdBase	:= 1
	Private cLocal		:= ""
	Private cEnd		:= ""
	Private lSAOk		:= .F.
	Private lProdOK		:= .F.
	Private lQtdOK		:= .F.
	Private lLocal      := .T.
	Private cCC			:= ""
	Private cMensLoc    := "Armazem da Pre-Requisicao diferente da SA. Favor estornar a Pre-Requisicao atual e gerar novamente"
	Private lCCOk		:= .F.
	Private lBaixaSA    := .F.
	Private aProd       := {}

	Public lProERPPlus  := .T.

	IF IsTelNet()

		If Empty(cTM)
			VTAlert("TM nao configurada. Favor configurar o parametro ZZ_TMBXSA com o codigo da TM a ser utilizada", "Erro", .T., 3000, 2)
			Return
		Endif

		While .T.
			cNumSA      := Space(TAMSX3("CP_NUM")[1]) //CriaVar("CP_NUM",.F.)
			lProERPPlus := .T.
			lSAOK       := .F.

			VTClear()
			@ 0,0 VTSay "Baixa Sol. Armazem"
			@ 2,0 VTSay "Num. SA"
			@ 3,0 VTGet cNumSA Pict "@!" F3 "ZZSA" VALID VldSA()
			VTRead()

			IF VTLastKey() == 27 .and. Empty(cNumSA)
				Exit
			EndIf

			VTClearBuffer()

			While lSAOK

				cProd    := CriaVar("CB0_CODET2", .F.)
				cProduto := ""
				lProdOK  := .F.
				nQtd     := 1
				cLocal   := CriaVar("B2_LOCAL", .F.)
				cEnd     := CriaVar("BZ_LOCALIZ",.F.)
				cCC      := CriaVar("D3_CC",.F.)
				lQtdOk   := .F.
				lCCOk    := .F.
				aEnder   := {}

				VTClear()

				@ 0,0 VTSay "Baixa Sol. Armazem"
				@ 2,0 VTSay "Num. SA"
				@ 3,0 VTSay cNumSA
				@ 5,0 VtSay "Produto: " VtGet cProd Pict "@!" F3 "ZZSB1" Valid VldProd()

				VTRead()

				IF VTLastKey() == 27 .and. Empty(cProd)
					Exit
				EndIf

				VTClearBuffer()

				ParamIXB := {}
				aAdd(ParamIXB,Alltrim(cProd))
				aProd    := U_CBRETEAN()
				cProduto := aProd[1]

				// Validaremos pelo SBZ
				dbSelectArea("SBZ")
				dbSetOrder(1)
				dbSeek(xFilial("SBZ") + cProduto)

				If SBZ->BZ_LOCALIZ == "S"

					aEnder := retEnder()

					If !empty(aEnder)
						nLinha := VTaBrowse(0, 0, VTMaxRow(), VTMaxCol(), {"Loc","Endereço", "Quantidade"}, aEnder, {03,11,08},,," ")
					EndIf

					VTClear()

				EndIf

				While lProdOK

					nQtd	:= 1
					cLocal	:= CriaVar("B2_LOCAL", .F.) // Iif(!Empty(aEnder), SCP->CP_LOCAL, 	 CriaVar("BE_LOCAL",.F.)) //If(nLinha > 0, aEnder[nLinha], CriaVar("B2_LOCAL", .F.))
					cEnd	:= CriaVar("BE_LOCALIZ",.F.) // Iif(!Empty(aEnder), aEnder[nLinha][1], CriaVar("BE_LOCALIZ",.F.))
					cCC		:= Iif(!Empty(Alltrim(SCP->CP_CC)), SCP->CP_CC, CriaVar("CP_CC",.F.))
					lQtdOk	:= .F.
					lCCOk	:= .F.

					VTClear()

					IF VTLastKey() == 27
						Exit
					EndIf

					@ 0,0 VTSay SB1->B1_COD
					@ 1,0 VTSay SubStr(SB1->B1_DESC,1,20)
					@ 2,0 VTSay SubStr(SB1->B1_DESC,21,40)
					@ 3,0 VTSay "Saldo SA: " + cValToChar(SCP->CP_QUANT - SCP->CP_QUJE)

					If SBZ->BZ_LOCALIZ == "S"

						@ 4,0 				VTSay "Endereco: "
						@ 5,0 				VTGet cLocal Pict "@!" Valid VldLocal()
						@ 5, Len(cLocal) 	VTSay "-"
						@ 5, Len(cLocal)+1 	VTGet cEnd Pict "@!" When !Empty(cLocal) Valid VldEnd()

					Else

						@ 4,0 VtSay "Armazem: "
						@ 5,0 VtGet cLocal Pict "@!" Valid VldLocal()

					Endif

					@ 6,0 VtSay "Qtd : " 	VTGet nQtd Pict PesqPict("SCP","CP_QUANT") When IIf(SBZ->BZ_LOCALIZ == "S", !Empty(cEnd), !Empty(cLocal)) Valid VldQuant(SBZ->BZ_LOCALIZ == "S")
					@ 7,0 VtSay "C.Cust: " 	VTGet cCc Pict PesqPict("SD3","D3_CC") F3 "CTT"  Valid VldCC()

					VTRead()

					IF VTLastKey() == 27 .And. Empty(cLocal)
						Exit
					EndIf

					VTClearBuffer()

					If lQtdOK .and. lCCOk

						If VTYesNo("Confirma baixa da SA deste produto de "+ cValToChar(nQtd)+" " + SB1->B1_UM +"?", "Atencao", .T.)
							ProcBaixa(cNumSA, SB1->B1_COD, cLocal, IIf(SBZ->BZ_LOCALIZ == "S", cEnd, ""), nQtd /** nQtdBase*/, cTM , cCC)
						Endif

					Endif

					lSAOk := VldSA()

				EndDo

			EndDo

		EndDo

	Else
		Alert("Esta rotina só pode ser utilizada através do coletor de dados (telnet).")
	Endif

Return Nil

Static Function vldSA()

	Local lRet := .F.
	Local aAreaSCP		:= SCP->(GetArea())

	If !Empty(cNumSA)

		SCP->(dbSetOrder(1))

		If SCP->(dbSeek(xFilial("SCP") + cNumSA))

			While SCP->(!eof()) .and. SCP->(CP_FILIAL+CP_NUM) == xFilial("SCP")+cNumSa

				If SCP->CP_STATUS <> "E"

					lRet := .T.

					Exit

				Endif

				SCP->(dbSkip())

			EndDo

			If !lRet
				VTAlert("Esta solicitacao ja possui todos os itens atendidos.", "Atencao", .T., 3000, 2)
			Endif

		Else
			VTAlert("Numero de SA invalido.", "Atencao", .T., 3000, 2)
		Endif

	Else
		VTAlert("Numero de SA vazia.", "Atencao", .T., 3000, 2)

	Endif

	lSAOk := lRet

	RestArea(aAreaSCP)

Return lRet

Static Function vldProd()

	Local lRet 		:= .F.
	Local aEtiq		:= {}
	Local cQuery	:= ""
	Local cLocal 	:= SuperGetMV("ZZ_ARMTRES", .F., "MC")

	If !Empty(cProd)

		aEtiq := CbRetEtiEan(cProd) // Aciona ponto de entrada CBRetEan

		If Empty(aEtiq)
			VTAlert("Etiqueta invalida.", "Erro", .T., 3000, 2)
		Else

			SB1->(DbSetOrder(1))

			If SB1->(DbSeek(xFilial("SB1") + aEtiq[1]))

				cQuery := "SELECT  "+ CRLF
				cQuery += "		R_E_C_N_O_ AS RECNO  "+ CRLF
				cQuery += "FROM "+ RetSqlName("SCP") +" "+ CRLF
				cQuery += "WHERE "+ CRLF
				cQuery += "		D_E_L_E_T_ = ' '  " + CRLF
				cQuery += "		AND CP_FILIAL = '"+xFilial("SCP")+"' " + CRLF
				cQuery += "		AND CP_PRODUTO = '"+ SB1->B1_COD +"'  "+ CRLF
				cQuery += "		AND CP_NUM = '"+ cNumSA +"' "+ CRLF
				cQuery += " 	AND CP_LOCAL <> '"+ cLocal +"' "+ CRLF
				cQuery += "		AND CP_QUJE < CP_QUANT "

				TcQuery cQuery New Alias "qAux"

				qAux->(DbGoTop())

				If qAux->(!Eof())

					SCP->( dbgoto(qAux->RECNO) )

					If SCP->CP_STATUS <> "E" .And. SCP->CP_QUJE < SCP->CP_QUANT

						nQtdBase := aEtiq[2]

						lRet := .T.

					Else
						VTAlert("Produto ja finalizado nesta solicitacao.", "Atencao", .T., 3000, 2)
					Endif

				Else
					VTAlert("Produto nao encontrado nesta solicitacao ao armazem.", "Erro", .T., 3000, 2)
				Endif

				qAux->(dbCloseArea())

			Else
				VTAlert("Produto invalido.", "Erro", .T., 3000, 2)
			Endif

		Endif

	Else

		VTKeyBoard(chr(23))

		Return .F.

	Endif

	lProdOk := lRet

Return lRet

Static Function vldLocal()

	Local lRet := .F.

	If !Empty(cLocal)
		SB2->(dbSetOrder(1))
		If SB2->(dbSeek(xFilial("SB2")+SB1->B1_COD+cLocal))
			lRet := .T.
		Else
			VtAlert("Armazem invalido", "Atencao", .T., 3000, 2)
		Endif
	Endif

	If lRet
		dbSelectArea("SCP")
		SCP->(dbSetOrder(DBNICKORDER("SCP","PRIMOS")))
		SCP->(dbGoTop())
		If SCP->(dbSeek(xFilial("SCP") + cNumSA + cProd ))
			If SCP->CP_LOCAL == cLocal
				lRet := .T.
				lLocal := .T.
			Else
				lRet := .F.
				VtAlert(cMensLoc, "Atencao", .T., 4000, 2)
				lLocal := .F.
			EndIf
		EndIf
	EndIf

Return lRet

Static Function vldEnd()

	Local lRet := .F.

	If lLocal
		If !Empty(cLocal)
			SBE->(dbSetOrder(1))
			If SBE->(dbSeek(xFilial("SBF") + cLocal + cEnd))
				SBF->(dbSetOrder(1))
				If SBF->(dbSeek(xFilial("SBF") + cLocal + cEnd + SB1->B1_COD))
					lRet := .T.
				Else
					VtAlert("Nao ha saldos do produto neste endereco.", "Atencao", .T., , 2)
				Endif
			Else
				VtAlert("Endereco invalido", "Atencao", .T., , 2)
			Endif
		Endif
	Else
		VtAlert(cMensLoc, "Atencao", .T., 4000, 2)
	EndIf

Return lRet

Static Function vldQuant( lLocaliz )

	Local lRet 		:= .F.
	Local nQtdDisp	:= 0
	Local nSaldoSCP	:= SCP->CP_QUANT - SCP->CP_QUJE
	Local aTela		:= VTSave()

	If lLocaliz
		nQtdDisp := SBFSaldo()
	Else
		nQtdDisp := SaldoSB2()
	Endif

	// Adiciona a quantidade disponivel referente a propria solicitacao
	SCQ->(dbSetOrder(1))

	If SCQ->(dbSeek(xFilial("SCQ")+SCP->(CP_NUM+CP_ITEM)))
		nQtdDisp := IIF(nQtdDisp <= 0,SCQ->CQ_QTDISP,nQtdDisp)
	Endif

	If nQtd > nSaldoSCP
		VTAlert("Quantidade digitada maior que o saldo da SA: [SALDO: "+cValToChar(nSaldoSCP)+"].", "Erro", .T., 3000, 2)
	ElseIf nQtdDisp <= 0
		VTAlert("Produto nao possui saldo disponivel neste local" + IIf(lLocaliz, "-endereco.","."), "Erro", .T., 3000, 2)
	Else

		If nQtd > nQtdDisp
			VtAlert("Quantidade solicitada maior que o saldo disponivel. Qtd Disponivel: " + cValToChar(nQtdDisp), "Erro", .T., 3000, 2)
		Else
			lRet := .T.
		Endif

	Endif

	lQtdOK := lRet

	VTClear()
	VTRestore(,,,,aTela)

Return lRet

Static Function vldCC()

	Local lRet := .F.

	If !Empty(cCC)

		CTT->(dbSetOrder(1))

		If CTT->(dbSeek(xFilial("CTT") + cCC))

			If CTT->CTT_CLASSE == "2"
				lRet := .T.
			Else
				VtAlert("Centro de Custo nao e analitico.", "Erro", .T., 3000, 2)
			Endif

		Else
			VTAlert("Centro de custo invalido.", "Atencao", .T., 3000, 2)
		Endif

	Endif

	lCCOk := lRet

Return lRet



Static Function ProcBaixa(cNumSA, cCodProd, cLocal, cEnd, nQtdBaixa, cTM, cCC)

	Local aCamposSD3 := {}
	Local aCamposSCP := {}
	Local aTela      := VtSave()
	Local aAreaAtu   := GetArea()
	Local aAreaSCP   := SCP->(GetArea())

	Private lMsErroAuto := .F.

	//VTClear()
	//@ 4,2 VTSay "Efetuando baixa..."
	VtClearBuffer()

	SCP->(dbSetOrder(1))
	// Atualização do local quando o mesmo for igual a 00
	//
	If cLocal <> SCP->CP_LOCAL
		dbSelectArea("SCP")
		dbSetOrder(1) // CP_FILIAL+CP_NUM+CP_ITEM+DTOS(CP_EMISSAO)
		dbSeek(xFilial("SCP") + SCP->CP_NUM + SCP->CP_ITEM )
		RecLock("SCP",.F.)
		SCP->CP_LOCAL := cLocal
		MsUnlock()

		// Tabela de Pre-requisição.

	Endif

	aCamposSCP := {    	{"CP_NUM"        , SCP->CP_NUM    	,Nil },;
		{"CP_ITEM"       , SCP->CP_ITEM   	,Nil },;
		{"CP_QUANT"      , nQtdBaixa  	  	,Nil }}

	aCamposSD3 := { 	{"D3_TM"         , cTM            	,Nil },;  // Tipo do Mov.
	{"D3_COD"        , SCP->CP_PRODUTO  ,Nil },;
		{"D3_FILIAL"	 , SCP->CP_FILIAL	,Nil },; //ADCIONADO POR EMERSON PEREIRA
	{"D3_LOCAL"      , SCP->CP_LOCAL    ,Nil },;
		{"D3_CC"		 , cCC				,Nil },;
		{"D3_DOC"        , SCP->CP_NUM		,Nil },;  // No.do Docto.
	{"D3_LOCALIZ"	 , cEnd	   		    ,Nil },;
		{"D3_EMISSAO"    , DDATABASE        ,Nil } }

	lMSHelpAuto := .F.
	lMsErroAuto := .F.

	BEGIN TRANSACTION

		MSExecAuto({|v,x,y,z| mata185(v,x,y)},aCamposSCP,aCamposSD3, 1)  // 1 = BAIXA (ROT.AUT)

		If lMsErroAuto

			VTAlert("Ocorreu um erro na baixa. Acione o departamento de TI para verificar o log.", "Erro", .T., 3000, 2)

			VTClearBuffer()

			//  Cria diretorios de controle de processamento dos arquivos XML
			If !ExistDir("\logs_baixaSA\")
				If MakeDir("\logs_baixaSA\") == - 1
					MSGSTOP("Não foi possível criar o diretório " + "\logs_baixaSA\",FunName())
					Return Nil
				EndIf
			EndIf

			MostraErro("\logs_baixaSA\", "Execauto_MATA185_" + UsrRetName(RetCodUsr()) + "_" + DtoS(dDataBase) + "_" + Substr(Time(),1,2) + Substr(Time(),4,2) + ".txt")
//		MostraErro()
			DisarmTransaction()

		Else

			If !lProERPPlus
				VTAlert("Ocorreu um erro na baixa oriundo doERP+. Acione o departamento de TI.", "Aviso", .T., 2000, 1)
			Else
				VTAlert("Baixa realizada!", "Aviso", .T., 2000, 1)
				lBaixaSA := .T.
			Endif
			lProdOk := .F.

		Endif

	END TRANSACTION

	VtClear()
	VtRestore(,,,,aTela)

	RestArea(aAreaSCP)
	RestArea(aAreaAtu)

Return

Static Function retEnder()

	Local aRet		:= {}
	Local cQuery	:= ""
	//Local cBloqueio	:= ""

	cQuery := "SELECT  " + CRLF
	cQuery += "	 BF_LOCALIZ,   " + CRLF
	cQuery += "	 BF_LOCAL,   " + CRLF
	cQuery += "	 BF_QUANT - BF_EMPENHO AS SALDO " + CRLF
	cQuery += " FROM " + RetSqlName("SBF") + " SBF "+ CRLF
	cQuery += " WHERE " + CRLF
	cQuery += "	    SBF.D_E_L_E_T_ = ' '  " + CRLF
	cQuery += "	AND SBF.BF_FILIAL = '"+xFilial("SBF")+"' " + CRLF
	cQuery += "	AND SBF.BF_LOCAL = '"+SCP->CP_LOCAL+"'  " + CRLF
	cQuery += "	AND SBF.BF_PRODUTO = '"+SCP->CP_PRODUTO+"'  " + CRLF
	//cQuery += "	AND BF_QUANT - BF_EMPENHO <> 0 " + CRLF
	cQuery += "	ORDER BY BF_LOCALIZ " + CRLF

	TcQuery cQuery New Alias "qTemp"

	qTemp->(DbGoTop())

	While qTemp->(!Eof())

		aAdd(aRet, {qTemp->BF_LOCAL,qTemp->BF_LOCALIZ, AllTrim(Transform(qTemp->SALDO, "@E 999,999.99"))})

		qTemp->(dbSkip())
	End

	qTemp->(dbCloseArea())

Return aRet

