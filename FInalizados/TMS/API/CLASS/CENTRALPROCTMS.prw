#Include "Totvs.ch"
#Include "RestFul.ch"

#Define Enter Chr(13)+Chr(10)

//-------------------------------------------------------------------
/*/{Protheus.doc} CENTRALPROCTMS
Descricao: 	Classe Centralizadora de Funcionalidades do TMS da 
			Empresa Log Primos 

@author Hermiro Júnior
@since 24/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Class CentralProcTms

	Data lReturn 		as Logical

	Data Error	 		as Character
	Data IdProcesso 	as Character
	Data IdCompany 		as Character
	Data IdBranch 		as Character
	Data Response 		as Character
	Data Content 		as Character
	Data Agendamento 	as Character

	Data DF0 			as Array
	Data DF1 			as Array
	Data DF2 			as Array

	Method New() Constructor

	Method createEnv()
	Method resetEnv()
	Method procExecute()
	Method vldDataAgendamento()
	Method DataAgendamento()
	Method UpdateAgendamento()

	//-> Sets
	Method setReturn()
	Method setRetorno()
	Method setCompany()
	Method setBranch()
	Method setError()
	Method setIdProcesso()
	Method setOriResponse()
	Method setDF0()
	Method setDF1()
	Method setDF2()
	Method setAgendamento()

	//-> Gets
	Method getReturn()
	Method getRetorno()
	Method getCompany()
	Method getBranch()
	Method getError()
	Method getIdProcesso()
	Method getOriResponse()
	Method getDF0()
	Method getDF1()
	Method getDF2()
	Method getAgendamento()

End Class
//-------------------------------------------------------------------
/*/{Protheus.doc} UpdateAgendamento
Descricao: 	Metodo Gravador dos Dados do Agendamento

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method UpdateAgendamento() class CentralProcTms

	Local aDadosDF0 	as Array
	Local aDadosDF1 	as Array
	Local aDadosDF2 	as Array

	Local nX 			as Numeric
	Local nY 			as Numeric

	aDadosDF0			:=  self:getDF0()
	aDadosDF1			:=  self:getDF1()
	aDadosDF2			:=  self:getDF2()
	nX 					:= 0
	nY 					:= 0

	Begin Transaction
		//-> Realiza a Inclusão do Agendamento - DF0
		RecLock("DF0", .T.)
		For nX := 1 to Len( aDadosDF0 )
			If aDadosDF0[nX][1] == "DF0_OBS"
				cTmpObs := aDadosDF0[nX][2]
			Else
				cCampo 	:= "DF0->"+aDadosDF0[nX][1]
				Replace &(cCampo)	With 	aDadosDF0[nX][2]
			EndIf
		Next nX
		DF0->( MsUnlock() )
		RecLock("DF0", .F.)
		MSMM(, TamSX3("DF0_OBS")[1], , cTmpObs, 1, , , "DF0", "DF0_CODOBS")
		DF0->( MsUnlock() )

		//-> Realiza a Inclusão do Agendamento - DF1
		RecLock("DF1", .T.)
		For nX := 1 to Len( aDadosDF1 )
			For nY := 1 to Len( aDadosDF1[nX] )
				cCampo 	:= "DF1->"+aDadosDF1[nX][nY][1]
				Replace &(cCampo)	With 	aDadosDF1[nX][nY][2]
			Next nY
		Next nX
		DF1->( MsUnlock() )

		//-> Realiza a Inclusão do Agendamento - DF2
		RecLock("DF2", .T.)
		For nX := 1 to Len( aDadosDF2 )
			For nY := 1 to Len( aDadosDF2[nX] )
				cCampo 	:= "DF2->"+aDadosDF2[nX][nY][1]
				Replace &(cCampo)	With 	aDadosDF2[nX][nY][2]
			Next nY
		Next nX
		DF2->( MsUnlock() )

	End Transaction

	If !Empty( DF0->DF0_NUMAGE )
		self:setAgendamento( DF0->DF0_NUMAGE )
		self:setReturn( .T. )
	Else
		self:SetReturn( .F. )
	EndIf

