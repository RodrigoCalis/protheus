#include 'protheus.ch'
#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} MTA440C9
Ponto de entrada no estorno da liberação do pedido
@type		User Function
@author  	David de Olivera - Geeker Company
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------


User Function M460DEL()
Local lRet := .T.  

    if !empty(SC9->C9_XEMBARQ)
       U_uEstornoEmb(SC9->C9_XEMBARQ)
    endif
    
return lRet
