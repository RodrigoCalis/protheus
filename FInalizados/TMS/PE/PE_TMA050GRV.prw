#Include "Totvs.ch"

#Define Enter Chr(13) + Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} TMA050GRV
Descricao: 	Ponto de Entrada na finalização da Gravação da DTC 
			DOC para Transporte - TMSA050

@author Hermiro Júnior
@since 01/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TMA050GRV( )

	Local aAreaDTC 		as Array

	aAreaDTC 	:= DTC->( FwGetArea() )

	If DTC->DTC_FILORI == DE5->DE5_FILORI .And. DTC->DTC_NUMNFC == DE5->DE5_DOC .And. DTC->DTC_LOTNFC == DE5->DE5_LOTNFC
		FwMsgRun(, {|oSay| fGrvVeic() }, "Processando", "TMA050GRV - Gravando dados dos Veiculos...")
	EndIf

	FwRestArea( aAreaDTC )

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fGrvVeic
Descricao:	Realiza a Gravação dos dados de Veiculo na DTC		  
			DOC - Cliente para Transporte
@author Hermiro Júnior
@since 01/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fGrvVeic()

	Default cSeek 	:= ""

	RecLock("DTC", .F.)
	Replace		DTC->DTC_XCDVEI		With 		DE5->DE5_PLACA
	Replace		DTC->DTC_XCDRB1		With 		DE5->DE5_PLARB1
	Replace		DTC->DTC_XCDRB2		With 		DE5->DE5_PLARB2
	Replace		DTC->DTC_XCDRB3		With 		DE5->DE5_PLARB3
	Replace		DTC->DTC_XROTA		With 		DE5->DE5_XROTA
	//Replace		DTC->DTC_ROTA		With 		DE5->DE5_XROTA

	dbSelectArea("DA3")
	DA3->( dbSetOrder(1) )
	If MsSeek( xFilial("DA3") + DE5->DE5_PLACA )
		Replace		DTC->DTC_XCDMOT		With 		DA3->DA3_MOTORI
		dbSelectArea("DA4")
		Replace		DTC->DTC_XNMMOT		With 		Posicione('DA4', 1, xFilial('DA4') + DA3->DA3_MOTORI, 'DA4_NOME')
	EndIf

	DTC->( MsUnlock() )


	//-> Posiciona Itens do Agendamentos - Realiza a Gravação do Nro Referencia
	dbSelectArea("DF1")
	DF1->( dbSetOrder(6) )
	If MsSeek( xFilial("DF1") + DTC->DTC_FILDOC + DTC->DTC_DOC + DTC->DTC_SDOC )
		RecLock("DTC", .F.)
		Replace		DTC->DTC_XNMREF		With 	DF1->DF1_XNMREF
		DTC->( MsUnlock() )
	EndIf

Return
