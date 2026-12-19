#Include 'Totvs.ch'

/*/{Protheus.doc} F050INC
	
    Este ponto de entrada será usado apos confirmar a gravação de contas a pagar, 
    antes da contabilização e antes de gravar os títulos de desdobramento.

	@author 	Cassandra J. Silva
	@since 		03/12/2026
/*/
//======================================================================================================================================= 
User Function F050INC()
//======================================================================================================================================= 
    Local aArea   := FWGetArea()
    Local lRetorno:= .T.
    Local cPrefixo:= Alltrim(GetNewPar("ZZ_PREFREP","CTC"))

    If SE2->E2_PREFIXO == cPrefixo .and. Alltrim(SE2->E2_ORIGEM) == "SIGATMS" .and. Empty(SE2->E2_DATALIB)
        If RecLock("SE2",.F.)
            SE2->E2_DATALIB := dDataBase
            SE2->E2_USUALIB := cUserName
            SE2->(MsUnLock())
        Endif
    Else
        If SE2->E2_TIPO == "PA"
            If RecLock("SE2",.F.)
                SE2->E2_DATALIB := dDataBase
                SE2->E2_USUALIB := cUserName
                SE2->(MsUnLock())
            Endif        
        Endif
    Endif
      
    FWRestArea(aArea)
 
Return lRetorno
