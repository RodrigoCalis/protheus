#include 'protheus.ch'
#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} uEstornoEmb
Funca uEstornoEmb chamada apartir do Ponto de entrada M460DEL para estornar itens dos embarque ao estornar pedido de venda
@type		User Function
@author  	David de Olivera - Geeker Company
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------


User Function uEstornoEmb()
local lRet :=.T.

    if !FWIsInCallStack('U_uExecFatAut') 
            DbSelectArea("Z98")
            DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM                                                                                                                        

        if  Z98->(DbSeek(xFilial("Z98")+SC9->C9_XEMBARQ+SC9->C9_PEDIDO+SC9->C9_PRODUTO))

            Reclock("Z98",.F.)

                Z98->(dbDelete())

            Z98->(MsUnlock())

        endif
        
    endif

return lRet
