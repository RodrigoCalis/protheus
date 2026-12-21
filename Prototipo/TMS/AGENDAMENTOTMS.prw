#Include "Totvs.ch"
#Include "RestFul.ch"

#Define Enter Chr(13)+Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} AGENDAMENTOTMS
Descricao: 	API REST da LOGPRIMOS para Integrações de funcionalidades 
			referentes ao Módulo do TMS 

@author Hermiro Júnior
@since 10/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
WsRestFul AGENDAMENTOTMS Description "INTEGRAÇÕES TMS - LOGPRIMOS"

	WsData 	page 		as Integer 	Optional


	WsMethod POST Description "Agendamento" WsSyntax "/AGENDAMENTO" Path ""


End WsRestFul
//-------------------------------------------------------------------
/*/{Protheus.doc} AGENDAMENTO
Descricao: Metodo POST de Agendamento de Viagem do TMS 

@author Hermiro Júnior
@since 23/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
WsMethod POST WsService AGENDAMENTOTMS

	Local cError 	as Character
	Local bError 	as CodeBlock
	Local nError 	as Numeric

	Local companyID as Character
	Local branchID 	as Character
	Local Company 	as Array

	Local oProcess 	as Object

	nError 		:= 0
	cError		:= ""
	bError		:= ErrorBlock({ |oError| cError := oError:Description})
	companyID	:= ""
	branchID	:= ""
	Company 	:= {}
	oProcess 	:= Nil



	Begin Sequence

		self:SetContentType("application/json")

		//-> Verifica se o TenantID foi informado
		If self:GetHeader("tenantID", .F.)  == Nil
			cError  	:= "tentantID não informado no HEADER."

		Else

			Company 	:= StrTokArr( self:GetHeader("tenantID", .F.), "," )

			If Empty( Company )
				cError  	:= "tentantID vazio no HEADER."

			ElseIf Len( Company ) != 2
				cError  	:= "tentantID sem os dados de Empresa / Filial no HEADER."

			Else

				companyID	:= Company[1]
				branchID	:= Company[2]

				If Empty( companyID ) .Or. Empty( branchID )
					cError := "Informações da Empresa / Filiais estão incorretas!"
				EndIf
			EndIf
		EndIf

		If Empty( cError )
			//-> Envia os dados recebidos para a Classe Centralizadora de
			//-> Processamentos das Funcionalidades do TMS.
			oProcess := CentralProcTms():New("AGENDAMENTO")

			oProcess:setCompany( companyID )
			oProcess:setBranch( branchID)
			oProcess:setOriResponse( self:GetContent() )
			oProcess:ProcExecute( )

			If !oProcess:getReturn( )
				cError := oProcess:getError()
			Else
				cError := ""
			EndIf

		EndIf

	End Sequence

	//-> Captura o erro se houver.
	ErrorBlock( bError )


	//-> Prepara o Retorno para o Usuário
	If !Empty( cError )
		nError := 400
		SetRestFault(nError, EncodeUTF8(cError))

	Else
		self:SetResponse( oProcess:getRetorno() )

	EndIf

Return ( nError == 0 )
