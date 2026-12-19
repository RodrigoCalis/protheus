#Include "Totvs.ch"

#Define Enter Chr(13) + Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} TMA460GRV
Descricao:	Ponto de Entrada no final da Gravação da Coleta 

@author Hermiro Júnior
@since 20/04/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TMA460GRV( )

	Local nOpc 		as Numeric
	Local cFilDoc 	as Character
	Local cDoc 		as Character
	Local cSerie	as Character


	nOpc 		:= ParamIxb[1]
	cFilDoc		:= PadR( ParamIxb[2], TamSX3("DT5_FILDOC")[1] )
	cDoc		:= PadR( ParamIxb[3], TamSX3("DT5_DOC")[1] )
	cSerie 		:= DT5->DT5_SERIE

	If ( nOpc == 3 .Or. nOpc == 4 ) .And. !Empty( cFilDoc ) .And. !Empty( cDoc ) .And. !Empty( cSerie )
		FwMsgRun(, {|oSay| fGrvVeic( cFilDoc, cDoc, cSerie ) }, "Processando", "TMA460GRV - Gravando dados dos Veiculos...")
	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fGrvVeic
Descricao:	Realiza a Gravação dos dados de Veiculos 

@author Hermiro Júnior
@since 21/04/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fGrvVeic( cFilDoc, cDoc, cSerie )


	//-> Posiciona Origem dos dados de Veiculo - Agendamento
	dbSelectArea("DF1")
	DF1->( dbSetOrder(1) )
	MsSeek( xFilial("DF1") + DF0->DF0_NUMAGE )

	//-> DT5 - SOLICITACAO DE COLETA
	dbSelectArea("DT5")
	If DT5->( DT5_FILDOC + DT5_DOC + DT5_SERIE ) == ( cFilDoc +  cDoc + cSerie )
		RecLock( "DT5", .F. )
		Replace		DT5->DT5_XCDVEI		With 	 	DF1->DF1_XCDVEI
		Replace		DT5->DT5_XCDRB1		With 	 	DF1->DF1_XCDRB1
		Replace		DT5->DT5_XCDRB2		With 	 	DF1->DF1_XCDRB2
		Replace		DT5->DT5_XCDRB3		With 	 	DF1->DF1_XCDRB3
		Replace		DT5->DT5_XCDMOT		With 	 	DF1->DF1_XCDMOT
		Replace		DT5->DT5_XNMMOT		With 	 	DF1->DF1_XNMMOT
		DT5->( MsUnlock() )
	EndIf

Return
