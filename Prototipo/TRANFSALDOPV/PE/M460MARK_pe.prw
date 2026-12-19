#INCLUDE "protheus.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} M460MARK
Ponto de Entrada executado na confirmação da marcação de pedidos para
faturamento no Documento de Saída (MATA460). Aciona a transferência
automática de saldo híbrido para os itens marcados na SC9.

@type user function
@author Cristiano Pedroni
@since 17/12/2026
@version 1.0
@return logical, .T. permite prosseguir com o faturamento / .F. bloqueia o processo
@see U_TrfEstPV
/*/
//-------------------------------------------------------------------
User Function M460MARK()
	Local lRet      := .T.
	Local lAtivaTrf := SuperGetMV("ZZ_TRFPV", .F., .T.)

	If lAtivaTrf .And. FindFunction("U_TrfEstPV")
		lRet := U_TrfEstPV("", ThisMark(), ThisInv())
	EndIf

Return lRet
