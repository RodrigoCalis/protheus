#Include "Totvs.ch"

#Define Enter Chr(13)+Chr(10)

//-------------------------------------------------------------------
/*/{Protheus.doc} PE_TMCALFRE
Descricao: Ponto de Entrada que manipula os dados de calculo de Frete 

@author Hermiro Júnior
@since 23/07/2025
@version 1.0

@Param:

/*/
//-------------------------------------------------------------------
User Function TMCALFRE()

	Local aRet 		as Array
	Local lRet	 	as Logical
	Local oSay 		as Object

	aRet 			:= {}//ParamIXB[1]
	oSay 			:= Nil
	lRet 			:= .F.

	//-> Verifica se há Rota Cadastrada na DTC
	If !Empty( M->DTC_XROTA )
		//-> Chama Funcao que verifica se há composição de Frete
		FwMsgRun(, {|oSay| U_fVldPedagio( oSay, @lRet ) }, "Processando", "Verificando se há composição de pedagio na tabela de Frete.....")

		//-> Realiza a Insercao dos dados do Pedagio Calculado
		If lRet
			FwMsgRun(, {|oSay| fProcPedagio( oSay, @aRet ) }, "Processando", "Processando dados do Pedagio...")
		EndIf

	EndIf

Return aRet
//-------------------------------------------------------------------
/*/{Protheus.doc} fVldPedagio
Descricao:	Funcao que valida se o componente de Frete Pedagio 
			está na composição da tabela de frete.

@author Hermiro Júnior
@since 25/07/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function fVldPedagio( oSay, lRet )

	Local cCompPdg		as Character
	Local aTabFre		as Array
	Local aCompFrete 	as Array
	Local cTabFre		as Character
	Local cTipTab		as Character

	cCompPdg		:= SuperGetMV("ES_CMPPDG", .F., "42") //-> Confirmar
	aTabFre			:= {}
	aCompFrete		:= {}
	cTabFre			:= ""
	cTipTab			:= ""

	aTabFre := TmsTabFre( M->DTC_CLICAL, M->DTC_LOJCAL, M->DTC_SERVIC, M->DTC_TIPFRE, M->DTC_CODNEG )

	If !Empty(aTabFre)
		cTabFre   := aTabFre[1]
		cTipTab   := aTabFre[2]
	EndIf


	If !Empty( cTabFre ) .And. !Empty(cTipTab)

		dbSelectArea("DVE")
		DVE->( dbSetOrder(1) )
		If MsSeek( xFilial("DVE") + PadR( cTabFre, TamSX3("DVE_TABFRE")[1] ) + PadR( cTipTab, TamSX3("DVE_TIPTAB")[1] )  )

			While DVE->(!Eof() ) .And. AllTrim( DVE->DVE_TABFRE ) == AllTrim(cTabFre) .And. AllTrim( DVE->DVE_TIPTAB ) == AllTrim(cTipTab)

				If AllTrim( cCompPdg ) == AllTrim( DVE->DVE_CODPAS )
					lRet := .T.
				EndIf

				dbSelectArea("DVE")
				DVE->( dbSkip() )
			End

		EndIf
	EndIf

Return lRet
//-------------------------------------------------------------------
/*/{Protheus.doc} fProcPedagio
Descricao:	Funcao de Processamento dos dados para obtenção do 
			Pedagio

