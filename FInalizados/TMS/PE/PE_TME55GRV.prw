#Include "Totvs.ch"

#Define Enter Chr(13) + Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} PE_TME55GRV
Descricao:	Gravação da NF na Rotina de importação de XML 

@author Hermiro Júnior
@since 05/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TME55GRV()

	Local oSay

	Private aCodRegioes 	as Array
	Private cCodRota		as Character

	oSay 					:= Nil
	aCodRegioes				:= {}
	cCodRota				:= ""

	If isBlind()

		//-> Chama Rotina de Verificacao de Placa da NFe
		fGrvTpVei(oSay )

		//-> Chama Rotina de Analise e Gravação da Rota
		fOrqRota(oSay )

	Else
		//-> Chama Rotina de Verificacao de Placa da NFe
		FwMsgRun(, {|oSay| fGrvTpVei(oSay ) }, "Processando", "Gravando o tipo de veiculo na tabela DEU..")

		//-> Chama Rotina de Analise e Gravação da Rota
		FwMsgRun(, {|oSay| fOrqRota(oSay ) }, "Processando", "Processando a Rota da NF do Cliente...")

	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fGrvTpVei
Descricao:	Grava o Tipo de Veiculo na tabela DEU 

@author Hermiro Júnior
@since 06/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fGrvTpVei( oSay )

	Local cPlaca 	as Character
	Local cCvTpVei 	as Character
	Local c1TpVei 	as Character
	Local c2TpVei 	as Character
	Local c3TpVei 	as Character

	cPlaca		:= ""
	cCvTpVei	:= ""
	c1TpVei		:= ""
	c2TpVei		:= ""
	c3TpVei		:= ""

	If !Empty(DE5->DE5_PLACA)
		cPlaca := DE5->DE5_PLACA
	Else
		cPlaca := DE5->DE5_XPLCNF
	EndIf

	//-> Posiciona a Placa
	dbSelectArea("DA3")
	DA3->( dbSetOrder(1) )
	If !MsSeek( xFilial("DA3") + PadR( cPlaca, TamSX3("DA3_COD")[1] ) )
		DA3->( dbGoTop() )
		DA3->( dbSetOrder(3) )
		If MsSeek( xFilial("DA3") + PadR( cPlaca, TamSX3("DA3_COD")[1] ) )
			cCvTpVei	:=  DA3->DA3_TIPVEI
		EndIf
	Else
		cCvTpVei	:=  DA3->DA3_TIPVEI
	EndIf

	//-> Captura o Tipo de Veiculo
	c1TpVei		:= fPesqPlaca( DE5->DE5_PLARB1, "TIPVEI")
	c2TpVei		:= fPesqPlaca( DE5->DE5_PLARB2, "TIPVEI")
	c3TpVei		:= fPesqPlaca( DE5->DE5_PLARB3, "TIPVEI")


	If !Empty( cCvTpVei ) .Or. !Empty( c1TpVei ) .Or. !Empty( c2TpVei )  .Or. !Empty( c3TpVei )

		//-> Realiza a Gravação do Tipo de Veiculo
		dbSelectArea("DEU")
		DEU->( dbSetOrder(1) )

		//-> Realiza as gravações do Veiculos da NF
		If MsSeek( xFilial("DEU") + DE5->DE5_CGCREM + DE5->DE5_DOC + DE5->DE5_SERIE )
			RecLock("DEU", .F.)
		Else
			RecLock("DEU", .T.)
		EndIf

		Replace DEU->DEU_FILIAL 		With 		xFilial("DEU")
		Replace DEU->DEU_CGCREM 		With 		DE5->DE5_CGCREM
		Replace DEU->DEU_DOC	 		With 		DE5->DE5_DOC
		Replace DEU->DEU_SERIE	 		With 		DE5->DE5_SERIE
		Replace DEU->DEU_ITEM	 		With 		StrZero( 1, TamSX3("DEU_ITEM")[1] )

		//-> Grava Conforme a Logica abaixo na DEU
		If 	!Empty( c3TpVei )
			Replace DEU->DEU_TIPVEI 		With 	c3TpVei
		ElseIf !Empty( c2TpVei )
			Replace DEU->DEU_TIPVEI 		With 	c2TpVei
		ElseIf !Empty( c1TpVei )
			Replace DEU->DEU_TIPVEI 		With 	c1TpVei
		ElseIf !Empty( cCvTpVei )
			Replace DEU->DEU_TIPVEI 		With 	cCvTpVei
		EndIf

		Replace DEU->DEU_QTDVEI 		With 		1

		DEU->( Msunlock() )

	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fPesqPlaca
Descricao:	Retorna a Pesquisa na DA3 - Veiculos

@author Hermiro Júnior
@since 30/07/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fPesqPlaca( cCodPlaca, cRetorno )

	Local xRet 			as Undefined

	Default cCodPlaca	:= ""

	xRet 				:= ""

	//-> Busca o cadastro desta placa
	dbSelectArea("DA3")
	DA3->( dbSetOrder(1) )
	If !MsSeek( xFilial("DA3") + PadR( cCodPlaca, TamSX3("DA3_COD")[1] ) )
		DA3->( dbGoTop() )
		DA3->( dbSetOrder(3) )
		If MsSeek( xFilial("DA3") + PadR( cCodPlaca, TamSX3("DA3_COD")[1] ) )

			If cRetorno == "TIPVEI"
				xRet := DA3->DA3_TIPVEI
			EndIf
		EndIf

	Else

		If cRetorno == "TIPVEI"
			xRet := DA3->DA3_TIPVEI
		EndIf

	EndIf

