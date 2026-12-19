#Include 'Protheus.ch'
#include 'topconn.ch'
//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} 
Gatilho para campós da SC5 e Sc6
@type		User Function
@author  	David de Olivera - Geeker Company
@version 	P12 
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------

User Function AtuQtdEmb()
     
          Reclock("SC6",.F.)

               C6_XQTDEMB  := SC9->C9_QTDLIB

          SC6->(MsUnlock())

return


User Function LibSc5()

      dbSelectArea("SC5")
      dbSetOrder(1)
    
          if SC5->(dbSeek(xFilial("SC5")+SC9->C9_PEDIDO))

               Reclock("SC5")

               SC5->C5_XLIBEMB := 'S'

               SC5->(MsUnlock())
               
          endif

return

User Function AtuReservaB2(cNumPedido)
   
          dbSelectArea("SB2")
          dbSetOrder(1)//B2_FILIAL+B2_COD+B2_LOCAL                                                                                                                                       

               if SB2->(dbSeek(xFilial("SB2")+SC9->C9_PRODUTO+SC9->C9_LOCAL))

                    If SB2->B2_RESERVA > 0

                         Reclock("SB2")

                              SB2->B2_RESERVA := (SB2->B2_RESERVA - SC9->C9_QTDLIB)

                         SC5->(MsUnlock())

                    endif

               endif

return

User Function AtuC9Emb()
    local cAliasZ99 := GetNextAlias()
    local cQuery := ""
       
    iif(Select(cAliasZ99)>0,(cAliasZ99)->(DbCloseArea()),Nil)
     

    cQuery += CRLF + " SELECT Z99_COD, Z99_STATUS                            "
    cQuery += CRLF + " FROM "         + RetSqlName("Z99") +" Z99             "
    cQuery += CRLF + " INNER JOIN "   + RetSqlName("Z98") +" Z98             " 
    cQuery += CRLF + " ON Z98.Z98_COD = Z99.Z99_COD                          "
    cQuery += CRLF + " WHERE Z98_PEDIDO = '"+ SC9->C9_PEDIDO+"'              "
    cQuery += CRLF + " AND Z98_ITEM     = '"+ SC9->C9_ITEM+"'                "
    cQuery += CRLF + " AND Z98_FILIAL = '"+xFilial("Z98")+"'                 "
    cQuery += CRLF + " AND Z99.Z99_STATUS NOT IN ('F','NP')                  "
    cQuery += CRLF + " AND Z99.D_E_L_E_T_=''                                 "
    cQuery += CRLF + " AND Z98.D_E_L_E_T_=''                                 "

    TcQuery cQuery New Alias (cAliasZ99)


          If !empty((cAliasZ99)->Z99_STATUS)

               Reclock("SC9",.F.)
          
                    SC9->C9_XEMBARQ := (cAliasZ99)->Z99_COD

               SC9->(MsUnlock())
          
          endif

return
