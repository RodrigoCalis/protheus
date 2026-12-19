/*/{Protheus.doc} MT410CPY
Na cópia do Pedido de Venda, zera os campos especificos
https://tdn.totvs.com/pages/releaseview.action?pageId=6784349
@type		User Function
@author  	David de Oliveira - Geeker Company
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------


User Function MT410CPY()
Local aArea   := GetArea()
Local lRet    := .T.
Local nPxEmb  := aScan(aHeader,{|x| AllTrim(x[2])=='C6_XQTDEMB' })
Local nx

    M->C5_XLIBEMB := 'N'
    M->C5_ZZDVENC := ctod("")
    M->C5_XPEDEMB := ''


        for nx := 1 to len (acols)

            acols[nx][nPxEmb] := 0

        next 


    RestArea(aArea)
    
Return lRet
