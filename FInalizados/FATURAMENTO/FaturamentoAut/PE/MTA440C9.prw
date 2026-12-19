#Include 'Protheus.ch'

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} MTA440C9
Ponto de entrada para preencher o campo C9_XEMBARQ, após nova liberação automática.
https://tdn.totvs.com/pages/releaseview.action?pageId=6784399
@type		User Function
@author  	David de Olivera - Geeker Company
@version 	P12 
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------

User Function MTA440C9()
Local lRet := .T. 
Local aArea := (GetArea())
Local cNumPedido := SC9->C9_PEDIDO

default _lEmb := .F.

         if FWIsInCallStack('U_uExecFatAut')

            if !_lEmb

                           DbSelectArea("Z98") 
                           DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM 
                  if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD+;
                                                SC9->C9_PEDIDO+;
                                                SC9->C9_ITEM))
                           
                           Reclock("SC9",.F.)
                           
                              SC9->C9_XEMBARQ := Z99->Z99_COD
            
                           SC9->(MsUnlock())
                  endif

            endif

         else

                  dbSelectArea("SC5")
                  dbSetOrder(1)
                  dbSeek(xFilial("SC5")+SC9->C9_PEDIDO)

                  If SC5->C5_XPEDEMB = 'S'

                           //if empty(SC9->C9_BLCRED)
                           
                                 U_LibSc5()

                                 U_AtuQtdEmb()

                                 U_AtuReservaB2(cNumPedido)

                                 u_AtuC9Emb()
                                 
                                 Reclock("SC9",.F.)

                                    SC9->C9_BLEST := '02'

                                 SC9->(MsUnlock())
                           //MaLibDoFat((SC6->(RecNo())) ,::aDados[nx]:nPesoTot,.T.,.F.,.F.,.F.,.F.,.F.)// Sem Bloqueio
                           //endif
                           
                  endif
            
         endif

Restarea(aArea)
return lRet