Return self:getReturn()
//-------------------------------------------------------------------
/*/{Protheus.doc} ProcExecute
Descricao: 	Metodo Organizador do Processamento da Funcionalidade 
			do TMS

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method ProcExecute() class CentralProcTms

	//-> Realiza a Abertura do Environment
	If self:createEnv()


		//-> Verifica a Funcionalidade que será realizada
		If self:getIdProcesso() == "AGENDAMENTO"

			//-> Valida os dados recebidos via Json da Requisição
			If self:vldDataAgendamento()

				//-> Normatiza os dados para ser Processado
				self:DataAgendamento()

				If self:getReturn()

					If self:UpdateAgendamento()
						self:setRetorno()
					Else
						self:setError( "Problema ao Gravar os dados do Agendamento..")
						self:setReturn( .F. )
					EndIf
				Else
					self:setError( "Problema ao Gerar os dados do Agendamento..")
					self:setReturn( .F. )
				EndIf

			EndIf

		EndIf

		//-> Realiza o Fechamento do Ambiente
		self:resetEnv()

	Else
		self:setReturn( .F. )
		self:setError( "Erro na Abertura do Ambiente para Processamento do TMS." )
	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} DataAgendamento
Descricao: 	Metodo que cria os dados para ser Processado das
			Funcionalidade do TMS

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method DataAgendamento() class CentralProcTms

	Local cNrAgenda		as Character
	Local cCodItem 		as Character
	Local aDadosDF0		as Array
	Local aDadosDF1		as Array
	Local aDadosDF2		as Array
	Local aAux 			as Array

	Local cCliDev		as Character
	Local cLojDev 		as Character
	Local cTipTra		as Character
	Local cTipFre 		as Character
	Local cCdrOri 		as Character
	Local cCdrDes 		as Character

	Local lSolRemet 	as Logical

	Local oContent		as Object

	oContent 		:= JsonObject():New()

	oContent:fromJson( self:getOriResponse() )

	cCodItem		:= StrZero( 0, TamSX3("DF1_ITEAGE")[1] )
	aDadosDF0		:= {}
	aDadosDF1		:= {}
	aDadosDF2		:= {}
	aAux			:= {}
	lSolRemet		:= .F.

	cCliDev			:= ""
	cLojDev 		:= ""
	cTipTra			:= ""
	cTipFre 		:= ""
	cCdrOri 		:= ""
	cCdrDes 		:= ""
	cCodNeg 		:= ""

	cNrAgenda		:= GetSxeNum("DF0","DF0_NUMAGE")
	ConfirmSX8()

	lSolRemet	:= oContent:GetJsonObject("solicitanteremetente")

	//-> Posiciona o Solicitante
	dbSelectArea("DUE")
	DUE->( dbSetOrder(5) )
	MsSeek( xFilial("DUE") + oContent:GetJsonText("solicitante") )

	aAdd( aDadosDF0, { "DF0_FILIAL", xFilial("DF0")						} )
	aAdd( aDadosDF0, { "DF0_NUMAGE", cNrAgenda							} )
	aAdd( aDadosDF0, { "DF0_CODSOL", DUE->DUE_CODSOL					} )
	aAdd( aDadosDF0, { "DF0_DATCAD", Date()								} )
	aAdd( aDadosDF0, { "DF0_STATUS", '1'								} )
	aAdd( aDadosDF0, { "DF0_QTDITE",  0									} )
	aAdd( aDadosDF0, { "DF0_TIPDIS", '1'								} )
	aAdd( aDadosDF0, { "DF0_INIDIS", '1'								} )
	aAdd( aDadosDF0, { "DF0_DISTIV", '2'								} )
	aAdd( aDadosDF0, { "DF0_STATUS", StrZero( 2, TamSX3("DF1_STACOL")[1])} )


	If !oContent:GetJsonText("observacao") == "null"
		If !Empty( oContent:GetJsonText("observacao") )
			aAdd( aDadosDF0, { "DF0_OBS",	AllTrim( oContent:GetJsonText("observacao") )	} )
		EndIf
	EndIf


	//-> Seta os dados da Capa do Agendamento
	self:SetDF0( aDadosDF0 )

	//-> Realiza a Criação dos itens do Agendamento
	cCodItem	:= Soma1( cCodItem )
	aAux 		:={}

	aAdd( aAux, { "DF1_FILIAL",	xFilial("DF1") 			} )
	aAdd( aAux, { "DF1_NUMAGE",	cNrAgenda				} )
	aAdd( aAux, { "DF1_ITEAGE",	cCodItem				} )
	aAdd( aAux, { "DF1_STACOL",	'1'						} )
	aAdd( aAux, { "DF1_STAENT",	'1'						} )
	aAdd( aAux, { "DF1_LOCCOL",	'1'						} )
	aAdd( aAux, { "DF1_FILORI",	xFilial("DF1")			} )

	If lSolRemet
		aAdd( aAux, { "DF1_CLIREM",	DUE->DUE_CODCLI		} )
		aAdd( aAux, { "DF1_LOJREM",	DUE->DUE_LOJCLI		} )
	Else
		//-> Posiciona Cliente - Remetente
		dbSelectArea("SA1")
		SA1->( dbSetOrder(3) )
		MsSeek( xFilial("SA1") + oContent:GetJsonText("remetente") )
		aAdd( aAux, { "DF1_CLIREM",	SA1->A1_COD			} )
		aAdd( aAux, { "DF1_LOJREM",	SA1->A1_LOJA		} )
	EndIf

	aAdd( aAux, { "DF1_TIPTRA",	DUE->DUE_TIPTRA			} )
	cTipTra		:= DUE->DUE_TIPTRA

	If 	AllTrim( oContent:GetJsonText("tipofrete")) == "C"
		aAdd( aAux, { "DF1_TIPFRE",	"1"					} )
		cTipFre		:= "1"

		//-> Posiciona Cliente - Remetente
		dbSelectArea("SA1")
		SA1->( dbSetOrder(3) )
		MsSeek( xFilial("SA1") + oContent:GetJsonText("remetente") )
		aAdd( aAux, { "DF1_CLIDEV",	SA1->A1_COD			} )
		aAdd( aAux, { "DF1_LOJDEV",	SA1->A1_LOJA		} )

	ElseIf AllTrim( oContent:GetJsonText("tipofrete")) == "F"
		aAdd( aAux, { "DF1_TIPFRE",	"2"					} )
		cTipFre		:= "2"

		//-> Posiciona Cliente - Destinatario
		dbSelectArea("SA1")
		SA1->( dbSetOrder(3) )
		MsSeek( xFilial("SA1") + oContent:GetJsonText("destinatario") )
		aAdd( aAux, { "DF1_CLIDEV",	SA1->A1_COD			} )
		aAdd( aAux, { "DF1_LOJDEV",	SA1->A1_LOJA		} )

	EndIf

	cCliDev		:= SA1->A1_COD
	cLojDev		:= SA1->A1_LOJA


	//-> Posiciona o Solicitante
	dbSelectArea("DUE")
	DUE->( dbSetOrder(5) )
	MsSeek( xFilial("DUE") + oContent:GetJsonText("solicitante") )

	aAdd( aAux, { "DF1_CDRORI",	DUE->DUE_CDRSOL			} )
	cCdrOri		:= DUE->DUE_CDRSOL

	//-> Posiciona Cliente - Destinatario
	dbSelectArea("SA1")
	SA1->( dbSetOrder(3) )
	MsSeek( xFilial("SA1") + oContent:GetJsonText("destinatario") )
	aAdd( aAux, { "DF1_CLIDES",	SA1->A1_COD				} )
	aAdd( aAux, { "DF1_LOJDES",	SA1->A1_LOJA			} )

	dbSelectArea("DUE")
	DUE->( dbSetOrder(3) )
	If MsSeek( xFilial("DUE") + SA1->A1_COD + SA1->A1_LOJA )
		aAdd( aAux, { "DF1_CDRDES",	DUE->DUE_CDRSOL		} )
		cCdrDes		:= DUE->DUE_CDRSOL
	EndIf

	aAdd( aAux, { "DF1_SELORI",	"2"						} )
	aAdd( aAux, { "DF1_CODNEG",	"01"					} )
	cCodNeg		:= "01"

	aAdd( aAux, { "DF1_SERVIC",	U_GetSrvTms(cCliDev, cLojDev, cTipFre, cTipTra, cCodNeg, StrZero(3, TamSX3("DTC_SERTMS")[1]) ) } )

	If !Empty(oContent:GetJsonText("veiculo"))
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("veiculo") )
			DA3->( dbSetOrder(3) )
			If MsSeek( xFilial("DA3") + oContent:GetJsonText("veiculo") )
				aAdd( aAux, { "DF1_XCDVEI",	DA3->DA3_COD	} )
			EndIf
		Else
			aAdd( aAux, { "DF1_XCDVEI",	DA3->DA3_COD	} )
		EndIf
		//-> Reboque 1
		If Empty( oContent:GetJsonText("reboque1") )
			aAdd( aAux, { "DF1_XCDRB1",	DA3->DA3_XCDRB1	} )
		EndIf
		//-> Reboque 2
		If Empty( oContent:GetJsonText("reboque2") )
			aAdd( aAux, { "DF1_XCDRB2",	DA3->DA3_XCDRB2	} )
		EndIf
		//-> Reboque 3
		If Empty( oContent:GetJsonText("reboque3") )
			aAdd( aAux, { "DF1_XCDRB3",	DA3->DA3_XCDRB3	} )
		EndIf

		If Empty( oContent:GetJsonText("motorista") )
			aAdd( aAux, { "DF1_XCDMOT",	DA3->DA3_MOTORI	} )
			aAdd( aAux, { "DF1_XNMMOT",	DA3->DA3_XDSMOT	} )
		EndIf

	EndIf

	//-> Reboque 1
	If !Empty( oContent:GetJsonText("reboque1") )
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque1") )
			DA3->( dbSetOrder(3) )
			If MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque1") )
				aAdd( aAux, { "DF1_XCDRB1",	DA3->DA3_COD	} )
			EndIf
		Else
			aAdd( aAux, { "DF1_XCDRB1",	DA3->DA3_COD	} )
		EndIf
	EndIf

	//-> Reboque 2
	If !Empty( oContent:GetJsonText("reboque2") )
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque2") )
			DA3->( dbSetOrder(3) )
			If MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque2") )
				aAdd( aAux, { "DF1_XCDRB2",	DA3->DA3_COD	} )
			EndIf
		Else
			aAdd( aAux, { "DF1_XCDRB2",	DA3->DA3_COD	} )
		EndIf
	EndIf

	//-> Reboque 3
	If !Empty( oContent:GetJsonText("reboque3") )
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque3") )
			DA3->( dbSetOrder(3) )
			If MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque3") )
				aAdd( aAux, { "DF1_XCDRB3",	DA3->DA3_COD	} )
			EndIf
		Else
			aAdd( aAux, { "DF1_XCDRB3",	DA3->DA3_COD	} )
		EndIf
	EndIf

	If !Empty( oContent:GetJsonText("motorista") )
		dbSelectArea("DA4")
		DA4->( dbSetOrder(3) )
		If MsSeek( xFilial("DA4") + oContent:GetJsonText("motorista") )
			aAdd( aAux, { "DF1_XCDMOT",	DA4->DA4_COD	} )
			aAdd( aAux, { "DF1_XNMMOT",	DA4->DA4_NOME	} )
		EndIf
	EndIf

	aAdd( aAux, { "DF1_QTDVOL",	0	} )
	aAdd( aAux, { "DF1_PESO",	0	} )
	aAdd( aAux, { "DF1_PESOM3",	0 	} )
	aAdd( aAux, { "DF1_PESOM3",	0 	} )
	aAdd( aAux, { "DF1_VALMER",	0	} )

	aAdd( aDadosDF1, aAux )

	//-> Seta os dados dos Itens do Agendamento
	self:SetDF1( aDadosDF1 )

	//-> Obtem os dados de Produto DF2 do Agendamento
	//-> Posiciona o Solicitante
	dbSelectArea("DUE")
	DUE->( dbSetOrder(5) )
	MsSeek( xFilial("DUE") + oContent:GetJsonText("solicitante") )

	dbSelectArea("DVJ")
	DVJ->( dbSetOrder(1) )
	If MsSeek( xFilial("DVJ") + DUE->DUE_CODSOL )

		aAux	:= {}

		aAdd( aAux, { "DF2_FILIAL",	xFilial("DF2")		} )
		aAdd( aAux, { "DF2_NUMAGE",	cNrAgenda			} )
		aAdd( aAux, { "DF2_ITEAGE",	"001"				} )
		aAdd( aAux, { "DF2_CODPRO",	DVJ->DVJ_CODPRO		} )
		aAdd( aAux, { "DF2_CODEMB",	DVJ->DVJ_CODEMB		} )
		aAdd( aAux, { "DF2_QTDVOL",	0				 	} )
		aAdd( aAux, { "DF2_QTDUNI",	0					} )
		aAdd( aAux, { "DF2_PESO",	0					} )
		aAdd( aAux, { "DF2_PESOM3",	0				 	} )
		aAdd( aAux, { "DF2_VALMER",	0					} )
		aAdd( aAux, { "DF2_BASSEG",	0					} )
		aAdd( aAux, { "DF2_METRO3",	0					} )

		aAdd( aDadosDF2, aAux )

		//-> Seta os dados dos Produtos do Agendamento
		self:SetDF2( aDadosDF2 )

	EndIf

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} vldDataAgendamento
Descricao: Metodo de Validação dos Dados da Request que a API recebeu

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method vldDataAgendamento() class CentralProcTms

	Local lSolRemet 	as Logical
	Local oContent		as Object

	oContent 		:= JsonObject():New()
	oContent:fromJson( self:getOriResponse() )

	//->Valida Estrutura do Json Recebido

	//-> Valida solicitante
	If oContent:GetJsonText("solicitante") == "null"
		self:SetError("Propriedade: Solicitante não informado.")
		self:setReturn( .F.)
	Else
		//-> Valida dados do Cabeçalho
		dbSelectArea("DUE")
		DUE->( dbSetOrder(5) )
		If !MsSeek( xFilial("DUE") + oContent:GetJsonText("solicitante") )
			self:SetError("Propriedade: Solicitante não Cadastrado no Protheus.")
			self:setReturn( .F.)
		EndIf
	EndIf

	//-> solicitanteremetente
	If oContent:GetJsonText("solicitanteremetente") == "null"
		self:SetError("Propriedade: SolicitanteRemetente não informado.")
		self:setReturn( .F.)
	Else
		lSolRemet	:= oContent:GetJsonText("solicitanteremetente")
	EndIf

	If lSolRemet
		If Empty( oContent:GetJsonText("remetente") )
			self:SetError("Propriedade: Remetente não informado.")
			self:setReturn( .F.)
		EndIf
	Else
		If Empty( oContent:GetJsonText("remetente") )
			self:SetError("Propriedade: Remetente não informado.")
			self:setReturn( .F.)
		Else
			dbSelectArea("SA1")
			SA1->( dbSetOrder(3) )
			If !MsSeek( xFilial("SA1") + oContent:GetJsonText("remetente") )
				self:SetError("Propriedade: Remetente não cadastrado no Protheus.")
				self:setReturn( .F.)
			EndIf
		EndIf
	EndIf

	If oContent:GetJsonText("destinatario") == "null"
		self:SetError("Propriedade: Destinatario não informado.")
		self:setReturn( .F.)
	ElseIf Empty( oContent:GetJsonText("destinatario") )
		self:SetError("Propriedade: Destinatario não pode ser vazio.")
		self:setReturn( .F.)
	Else
		dbSelectArea("SA1")
		SA1->( dbSetOrder(3) )
		If !MsSeek( xFilial("SA1") + oContent:GetJsonText("destinatario") )
			self:SetError("Propriedade: Destinatario não Cadastrado no Protheus.")
			self:setReturn( .F.)
		EndIf
	EndIf

	If oContent:GetJsonText("tipofrete") == "null"
		self:SetError("Propriedade: TipoFrete não informado.")
		self:setReturn( .F.)
	ElseIf Empty( oContent:GetJsonText("tipofrete") )
		self:SetError("Propriedade: TipoFrete não pode ser vazio.")
		self:setReturn( .F.)
	Else
		If !( oContent:GetJsonText("tipofrete") $ "C|F" )
			self:SetError("Propriedade: TipoFrete precisa ser C=CIF ou F=FOB.")
			self:setReturn( .F.)
		EndIf
	EndIf

	If oContent:GetJsonText("veiculo") == "null"
		self:SetError("Propriedade: Veiculo não informado.")
		self:setReturn( .F.)
	ElseIf Empty( oContent:GetJsonText("veiculo") )
		self:SetError("Propriedade: Veiculo não pode ser vazio.")
		self:setReturn( .F.)
	Else
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("veiculo") )
			DA3->( dbSetOrder(3) )
			If !MsSeek( xFilial("DA3") + oContent:GetJsonText("veiculo") )
				self:SetError("Propriedade: Veiculo não está cadastrado no Protheus.")
				self:setReturn( .F.)
			EndIf
		EndIf

	EndIf

	If !oContent:GetJsonText("reboque1") == "null"
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque1") )
			DA3->( dbSetOrder(3) )
			If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque1") )
				self:SetError("Propriedade: Reboque1 não está cadastrado no Protheus.")
				self:setReturn( .F.)
			EndIf
		EndIf
	EndIf

	If !oContent:GetJsonText("reboque2") == "null"
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque2") )
			DA3->( dbSetOrder(3) )
			If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque2") )
				self:SetError("Propriedade: Reboque2 não está cadastrado no Protheus.")
				self:setReturn( .F.)
			EndIf
		EndIf
	EndIf

	If !oContent:GetJsonText("reboque3") == "null"
		dbSelectArea("DA3")
		DA3->( dbSetOrder(1) )
		If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque3") )
			DA3->( dbSetOrder(3) )
			If !MsSeek( xFilial("DA3") + oContent:GetJsonText("reboque3") )
				self:SetError("Propriedade: Reboque3 não está cadastrado no Protheus.")
				self:setReturn( .F.)
			EndIf
		EndIf
	EndIf

	If oContent:GetJsonText("motorista") == "null"
		self:SetError("Propriedade: Veiculo não informado.")
		self:setReturn( .F.)

	ElseIf !Empty( oContent:GetJsonText("motorista") )
		dbSelectArea("DA4")
		DA4->( dbSetOrder(3) )
		If !MsSeek( xFilial("DA4") + oContent:GetJsonText("motorista") )
			self:SetError("Propriedade: motorista não está cadastrado no Protheus.")
			self:setReturn( .F.)
		EndIf
	EndIf



Return self:getReturn()
//-------------------------------------------------------------------
/*/{Protheus.doc} NEW
Descricao: Metodo Construtor da Classe 

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method New( cProcesso ) class CentralProcTms

	self:lReturn 	:= .F.
	self:Error 		:= ""
	self:IdCompany	:= ""
	self:IdBranch	:= ""
	self:IdProcesso	:= ""
	self:Agendamento:= ""

	self:DF0		:= {}
	self:DF1		:= {}
	self:DF2		:= {}

	self:setIdProcesso( cProcesso )

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} resetEnv
Descricao: 	Metodo Criador do Environment baseado nos ID da Empresa e 
			Filial 

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method resetEnv() class CentralProcTms
	RpcClearEnv()
