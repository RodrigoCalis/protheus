#include 'protheus.ch'
#include 'parmtype.ch'

/*/{Protheus.doc} UnLkLibEstor
Rotina que libera as tebelas após executa a rotina A460Estorna
@author luciano.oliveira
@since 24/04/2018
@version 1.0
@type function
/*/
user function UnLkLibEstor()
	SC5->(MsUnLock())
	SC6->(MsUnLock())
	SC9->(MsUnLock())
	SB1->(MsUnLock())
	SB2->(MsUnLock())
	SB8->(MsUnLock())
	SD5->(MsUnLock())
	SD3->(MsUnLock())
	DAI->(MsUnLock())
	AKS->(MsUnLock())
	AKT->(MsUnLock())
	SF4->(MsUnLock())
	SUA->(MsUnLock())
	SA1->(MsUnLock())
	SES->(MsUnLock())	
return