Return xRet
//-------------------------------------------------------------------
/*/{Protheus.doc} fOrqRota
Descricao:	Funcao que Orquestra os Processamentos da Obtencao da Rota 
			para calculo do Pedagio

@author Hermiro Júnior
@since 09/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fOrqRota( oSay )

	Local lRet 		as Logical

	lRet			:= .T.

	//-> Valida os dados
	If IsBlind()
		lRet := VldDataRota( oSay )
	Else
		//-> Chama Rotina de Analise e Gravação da Rota
		FwMsgRun(, {|oSay| lRet := VldDataRota( oSay ) }, "Processando", "Obtendo o código da Rota....")
	EndIf

	//-> Obtem a Rota para Gravacao na DE5
	If lRet
		lRet := GetRota( oSay )
	Else
		//-> Chama Rotina de Analise e Gravação da Rota
		FwMsgRun(, {|oSay| lRet := GetRota( oSay ) }, "Processando", "Obtendo o código da Rota....")
	EndIf


	//-> Grava a Rota na NF do Cliente
	If lRet
		RecLock( "DE5", .F. )
		Replace DE5->DE5_XROTA 		With cCodRota
		DE5->( MsUnlock() )
	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} GetRota
Descricao: Obtem codigo da Rota  

@author Hermiro Júnior
@since 10/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function GetRota( oSay )

	Local lRet 			as Logical
	Local cQuery 		as Character
	Local cTrbAlias 	as Character

	lRet 				:= .F.
	cQuery 				:= ""
	cTrbAlias			:= ""

	//-> Cria a Query de Busca dos dados para obter a Rota
	cQuery += "	SELECT										"+Enter
	cQuery += "		DA8_COD									"+Enter
	cQuery += "	FROM "+RetSqlName("DA8")+" DA8				"+Enter
	cQuery += "	WHERE										"+Enter
	cQuery += "		DA8_FILIAL = '"+xFilial("DA8")+"' AND	"+Enter
	cQuery += "		DA8_CDRORI	= '"+aCodRegioes[1]+"' AND 	"+Enter
	cQuery += "		DA8_XCDDES	= '"+aCodRegioes[2]+"' AND 	"+Enter
	cQuery += "		DA8.D_E_L_E_T_ = ''						"+Enter

	cTrbAlias	:=	MpSysOpenQuery( ChangeQuery(cQuery) )

	dbSelectArea(cTrbAlias)

	If (cTrbAlias)->( !Eof() )
		lRet := .T.
		cCodRota	:= AllTrim((cTrbAlias)->DA8_COD)
	EndIf

Return lRet
//-------------------------------------------------------------------
/*/{Protheus.doc} VldDataRota
	Descricao: 	Valida e captura os dados para obtencao das Rotas de
	Origem e Destino na NF do Cliente

	@author Hermiro Júnior
	@since 10/08/2025
	@version 1.0
/*/
//-------------------------------------------------------------------
Static Function VldDataRota( oSay )

	Local lRet 			as Logical
	Local cCGCExp 		as Character
	Local cCGCReceb		as Character

	Local cCodRegOrig 	as Character
	Local cCodRegDest 	as Character

	cCGCExp				:= ""
	cCGCReceb			:= ""
	lRet 				:= .T.
	cCodRegOrig			:= ""
	cCodRegDest			:= ""


	//-> Obtem CNPJ da Origem
	If !Empty( DE5->DE5_CGCEXP )
		cCGCExp			:= DE5->DE5_CGCEXP

	ElseIf !Empty( DE5->DE5_CGCREM )
		cCGCExp			:= DE5->DE5_CGCREM

	EndIf

	//-> Obtem CNPJ do Destino
	If !Empty( DE5->DE5_CGCREC )
		cCGCReceb		:= DE5->DE5_CGCREC

	ElseIf !Empty( DE5->DE5_CGCREM )
		cCGCReceb		:= DE5->DE5_CGCDES

	EndIf

	If Empty( cCGCExp )
		lRet := .F.
		If !isBlind()
			FwAlertError("Erro ao Obter os dados da ORIGEM para Calculo da Rota x Destino.", "PE_TME55GRV")
		EndIf
	EndIf

	If Empty( cCGCReceb )
		lRet := .F.
		If !isBlind()
			FwAlertError("Erro ao Obter os dados da DESTINO para Calculo da Rota x Destino.", "PE_TME55GRV")
		EndIf
	EndIf


	//-> Pegar os códigos de Origem e Destino no Cadastro de Clientes

	dbSelectArea("SA1")
	SA1->( dbSetOrder(3) )
	If MsSeek( xFilial("SA1") + cCGCExp )
		cCodRegOrig	:= SA1->A1_CDRDES
	EndIf

	dbSelectArea("SA1")
	SA1->( dbSetOrder(3) )
	If MsSeek( xFilial("SA1") + cCGCReceb )
		cCodRegDest	:= SA1->A1_CDRDES
	EndIf


	If Empty( cCodRegOrig )
		lRet := .F.
		If !isBlind()
			FwAlertError("Erro ao Obter os dados da ORIGEM para Calculo da Rota x Destino.", "PE_TME55GRV")
		EndIf
	Else
		aAdd( aCodRegioes, cCodRegOrig )

	EndIf

	If Empty( cCodRegDest )
		lRet := .F.
		If !isBlind()
			FwAlertError("Erro ao Obter os dados da DESTINO para Calculo da Rota x Destino.", "PE_TME55GRV")
		EndIf
	Else
		aAdd( aCodRegioes, cCodRegDest )

	EndIf

Return lRet
