#INCLUDE 'protheus.ch'
#INCLUDE 'totvs.ch'

/*/{Protheus.doc} MT220GRV 
Ponto de Entrada da rotina MATA220 (Saldos Iniciais do estoque) executado após gravação de registro na tabela SB2 (Saldo Atual - Armazém).
@type Function
@author Cristiano Pedroni
@since 22/09/2026
@version 1.0
@return Nil
/*/

User Function MT220GRV()

	Local aArea   := lj7GetArea({"SB2", "SB9"})
	Local cEndSB9 := ""

	cEndSB9 := Posicione("SB9", 1, xFilial("SB9") + SB2->(B2_COD + B2_LOCAL),"B9_ZZEND")

	If (INCLUI .or. ALTERA)
		If !Empty(cEndSB9)
			Reclock("SB2",.F.)
			SB2->B2_LOCALIZ := cEndSB9
			SB2->(MsUnLock())
		EndIf
	EndIf

	lj7RestArea(aArea)

Return Nil
