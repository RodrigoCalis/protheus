#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"


/*/{Protheus.doc} GrvNfeEmb
Classe ppara salvar numero da nf-e no embarque.

@author David de Oliveira - Geeker Company
@since 23/03/2023
@version 1.0
/*/

user function uGrvNfeEmb()
	local oGrvNfeEmb 	:= GrvNfeEmb():new()

	oGrvNfeEmb:execGrv_GrvNfeEmb()

return

class GrvNfeEmb


data cErro

	method new() constructor

    method execGrv_GrvNfeEmb()

endclass

method new() class GrvNfeEmb

return

method execGrv_GrvNfeEmb() class GrvNfeEmb
local nNumNF:= SD2->D2_DOC
local nSerie:= SD2->D2_SERIE                                                                                                     


    DbSelectArea("SD2")
    DbSetOrder(3)//D2_FILIAL+D2_DOC+D2_SERIE+D2_CLIENTE+D2_LOJA+D2_COD+D2_ITEM   
    SD2->(DbSeek(xFilial("SD2")+nNumNF+nSerie))
    

    While SD2->(!Eof()) .And. nNumNF=SF2->F2_DOC
        DbSelectArea("Z98") 
        DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM 

        if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD+SD2->D2_PEDIDO+SD2->D2_ITEMPV))

                    Reclock("Z98",.F.)

                        Z98->Z98_NUMNF := SD2->D2_DOC
						Z98->Z98_SERNF := SD2->D2_SERIE
                        Z98->Z98_ITENF := SD2->D2_ITEM

                    Z98->(MsUnlock())
        endif

        SD2->(DbSkip())
    Enddo

return