@author Hermiro Júnior
@since 25/07/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fProcPedagio( oSay, aRet )

	Local cCodRot 		as Character
	Local cCompPdg		as Character

	Local aProcEixos 	as Array

	Local nQtdEixo 		as Numeric
	Local nVlrEixos 	as Numeric
	Local nVlrPedagio 	as Numeric
	Local nX 			as Numeric

	cCodRot			:= AllTrim( M->DTC_XROTA )
	aProcEixos		:= {}
	nQtdEixo		:= 0
	nVlrEixos		:= 0
	nVlrPedagio		:= 0
	nX 				:= 0
	cCompPdg		:= SuperGetMV("ES_CMPPDG", .F., "42") //-> Confirmar

	//-> Obtem a Quantidade de Eixos da Composição dos Veiculos
	nQtdEixo		+= U_fGetEixos( DTC->DTC_XCDVEI ) //-> Cavalo
	nQtdEixo		+= U_fGetEixos( DTC->DTC_XCDRB1 ) //-> Careta 1
	nQtdEixo		+= U_fGetEixos( DTC->DTC_XCDRB2 ) //-> Careta 2
	nQtdEixo		+= U_fGetEixos( DTC->DTC_XCDRB3 ) //-> Careta 3


	aProcEixos		:= U_fGetVlrEixos(cCodRot)

	For nX := 1 to Len( aProcEixos )

		//-> Varre as Sequencias da Rota
		If 	aProcEixos[nX][2] == '1' .Or. aProcEixos[nX][2] == '2' //-> Ida ou Volta
			nVlrEixos += aProcEixos[nX][3]

		ElseIf aProcEixos[nX][2] == '3' //-> Ida E Volta
			nVlrEixos += ( aProcEixos[nX][3] * 2 )
		EndIf

	Next nX


	//-> Se valor Diferente de 0
	//-> Adiciona no Vetor de Retorno do PE
	If nVlrEixos > 0
		//-> TOTAL = VLR TOTAL DE TODOS OS EIXOS * QUANTIDADE DE EIXOS DA COMPOSIÇÃO
		nVlrPedagio	:= ( nVlrEixos * nQtdEixo )

		/*
		//-> Confirmar com o Bruno
		If AllTrim( M->DTC_DISTIV ) == '1' //Ida e Volta = SIM
			nVlrPedagio := ( nVlrPedagio * 2 )
		EndIf
		*/

		//-> Adiciona no Retorno do PE o Valor do Pedagio
		aAdd( aRet, { cCompPdg, nVlrPedagio } )

		//-> Grava Informacao de Frete na DVR
		dbSelectArea("DVR")
		DVR->( dbSetOrder(1) )
		If MsSeek( xFilial("DVR") + M->DTC_FILORI + M->DTC_LOTNFC + M->DTC_CLIREM + M->DTC_LOJREM )
			RecLock("DVR", .F.)
		Else
			RecLock("DVR", .T.)
		EndIf

		Replace DVR->DVR_FILIAL			With 		xFilial("DVR")
		Replace DVR->DVR_FILORI			With 		M->DTC_FILORI
		Replace DVR->DVR_LOTNFC			With 		M->DTC_LOTNFC
		Replace DVR->DVR_CLIREM			With 		M->DTC_CLIREM
		Replace DVR->DVR_LOJREM			With 		M->DTC_LOJREM
		Replace DVR->DVR_CLIDES			With 		M->DTC_CLIDES
		Replace DVR->DVR_LOJDES			With 		M->DTC_LOJDES
		Replace DVR->DVR_SERVIC			With 		M->DTC_SERVIC

		nPosNumNFC := aScan(aHeader, {|x| AllTrim(x[2]) == "DTC_NUMNFC"})
		If nPosNumNFC > 0
			Replace DVR->DVR_NUMNFC			With 	aCols[n][nPosNumNFC]
		EndIf

		nPosSerNFC := aScan(aHeader, {|x| AllTrim(x[2]) == "DTC_SERNFC"})
		If nPosSerNFC > 0
			Replace DVR->DVR_SERNFC			With 	aCols[n][nPosSerNFC]
		EndIf

		nPosProd 	:= aScan(aHeader, {|x| AllTrim(x[2]) == "DTC_CODPRO"})
		If nPosProd > 0
			Replace DVR->DVR_CODPRO			With 	aCols[n][nPosProd]
		EndIf

		Replace DVR->DVR_CODPAS			With 		cCompPdg
		Replace DVR->DVR_VALOR			With 		nVlrPedagio
		Replace DVR->DVR_CODNEG			With 		M->DTC_CODNEG

		DVR->( MsUnlock() )

	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fGetVlrEixos
Descricao:	Funcao que Obtem os valores dos Eixos baseado na Rota 
			Informada no Transporte

@author Hermiro Júnior
@since 25/07/2025
@version 1.0
/*/
//-------------------------------------------------------------------	
User Function fGetVlrEixos( cCodRot )

	Local aEixos 	as Array

	aEixos 			:= {}

	dbSelectArea("DU2")
	DU2->( dbSetOrder(1) )
	If MsSeek( xFilial("DU2") + PadR(cCodRot, TamSX3("DTC_XROTA")[1]) )

		//-> Varre Seq de Pedagios
		While DU2->( !Eof() ) .And. AllTrim(cCodRot) == AllTrim(DU2->DU2_ROTA)

			//-> Posicionar nas Pracas de Pedagio para obter o valor por eixo
			dbSelectArea("DU0")
			DU0->( dbSetOrder(1) )

			If MsSeek( xFilial("DU0") + DU2->DU2_CODROD + DU2->DU2_SEQPDG  )
				nVlrEixo	:= DU0->DU0_VALEIX
			Else
				nVlrEixo	:= 0
			EndIf

			//-> Guarda os dados da Rota x Rodovias para Procesamento Posterior
			aAdd( aEixos, { DU2->DU2_SEQPDG, AllTrim(DU2->DU2_SENTID), nVlrEixo } )

			dbSelectArea("DU2")
			DU2->(dbSkip())
		End

	EndIf

Return aEixos
//-------------------------------------------------------------------
/*/{Protheus.doc} fGetEixos
Descricao:	Funcao que obtem os dados de Eixo dos Veiculos que serão
			usados no Frete

@author Hermiro Júnior
@since 25/07/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function fGetEixos( cCodVei )

	Local nQtde 	as Numeric

	nQtde			:= 0

	dbSelectArea("DA3")
	DA3->( dbSetOrder(1) )
	If MsSeek( xFilial("DA3") + PadR(cCodVei, TamSX3("DA3_COD")[1]) )
		nQtde	:= DA3->DA3_QTDEIX
	EndIf

Return nQtde
