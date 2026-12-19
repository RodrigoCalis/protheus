#Include "Totvs.ch"

#Define Enter Chr(13)+Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} PE_TM200OK
Descricao 

@author Hermiro Júnior
@since 20/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TM200OK()

	Local lRet 		 as Logical

	lRet 		:= .T.

	//-> Chama a Rotina de Calcula de Pedagio
	U_fCalcPedagio( )

Return lRet
//-------------------------------------------------------------------
/*/{Protheus.doc} fCalcPedagio
Descricao:  

@author Hermiro Júnior
@since 20/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function fCalcPedagio( )

	Local oSay 		as Object
	Local lRet 		as Logical

	Local aRet 		as Array

	lRet 			:= .F.
	oSay 			:= Nil
	aRet 			:= {}

	dbSelectArea("DTC")
	DTC->( dbSetOrder(1) )
	If MsSeek( xFilial("DTC") + DTP->DTP_FILORI +  DTP->DTP_LOTNFC)

		If !Empty( DTC->DTC_XROTA )

			//-> Joga em
			//-> Chama Funcao que verifica se há composição de Frete
			FwMsgRun(, {|oSay| U_fValidaPed( oSay, @lRet ) }, "Processando", "Verificando se há composição de pedagio na tabela de Frete.....")

			//-> Realiza a Insercao dos dados do Pedagio Calculado
			If lRet
				FwMsgRun(, {|oSay| fProcPedagio( oSay, @aRet ) }, "Processando", "Processando dados do Pedagio...")
			EndIf

		EndIf

	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} PE_TM200OK
Descricao 

@author Hermiro Júnior
@since 20/08/2025
@version 1.0

@Param:

/*/
//-------------------------------------------------------------------
User Function fValidaPed( oSay, lRet )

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

	aTabFre := TmsTabFre( DTC->DTC_CLICAL, DTC->DTC_LOJCAL, DTC->DTC_SERVIC, DTC->DTC_TIPFRE, DTC->DTC_CODNEG )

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

	cCodRot			:= AllTrim( DTC->DTC_XROTA )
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
		If AllTrim( DTC->DTC_DISTIV ) == '1' //Ida e Volta = SIM
			nVlrPedagio := ( nVlrPedagio * 2 )
		EndIf
		*/

		//-> Adiciona no Retorno do PE o Valor do Pedagio
		aAdd( aRet, { cCompPdg, nVlrPedagio } )


		//-> Grava Informacao de Frete na DVR
		dbSelectArea("DVR")
		DVR->( dbSetOrder(1) )
		If MsSeek( xFilial("DVR") + DTC->DTC_FILORI + DTC->DTC_LOTNFC + DTC->DTC_CLIREM + DTC->DTC_LOJREM )
			RecLock("DVR", .F.)
		Else
			RecLock("DVR", .T.)
		EndIf

		Replace DVR->DVR_FILIAL			With 		xFilial("DVR")
		Replace DVR->DVR_FILORI			With 		DTC->DTC_FILORI
		Replace DVR->DVR_LOTNFC			With 		DTC->DTC_LOTNFC
		Replace DVR->DVR_CLIREM			With 		DTC->DTC_CLIREM
		Replace DVR->DVR_LOJREM			With 		DTC->DTC_LOJREM
		Replace DVR->DVR_CLIDES			With 		DTC->DTC_CLIDES
		Replace DVR->DVR_LOJDES			With 		DTC->DTC_LOJDES
		Replace DVR->DVR_SERVIC			With 		DTC->DTC_SERVIC
		Replace DVR->DVR_NUMNFC			With 		DTC->DTC_NUMNFC
		Replace DVR->DVR_SERNFC			With 		DTC->DTC_SERIE
		Replace DVR->DVR_CODPRO			With 		DTC->DTC_CODPRO
		Replace DVR->DVR_CODPAS			With 		cCompPdg
		Replace DVR->DVR_VALOR			With 		nVlrPedagio
		Replace DVR->DVR_CODNEG			With 		DTC->DTC_CODNEG

		DVR->( MsUnlock() )

	EndIf

Return

