#Include "Totvs.ch"
#Include "FwMvcDef.ch"

#Define Enter Chr(13)+Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} TME80ALT
Descricao:	Ponto de Entrada que valida a Importação do XML na Rotina 
			Importação de XML da NFe. ( TMSAE80 )

@author Hermiro Júnior
@since 03/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TME80ALT( )

	Local aArea 		as Array
	Local cAliasProc	as Character
	Local aCapa 		as Array
	Local aItems 		as Array
	Local oXmlNota 		as Object
	Local oSay 			as Object
	Local lRet 			as Logical
	Local cPlaca 		as Character

	Local aRetDE5		as Array

	aArea				:= DE5->( FwGetArea() )
	cAliasProc			:= ParamIXB[1]
	aCapa 				:= ParamIXB[2]
	aItems 				:= ParamIXB[3]
	lRet 				:= .F.
	cPlaca 				:= ""
	aRetDE5				:= {}

	If cAliasProc == "DE5"

		oXmlNota			:= ParamIXB[4]

		//-> Chama Rotina de Verificacao de Placa da NFe
		FwMsgRun(, {|oSay| fVerPlaca(oSay, oXmlNota, @lRet, @cPlaca) }, "Processando", "Buscando Placa do Veiculo na Nota...")

		If lRet .And. !Empty( cPlaca )
			FwMsgRun(, {|oSay| fGravaPlaca(oSay, cPlaca, @aCapa, @aItems ) }, "Processando", "Gravando a Placa do Veiculo na Nota...")
		EndIf

		Aadd( aRetDE5, aClone( aCapa ) )
		Aadd( aRetDE5, aClone( aItems ) )

	EndIf

	FwRestArea( aArea )

