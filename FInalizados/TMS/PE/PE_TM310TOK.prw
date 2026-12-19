#Include "Protheus.ch"
/*
ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÉÍÍÍÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍËÍÍÍÍÍÍÑÍÍÍÍÍÍÍÍÍÍÍÍÍ»±±
±±ºPrograma  ³TM310TOK  ºAutor  ³ Marcelo Abreu      º Data ³ 30/05/2026  º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÊÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºDesc.     ³ Ponto de entrada executado durante a validação do fecha-   º±±
±±º          ³ mento da viagem.                                           º±±
±±ÌÍÍÍÍÍÍÍÍÍÍØÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¹±±
±±ºUso       ³                                                            º±±
±±ÈÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ¼±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß
*/
User Function TM310TOK ()
	
Local nOpcX := ParamIxb
Local lRet	:= .T.
Local cSuUser := SuperGetMv("MV_SUUSER",.F.,'000000')
Local cCodOpe := ''

If !__cUserID $ cSuUser .AND. nOpcX == 3

	If DTQ->DTQ_TIPVIA == '2'
		lRet	:= .F.
		MsgAlert("Usuario sem permissao para inclur Viagens Vazias! Contate o Administrador do Sistema!")
	EndIf

	dbSelectArea("DM5")
	dbSetOrder(1)
	If dbSeek(xFilial("DM5") + DTQ->DTQ_FILORI + DTQ->DTQ_VIAGEM)
		cCodOpe := DM5->DM5_CODOPE
	EndIf

	DbSelectArea("DTR")
	dbSetOrder(1)
	If dbSeek(xFilial("DTR") + DTQ->DTQ_FILORI + DTQ->DTQ_VIAGEM)
		dbSelectArea("DA3")
		dbSetOrder(1)
		If MsSeek(xFilial("DA3")+DTR->DTR_CODVEI)
			cTipVei := DA3->DA3_FROVEI 
			If Empty(cCodOpe) .AND. cTipVei <> '1'
				lRet	:= .F.
				MsgAlert("Viagem de Terceiro ou Agregado sem operadora REPOM! Contate o Administrador do Sistema!")
			Endif
		Endif
	Endif

EndIf
	
Return(lRet)
