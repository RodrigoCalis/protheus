#Include "Totvs.ch"
//-------------------------------------------------------------------
/*/{Protheus.doc} TM200DT6
Descricao:	Ponto de Entrada na Gravação do Doc de Transporte 

@author Hermiro Júnior
@since 01/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TM200DT6( )

	Local aAreaDT6 		as Array
	Local aAreaDTC 		as Array

	aAreaDT6	:= DT6->( FwGetArea() )
	aAreaDTC	:= DTC->( FwGetArea() )

	FwMsgRun(, {|oSay| fUpdVeic( DT6->DT6_FILORI, DT6->DT6_LOTNFC, DT6->DT6_FILDOC, DT6->DT6_DOC, DT6->DT6_SERIE ) }, "Processando", "TM200DT6 - Gravando dados dos Veiculos...")

	FwRestArea( aAreaDT6 )
	FwRestArea( aAreaDTC )

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fUpdVeic
Descricao: 	Funcao que Realiza a Gravação dos dados do Veiculo no 
			Doc de Transporte

@author Hermiro Júnior
@since 01/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fUpdVeic( cFilOri, cLote, cFilDoc, cDoc, cSerie )


	Default cFilOri 	:= ""
	Default cLote 		:= ""
	Default cFilDoc 	:= ""
	Default cDoc		:= ""
	Default cSerie		:= ""

	//-> Realiza Gravação Mediante existencia do campo
	If DT6->( FieldPos("DT6_XCDVEI") ) > 0

		//-> Obtem os dados da DTC -Doc Cliente de Transporte
		dbSelectArea("DTC")
		DTC->( dbSetOrder(3) )

		//-> DT6 - Documentos de Transporte
		If MsSeek( xFilial("DTC") + cFilDoc + cDoc + cSerie )

			While DTC->( !Eof() ) .And. cFilDoc == DTC->DTC_FILDOC .And. cDoc == DTC->DTC_DOC .And. cSerie == DTC->DTC_SERIE

				If DTC->DTC_LOTNFC == cLote
					RecLock( "DT6", .F. )
					Replace		DT6->DT6_XCDVEI		With 	 	DTC->DTC_XCDVEI
					Replace		DT6->DT6_XCDRB1		With 	 	DTC->DTC_XCDRB1
					Replace		DT6->DT6_XCDRB2		With 	 	DTC->DTC_XCDRB2
					Replace		DT6->DT6_XCDRB3		With 	 	DTC->DTC_XCDRB3
					Replace		DT6->DT6_XCDMOT		With 	 	DTC->DTC_XCDMOT
					Replace		DT6->DT6_XNMMOT		With 	 	DTC->DTC_XNMMOT
					DT6->( MsUnlock() )
				EndIf

				dbSelectArea("DTC")
				DTC->( dbSkip() )

			End
		EndIf

	EndIf

Return
