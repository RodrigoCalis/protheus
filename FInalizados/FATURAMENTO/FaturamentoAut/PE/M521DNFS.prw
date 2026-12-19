#Include 'Protheus.ch'
#include 'topconn.ch'

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} M521DNFS
Ponto de entrada após exclusão da NF-e, para limpar os campos na tabela do embarque.
https://tdn.totvs.com/pages/releaseview.action?pageId=6784511
@type		User Function
@author  	David de Oliveira
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------

User Function M521DNFS()

Local lRet       :=.T.
Local aArea := (GetArea())

      dbSelectArea("SC5")
      dbSetOrder(1)
    
      SC5->(dbSeek(xFilial("SC5")+SC9->C9_PEDIDO))
    
        if SC5->C5_XPEDEMB = 'S'

            ExcBol() 
            ExcNFEmb()
            EstornaSD3()
            
        Endif

Restarea(aArea)  

return lRet

/*/{Protheus.doc} ExcNFEmb
metodo para gera saldo  SC9 com a quantidade restante
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
Static Function ExcNFEmb()
Local oAtuStatus := nil
Local S_PCONCLUI := 'PC'
                                                                                           

        DbSelectArea('Z98')
        DbSetOrder(2)

        If  Z98->(DbSeek(xFilial("Z98")+SD2->D2_DOC+SD2->D2_SERIE+SD2->D2_ITEM))

            cEmbarque := Z98->Z98_COD

            DbSelectArea("Z98")
            DbSetOrder(1)
            if Z98->(DbSeek(xFilial("Z98")+cEmbarque+;
                                                SD2->D2_PEDIDO))

                    While Z98->(!Eof()) .And. Z98->Z98_NUMNF = SD2->D2_DOC

                            Reclock("Z98",.F.)

                                Z98->Z98_NUMNF  :=""
                                Z98->Z98_SERNF  :=""
                                Z98->Z98_ITENF  :=""

                            Z98->(MsUnlock())

                                        
                            oAtuStatus  := AtuStatus():new_AtuStatus()

                            oAtuStatus:execStatus_AtuStatus(Z98->Z98_COD,S_PCONCLUI)

                        Z98->(DbSkip())

                    enddo
            endif


        endif


return

/*/{Protheus.doc} ExcNFEmb
metodo para gera saldo  SC9 com a quantidade restante
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
Static Function ExcBol()                                                            

        DbSelectArea('ZB6')
        DbSetOrder(1)//ZB6_FILIAL+ZB6_PREFIX+ZB6_NUM+ZB6_PARC+ZB6_TIPO                                                                                                                 

        If  ZB6->(DbSeek(xFilial("ZB6")+SF2->F2_SERIE+SF2->F2_DOC))

            if empty(ZB6->ZB6_NUMBOR)
                    Reclock("ZB6",.F.)

                       ZB6->(dbDelete())

                    ZB6->(MsUnlock())
            endif

        endif


return



/*/{Protheus.doc} ExcNFEmb
metodo para gera saldo  SC9 com a quantidade restante
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
Static Function EstornaSD3()                                                            
Local cAliasSD2 := GetNextAlias()
Local nOpcAuto := 6 // Estornar
Local lMsErroAuto := .F.

            iif(Select(cAliasSD2)>0,(cAliasSD2)->(DbCloseArea()),Nil)

                cQuery :=		 "				   										   "
                cQuery += CRLF + " SELECT D2_XDOCSD3,D2_COD                                "
                cQuery += CRLF + " FROM "         + RetSqlName("SD2") +" SD2               "
                cQuery += CRLF + " WHERE D2_DOC     = '"+ SF2->F2_DOC +"'        		   "
                cQuery += CRLF + " AND   D2_SERIE   = '" +SF2->F2_SERIE   +"'              "
                cQuery += CRLF + " AND   D2_XDOCSD3 != ''                                  "
                cQuery += CRLF + " AND   D2_FILIAL = '" + xFilial("SD2")+"'                "
                cQuery += CRLF + " AND   SD2.D_E_L_E_T_='*'                                "

                TcQuery cQuery New Alias (cAliasSD2)

               while (cAliasSD2)->(!Eof()) 

                            
                            aAuto := {}
                            aadd(aAuto,{"D3_DOC", (cAliasSD2)->D2_XDOCSD3, Nil})
                            aadd(aAuto,{"D3_COD", (cAliasSD2)->D2_COD, Nil})
                            
                            DbSelectArea("SD3")
                            DbSetOrder(2)
                            DbSeek(xFilial("SD3")+alltrim((cAliasSD2)->D2_XDOCSD3)+(cAliasSD2)->D2_COD)
                        
                            MSExecAuto({|x,y| mata261(x,y)},aAuto,nOpcAuto)
        
                            If lMsErroAuto
                                MostraErro()
                            Else
                                conout("Estorno de movimentação multipla efetuada com sucesso")
                            EndIf

                   (cAliasSD2)->(DbSkip())

                enddo

                

return