Return aRetDE5
//-------------------------------------------------------------------
/*/{Protheus.doc} fGravaPlaca
Descricao:	Realiza a Gravação da Placa vindo da Rotina de Importação
			do XML 

@author Hermiro Júnior

@since 04/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fGravaPlaca( oSay, cPlaca, aCapa, aItems )

	Local lAchou 	as Logical
	Local cQuery 	as Character
	Local cQryAlias as Character

	Local nPosPlaca	as Numeric

	lAchou 		:= .F.
	nPosPlaca	:= 0
	cQuery 		:= ""
	cQryAlias	:= ""

	//-> Busca o cadastro desta placa
	dbSelectArea("DA3")
	DA3->( dbSetOrder(1) )
	If !MsSeek( xFilial("DA3") + PadR( cPlaca, TamSX3("DA3_COD")[1] ) )
		DA3->( dbGoTop() )
		DA3->( dbSetOrder(3) )
		If MsSeek( xFilial("DA3") + PadR( cPlaca, TamSX3("DA3_COD")[1] ) )
			lAchou 		:= .T.
		EndIf
	Else
		lAchou := .T.
	EndIf

	If lAchou
		//-> Realiza a Gravação da Primeira Placa
		nPosPlaca	:=  aScan( aCapa, {|x| AllTrim(x[1]) == "DE5_XPLCNF"})
		If nPosPlaca > 0
			aCapa[ nPosPlaca ][2] := cPlaca
		Else
			Aadd( aCapa, {"DE5_XPLCNF"	, cPlaca, Nil })
		EndIf
	EndIf


	//-> Realiza a Gravação das Composições
	cQuery += "SELECT 																												"+Enter
	cQuery += "		*		 																										"+Enter
	cQuery += "FROM "+RetSqlName("DA3")+" DA3 																						"+Enter
	cQuery += "WHERE 																												"+Enter
	cQuery += "(DA3_XCDRB1 = '"+cPlaca+"' OR DA3_XCDRB2 = '"+cPlaca+"' OR DA3_XCDRB3 = '"+cPlaca+"') AND 	"+Enter
	cQuery += "DA3.D_E_L_E_T_ = ''																									"+Enter

	cQryAlias := MpSysOpenQuery( ChangeQuery(cQuery) )

	dbSelectArea(cQryAlias)

	If (cQryAlias)->(!Eof() )

		//-> Placa da Composição
		nPosPlaca	:=  aScan( aCapa, {|x| AllTrim(x[1]) == "DE5_PLACA"})
		If nPosPlaca > 0
			aCapa[ nPosPlaca ][2] := (cQryAlias)->DA3_PLACA
		Else
			Aadd( aCapa, {"DE5_PLACA"	, (cQryAlias)->DA3_PLACA, Nil })
		EndIf

		//-> Placa do Reboque 1
		If !Empty( (cQryAlias)->DA3_XCDRB1 )
			nPosPlaca	:=  aScan( aCapa, {|x| AllTrim(x[1]) == "DE5_PLARB1"})
			If nPosPlaca > 0
				aCapa[ nPosPlaca ][2] := (cQryAlias)->DA3_XCDRB1
			Else
				Aadd( aCapa, {"DE5_PLARB1"	, (cQryAlias)->DA3_XCDRB1, Nil })
			EndIf
		EndIf

		//-> Placa do Reboque 2
		If !Empty( (cQryAlias)->DA3_XCDRB2 )
			nPosPlaca	:=  aScan( aCapa, {|x| AllTrim(x[1]) == "DE5_PLARB2"})
			If nPosPlaca > 0
				aCapa[ nPosPlaca ][2] := (cQryAlias)->DA3_XCDRB2
			Else
				Aadd( aCapa, {"DE5_PLARB2"	, (cQryAlias)->DA3_XCDRB2, Nil })
			EndIf
		EndIf

		//-> Placa do Reboque 3
		If !Empty( (cQryAlias)->DA3_XCDRB3 )
			nPosPlaca	:=  aScan( aCapa, {|x| AllTrim(x[1]) == "DE5_PLARB3"})
			If nPosPlaca > 0
				aCapa[ nPosPlaca ][2] := (cQryAlias)->DA3_XCDRB3
			Else
				Aadd( aCapa, {"DE5_PLARB3"	, (cQryAlias)->DA3_XCDRB3, Nil })
			EndIf
		EndIf

	Else
		//-> Placa da Composição
		nPosPlaca	:=  aScan( aCapa, {|x| AllTrim(x[1]) == "DE5_PLACA"})
		If nPosPlaca > 0
			aCapa[ nPosPlaca ][2] := cPlaca
		Else
			Aadd( aCapa, {"DE5_PLACA"	, cPlaca, Nil })
		EndIf

	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fVerPlaca
Descricao: 	Funcao que Analisa se tem dados da Placa na TAG InfCPL

@author Hermiro Júnior
@since 03/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fVerPlaca( oSay, oXmlNota, lRet, cPlaca  )

	Local cInfoAdic 	as Character
	Local cInfoPlaca 	as Character

	Default oSay 		:= Nil
	Default oXmlNota	:= Nil
	Default lRet		:= .F.
	Default cPlaca 		:= ""


	//-> [ Etapa de Obtenção de Dados para Gravacao ]
	If ValType( XmlChildEx(oXmlNota:_InfNfe:_TRANSP,"_VEICTRANSP") ) == "O"

		If ValType( XmlChildEx(oXmlNota:_InfNfe:_TRANSP:_VEICTRANSP,"_PLACA") ) == "O" .And. !Empty( AllTrim( oXmlNota:_InfNfe:_TRANSP:_VEICTRANSP:_PLACA:TEXT) )
			cPlaca	:= AllTrim( oXmlNota:_InfNfe:_TRANSP:_VEICTRANSP:_PLACA:TEXT)
			lRet 	:= .T.
		EndIf

	EndIf

	If Empty( cPlaca )
		//-> Tenta Buscar pela InfAdic
		If ValType( XmlChildEx(oXmlNota:_InfNfe:_infAdic,"_INFCPL") ) == "O" .And. !Empty( AllTrim(oXmlNota:_InfNfe:_infAdic:_infCpl:Text) )

			cInfoAdic	:= AllTrim(oXmlNota:_InfNfe:_infAdic:_infCpl:Text)

			If !Empty( cInfoAdic )
				//-> Realizar Busca do Valor do Frete
				If At("Placa:", cInfoAdic ) > 0 .Or. At("PLACA:", cInfoAdic ) > 0 .Or. At("Placas:", cInfoAdic )  .Or. At("PLACAS:", cInfoAdic )

					If At("Placa:", cInfoAdic ) > 0
						cInfoPlaca	:= AllTrim(SubStr( cInfoAdic, At("Placa:", cInfoAdic ) + Len("Placa:"), Len( cInfoAdic ) ) )
						cPlaca		:= AllTrim( SubStr(cInfoPlaca, 1, At(" ", cInfoPlaca )) )
						lRet 		:= .T.
					ElseIf At("Placas:", cInfoAdic ) > 0
						cInfoPlaca	:= AllTrim(SubStr( cInfoAdic, At("Placas:", cInfoAdic ) + Len("Placas:"), Len( cInfoAdic ) ))
						cPlaca		:= AllTrim( SubStr(cInfoPlaca, 1, At(" ", cInfoPlaca )) )
						lRet 		:= .T.
					ElseIf At("PLACA:", cInfoAdic ) > 0
						cInfoPlaca	:= AllTrim(SubStr( cInfoAdic, At("PLACA:", cInfoAdic ) + Len("PLACA:"), Len( cInfoAdic ) ))
						cPlaca		:= AllTrim( SubStr(cInfoPlaca, 1, At(" ", cInfoPlaca ) ) )
						lRet 		:= .T.
					ElseIf At("PLACAS:", cInfoAdic ) > 0
						cInfoPlaca	:= AllTrim(SubStr( cInfoAdic, At("PLACAS:", cInfoAdic ) + Len("PLACAS:"), Len( cInfoAdic ) ))
						cPlaca		:= AllTrim( SubStr(cInfoPlaca, 1, At(" ", cInfoPlaca )) )
						lRet 		:= .T.
					EndIf

				EndIf

			EndIf

		EndIf

	EndIf

Return lRet
