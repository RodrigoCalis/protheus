#INCLUDE "protheus.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} M410PVNF
Ponto de Entrada executado antes da preparação do Documento de Saída
no Pedido de Vendas (MATA410). Aciona a transferência automática de
saldo híbrido (BM_ZZPROD / BM_ZZLOCAL) conforme quantidade liberada.

@type user function
@author Cristiano Pedroni
@since 09/12/2026
@version 1.2
@return logical, .T. permite prosseguir com o faturamento / .F. cancela a operação
@see U_TrfEstPV
/*/
//-------------------------------------------------------------------
User Function M410PVNF()
	Local lRet      := .T.
	Local lAtivaTrf := SuperGetMV("ZZ_TRFPV", .F., .T.) // Liga/Desliga a transferência automática de saldo híbrido (BM_ZZPROD / BM_ZZLOCAL)

	If lAtivaTrf .And. FindFunction("U_TrfEstPV")
		lRet := U_TrfEstPV(SC5->C5_NUM)
	EndIf

Return lRet
