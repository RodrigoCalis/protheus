
#Include 'Protheus.ch'

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} MTA456L
Ponto de entrada disparado na rotina FATURAMENTO > ATUALIZAÇÕES > PEDIDOS > LIEBRAÇAO CRED/EST > MANUAL, 
no momento em que se clica em "Lib. Todos" de um pedido que ainda não foi liberado.
https://tdn.totvs.com/pages/releaseview.action?pageId=6784413
@type		User Function
@author  	David de Oliveira
@version 	P12
@since   	05/04/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------


User Function MTA456L()
Local lRet := .T.
Local aArea := (GetArea())

      dbSelectArea("SC5")
      dbSetOrder(1)
      dbSeek(xFilial("SC5")+SC9->C9_PEDIDO)

      If SC5->C5_XPEDEMB = 'S'

                  Reclock("SC5")

                  SC5->C5_XLIBEMB := 'S'

                  SC5->(MsUnlock())
                  
                        if !empty(SC9->C9_XEMBARQ)

                                    DbSelectArea("Z99") 
                                    DbSetOrder(1)

                                    if Z99->(DbSeek(xFilial("Z99")+SC9->C9_XEMBARQ+SC9->C9_PEDIDO+SC9->C9_ITEM))

                                    RecLock("Z99",.F.)

                                          Z99->Z99_FATLIB := 'S'

                                    Z99->(MsUnlock())

                                    endif
                                    
                                    DbSelectArea("Z98") 
                                    DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM 

                                    if Z98->(DbSeek(xFilial("Z98")+SC9->C9_XEMBARQ+SC9->C9_PEDIDO+SC9->C9_ITEM))

                                    RecLock("Z98",.F.)

                                          Z98->Z98_FATLIB := 'S'

                                    Z98->(MsUnlock())

                                    endif
                        endif
      endif
 Restarea(aArea)     
return lRet