Return
//-------------------------------------------------------------------
/*/{Protheus.doc} createEnv
Descricao: 	Metodo Criador do Environment baseado nos ID da Empresa e 
			Filial 

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method createEnv() class CentralProcTms

	RpcSetType(3)
	self:setReturn( RpcSetEnv( self:getCompany(), self:getBranch() ) )

Return self:getReturn()

//-------------------------------------------------------------------
/*/{Protheus.doc} GETS
Descricao: 	Metodos Buscadores de Conteudos para os Processamentos 
			da Classe 
			
@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method getReturn() class CentralProcTms
Return self:lReturn

Method getCompany( ) class CentralProcTms
Return self:IdCompany

Method getBranch() class CentralProcTms
Return self:IdBranch

Method getError() class CentralProcTms
Return self:Error

Method getRetorno() class CentralProcTms
Return self:Response

Method getIdProcesso() class CentralProcTms
Return self:Response

Method getOriResponse() class CentralProcTms
Return self:Content

Method getDF0() class CentralProcTms
Return self:DF0

Method getDF1() class CentralProcTms
Return self:DF1

Method getDF2() class CentralProcTms
Return self:DF2

Method getAgendamento() class CentralProcTms
Return self:Agendamento

//-------------------------------------------------------------------
/*/{Protheus.doc} SETS
Descricao: 	Metodos Setadores de Conteudos para os Processamentos 
			da Classe 

@author Hermiro Júnior
@since 24/08/2025
/*/
//-------------------------------------------------------------------
Method setReturn( lRet ) class CentralProcTms
	self:lReturn 	:= lRet
