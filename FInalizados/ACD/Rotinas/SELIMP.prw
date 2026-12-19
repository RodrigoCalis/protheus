#INCLUDE 'totvs.ch'
#INCLUDE 'topconn.ch'
#INCLUDE "apvt100.ch"

/*/{Protheus.doc} SELIMP
Funcao para seleção do local de impressão (Tabela CB5).
@type function
@author Cristiano Pedroni
@since 17/11/2025
@version 1.0
@return cFilaImp
/*/
 
User function SELIMP()
	
	Local cFilaImp  := ""
	Local cLocalDef := GetNewPar("ZZ_IACD04","01") // Informar o local de impressao default da producao

	cFilaImp := MontaTela(cLocalDef)

Return(cFilaImp)

/*
Função para montagem da Tela para seleção do local de impressão.
*/
Static Function MontaTela(cLocalDef)

	Local cLocImp := Alltrim(cLocalDef)

	DEFINE MSDIALOG _oDlg TITLE "Selecione a impressora" FROM (627),(374) TO (724),(695) PIXEL Style DS_MODALFRAME

	@ (016),(002) Say "Local: " Size (156),(008) COLOR CLR_BLACK PIXEL OF _oDlg
	@ (015),(027) MsGet oEdit1 Var cLocImp valid(!Empty(cLocImp) .AND. SELIMPVLD(cLocImp)) F3 'CB5' Size (060),(009) COLOR CLR_BLACK PIXEL OF _oDlg
	@ (034),(122) Button "OK" Size (037),(012) PIXEL OF _oDlg ACTION _oDlg:End()
	_oDlg:lEscClose := .F.

	ACTIVATE MSDIALOG _oDlg CENTERED

Return(cLocImp)

/*
Função para validar se o local de impressao digitado é válido.
*/
Static Function SELIMPVLD(cLocImp)

	Local aArea     := GetArea()
	Local aAreaCB5  := CB5->(GetArea())
	Local cTitulo   := "Local de Impressão"
	Local cMensagem := "Local de impressão inválido"
	Local lRet      := .F.

	Default cLocImp := ""

	If !Empty(cLocImp)
		DBSelectArea("CB5")
		DBSetOrder(1)
		If CB5->(MSSeek(xFilial("CB5")+cLocImp)) 
			lRet := .T.
		Else
			If IsTelNet()
				VTAlert(cMensagem,cTitulo,.t.,3000)
			Else
				MsgAlert(cMensagem,cTitulo)
			EndIf
		Endif
	Endif

	RestArea(aAreaCB5)
	RestArea(aArea)

Return(lRet)
