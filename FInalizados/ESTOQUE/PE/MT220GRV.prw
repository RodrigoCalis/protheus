#include "totvs.ch"

/*/{Protheus.doc} MT220GRV
Ponto de entrada da MATA220 (Saldos Iniciais), executado apos a gravacao.
Replica B9_ZZEND para B2_LOCALIZ do mesmo produto/armazem.
Nao depende de INCLUI/ALTERA nem do posicionamento da SB2, para funcionar
tanto na tela quanto na importacao via MILE (MSExecAuto).
@type user function
@author Cristiano Pedroni
@since 22/09/2026
@version 2.0
@return variant, Nil
@obs v2.0 (29/12/2026): retirado o teste INCLUI/ALTERA e o Posicione na SB9;
     SB2 localizada pela chave da SB9 gravada.
/*/
User Function MT220GRV()

	Local aArea    := GetArea()
	Local aAreaSB2 := SB2->(GetArea())

	If !SB9->(Eof()) .And. !SB9->(Deleted()) .And. !Empty(SB9->B9_ZZEND)
		SB2->(DbSetOrder(1)) // B2_FILIAL+B2_COD+B2_LOCAL
		If SB2->(DbSeek(xFilial("SB2") + SB9->(B9_COD + B9_LOCAL)))
			If RecLock("SB2", .F.)
				SB2->B2_LOCALIZ := SB9->B9_ZZEND
				SB2->(MsUnlock())
			EndIf
		EndIf
	EndIf

	RestArea(aAreaSB2)
	RestArea(aArea)

Return Nil