Return

Method setCompany( cId ) class CentralProcTms
	self:IdCompany := cId
Return

Method setBranch( cId ) class CentralProcTms
	self:IdBranch := cId
Return

Method setError( cError ) class CentralProcTms
	If Empty( self:Error )
		self:Error += cError
	Else
		self:Error += Enter + cError
	EndIf
Return

Method setRetorno( ) class CentralProcTms

	Local oRetorno 	as Object

	oRetorno	:= JsonObject():New()

	oRetorno['nroAgendamento'] 	:= self:getAgendamento()
	oRetorno['message'] 		:= "Sucesso ao Gerar o Agendamento"

	self:Response := oRetorno:toJson()

Return

Method setIdProcesso( cId ) class CentralProcTms
	self:Response := cId
Return

Method setOriResponse( cResponse ) class CentralProcTms
	self:Content := cResponse
Return

Method setDF0( aArray ) class CentralProcTms
	self:DF0 := aArray
Return

Method setDF1( aArray ) class CentralProcTms
	self:DF1 := aArray
Return

Method setDF2( aArray ) class CentralProcTms
	self:DF2 := aArray
Return

Method setAgendamento( cIDAgendamento ) class CentralProcTms
	self:Agendamento := cIDAgendamento
Return
//-------------------------------------------------------------------
/*/{Protheus.doc} GetSrvTms
Descricao:	Busca o Serviço Conforme preenchimento dos dados no 
			Agendamento

@author Hermiro Júnior
@since 29/08/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function GetSrvTms(cCliDev, cLojDev, cTipFre, cTipTra, cCodNeg, cSerTMS)

	Local cCodServ 		as Character
	Local cQuery 		as Character
	Local cAlias 		as Character

	Local aContrat 		as Array
	Local aRet 			as Array

	Default cCliDev		:= ""
	Default cLojDev		:= ""
	Default cTipFre		:= ""
	Default cTipTra		:= ""
	Default cCodNeg		:= ""

	aContrat			:= {}
	aRet				:= {}
	cCodServ 			:= ""

	aContrat := TMSContrat( cCliDev, cLojDev,,,.T.,cTipFre,.T.,"1",,,,,cTipTra,,,,,,,,,cCodNeg)

	If Len( aContrat ) > 0

		cQuery := " SELECT "
		cQuery += "DDA_SERVIC, DDA_TABFRE, DDA_TIPTAB, DDA_TABALT, DDA_TIPALT, DDA.R_E_C_N_O_ RECDDA, DDA_CODNEG, "
		cQuery += " DC5_SERTMS, DC5_TIPTRA, DC5_DOCTMS, MAX(DC5.R_E_C_N_O_) RECDC5"
		cQuery += " FROM " + RetSqlName("DDA") + " DDA, " + RetSqlName("DC5") + " DC5 "
		cQuery += " , " + RetSqlName("DDC") + " DDC "
		cQuery += " WHERE DDA_FILIAL = '" + xFilial("DDA") + "' "
		cQuery += " AND DDA_NCONTR = '" + aContrat[1, 1] + "' "
		If !Empty(cCodNeg)
			cQuery += " AND DDA_CODNEG = '" + cCodNeg + "' "
		EndIf
		cQuery += " AND DDA.D_E_L_E_T_ = ' ' "
		cQuery += " AND DDC.DDC_FILIAL = '" + xFilial('DDC') + "' "
		cQuery += " AND DDC.DDC_NCONTR = DDA.DDA_NCONTR "
		cQuery += " AND DDC.DDC_CODNEG = DDA.DDA_CODNEG "
		cQuery += " AND DDC.D_E_L_E_T_ = ' ' "

		cQuery += " AND DC5_FILIAL = '" + xFilial("DC5") + "' "
		cQuery += " AND DC5_SERVIC = DDA_SERVIC"
		cQuery += " AND DC5_DOCTMS <> '3'" // Tipo de documento diferente de AWB
		If !Empty(cSerTms)
			cQuery += " AND DC5_SERTMS = '" + cSerTMS + "' "
		EndIf
		If !Empty(cTipTra)
			cQuery += " AND DC5_TIPTRA = '" + cTipTra + "' "
		EndIf
		cQuery += "  AND DC5.D_E_L_E_T_ = ' ' "
		cQuery += "  GROUP BY DDA_CODNEG,DDA_SERVIC, DDA_TABFRE, DDA_TIPTAB, DDA_TABALT, DDA_TIPALT, DDA.R_E_C_N_O_ ,"
		cQuery += "  DC5_SERTMS, DC5_TIPTRA, DC5_DOCTMS "


		cAlias := MpSysOpenQuery( ChangeQuery(cQuery) )

		dbSelectArea(cAlias)
		While (cAlias)->( !Eof() )

			aAdd( aRet, { (cAlias)->DDA_SERVIC, Tabela("L4",(cAlias)->DDA_SERVIC, .F.),  , (cAlias)->DDA_CODNEG })

			(cAlias)->( dbSkip() )
		End

		(cAlias)->( dbCloseArea() )

		cCodServ := aRet[1][1] //-> Retorna sempre o primeiro Servico encontrado.

	EndIf


Return cCodServ
