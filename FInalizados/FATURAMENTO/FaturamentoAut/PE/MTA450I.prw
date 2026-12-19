
//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} MTA450I
Executado apos atualizacao da liberacao de pedido.
https://tdn.totvs.com/pages/releaseview.action?pageId=6784403
@type	User Function
@author  	David de Oliveira - Geeker Company
@version 	P12
@since   	05/04/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------

User Function MTA450I()
Local lRet := .T.
Local aArea := (GetArea())
Local cNumPedido := SC9->C9_PEDIDO

      dbSelectArea("SC5")
      dbSetOrder(1)
    
     SC5->(dbSeek(xFilial("SC5")+SC9->C9_PEDIDO))

          if SC5->C5_XPEDEMB = 'S'

               U_LibSc5()

               U_AtuQtdEmb()

               U_AtuReservaB2(cNumPedido)

                SC9->( DBSetOrder( 1 ) )

               If SC9->( MsSeek(xFilial("SC9") + cNumPedido  ) )

                 While SC9->(!Eof()) .And. SC9->C9_PEDIDO=cNumPedido

                    Reclock("SC9",.F.)

                        SC9->C9_BLEST := '02'

                    SC9->(MsUnlock())

                    SC9->(DbSkip())

                    //MaLibDoFat((SC6->(RecNo())) ,::aDados[nx]:nPesoTot,.T.,.F.,.F.,.F.,.F.,.F.)// Sem Bloqueio

                EndDo    

               EndIf

            //-Atualiza o Cabec do PV
            MaLiberOk({ cNumPedido }, .T.)

          endif

Restarea(aArea)   
return lRet

