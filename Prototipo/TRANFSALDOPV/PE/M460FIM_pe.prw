#Include 'Protheus.ch'

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} M460FIM
Chama rotina de transmissão automática da nota fiscal de Produto e a Imprime após autorizada.
@type		User Function
@author  	Manoel Nesio
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------

User Function M460FIM()

	Local aArea		 := GetArea()
	Local lTranAuto  := SuperGetMV("MV_XAUTOTR",.F.,.T.)
	Local oGkFAtAut	 := nil
	Local oAtuStatus := nil
	Local cStatus	 := 'F'

	If (nModulo != 43) // Executa PE somente se chamada for diferente do Módulo 43 (TMS).
/*
		//Executa o Wizard do Acelerador de Mensagens da NF no final da geração da NF de Saída
		If ExistBlock("MSGNF02",.F.,.T.)
			ExecBlock("MSGNF02",.F.,.T.,{})
		Endif

		if FWIsInCallStack('U_uExecFatAut')
			//Faturamento automatico
			If lTranAuto
				FwMsgRun(,{|| u_uGrvNfeEmb()}, , "Gravando NFe no Agendamento..." )
				MsgInfo("Nota fiscal: "+SF2->F2_DOC+"/"+SF2->F2_SERIE+" gerada com sucesso" )
				oGkFAtAut   := GKFATAUT():New()
				oGkFAtAut:GetInfTss(SF2->F2_SERIE,SF2->F2_DOC,SF2->F2_CLIENTE,SF2->F2_LOJA)
				FwMsgRun(,{|| oGkFAtAut:Transmitir()}, , "Transmitindo NFe..." )
				FwMsgRun(,{|| oGkFAtAut:Monitorar()}, , "Monitorando NFe..." )

				if !empty(oGkFAtAut:cError)
					cStatus := 'NP'
				endif

				oAtuStatus  := AtuStatus():new_AtuStatus()
				FwMsgRun(,{|| oAtuStatus:execStatus_AtuStatus(Z99->Z99_COD,cStatus)}, , "Atualizando Status do Agendamento..." )

				If oGkFAtAut:lDanfe
					FwMsgRun(,{|| oGkFAtAut:ImpDanfe()}, , "Imprimindo Danfe..." )
					POSICIONE("SE4",1,xFilial("SE4")+SF2->F2_COND,'E4_FORMA')
					If alltrim(SE4->E4_FORMA) == 'BOL'
						FwMsgRun(,{|| oGkFAtAut:ImpBol()}, , "Imprimindo Boleto..." )
					endif
				Else
					if MsgYesNo("NF-e não autorizada, deseja continuar com a impressão do Boleto?")
						POSICIONE("SE4",1,xFilial("SE4")+SF2->F2_COND,'E4_FORMA')
						If alltrim(SE4->E4_FORMA) == 'BOL'
							FwMsgRun(,{|| oGkFAtAut:ImpBol()}, , "Imprimindo Boleto..." )
						endif
					endif
				EndIf
			EndIf
		endif
*/
		If FindFunction("U_UpdTrfNF")
			U_UpdTrfNF(SF2->F2_DOC, SF2->F2_SERIE)
		EndIf

	EndIf

	RestArea(aArea)

Return


Static Function VldIncAfe()
	If CAMPO == "2"
		oModel := FWModelActive()
		oModelZZ4 := oModel:GetModel( 'ZZ4DETAIL' )

		//Limpa o grid
		oModelZZ4:ClearData(.F.,.T.)

		//Chame as funções que precisa para alterar as propriedades do grid
		oModelZZ4:SetNoInsertLine(.T.)
		oModelZZ4:SetNoUpdateLine(.T.)
	Else

		oModel := FWModelActive()
		oModelZZ4 := oModel:GetModel( 'ZZ4DETAIL' )

		//Limpa o grid
		oModelZZ4:ClearData(.F.,.T.)

		//Chame as funções que precisa para alterar as propriedades do grid
		oModelZZ4:SetNoInsertLine(.F.)
		oModelZZ4:SetNoUpdateLine(.F.)

	EndIf
return
