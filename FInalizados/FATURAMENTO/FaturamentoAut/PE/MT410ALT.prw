/*/{Protheus.doc} MT410ALT
Na cópia do Pedido de Venda, zera os campos especificos
https://tdn.totvs.com/display/public/PROT/MT410ALT
@type		User Function
@author  	David de Oliveira - Geeker Company
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------
#include 'protheus.ch'
#include 'topconn.ch'

User Function MT410ALT()
Local aArea     := GetArea()
Local lRet      := .T.
Local nPItem    := aScan(aHeader,{|x| AllTrim(x[2])=='C6_ITEM'})
Local nPProduto := aScan(aHeader,{|x| AllTrim(x[2])=='C6_PRODUTO'})
Local nPQtdVen  := aScan(aHeader,{|x| AllTrim(x[2])=='C6_QTDVEN' })
Local nPPrcVen  := aScan(aHeader,{|x| AllTrim(x[2])=='C6_PRCVEN' })
Local nPxEmb    := aScan(aHeader,{|x| AllTrim(x[2])=='C6_XQTDEMB'})
Local nx 
Local cItem     := ""
Local cProduto  := ""
Local nPrcVen   := 0
Local nQtdVen   := 0
Local lCred     := .T.
Local aEmpenho  := 0
Local nLimCred  := 0
Local pTol      := GetMv('MV_XTOLEMB')
Local nValTol   := 0
Local nValCred  := 0
Local nValFat   := 0
Local nQtdEnt   := 0
Local nQtdLib   := 0
local cAliasSC9 := GetNextAlias() 

    if !FWIsInCallStack('U_uExecFatAut')

            for nx := 1 to len(aCols)
        
                    nQtdVen     := acols[nx][nPQtdVen]
                    nPrcVen     := acols[nx][nPPrcVen]
                    nQtdLib     := acols[nx][nPxEmb]
                    cItem       := acols[nx][nPItem]
                    cProduto    := acols[nx][nPProduto]
                    

                    nLimCred    := (SA1->A1_LC - SA1->A1_SALDUP - SA1->A1_SALPEDL) 

                    nValTol 	:= (nLimCred*pTol)/100

                    nValCred	:= nLimCred+nValTol

                    nValFat     :=  nQtdVen * nPrcVen

                    nValLib     := nQtdLib * nPrcVen

                    nValLib     += (nValLib*pTol)/100

                    DbSelectArea("SC6")
                    DbSetOrder(1)//C6_FILIAL+C6_NUM+C6_ITEM+C6_PRODUTO
                    SC6->(DbSeek(xFilial("SC6")+SC5->C5_NUM +cItem+cProduto))

                    nQtdEnt     := SC6->C6_QTDENT

                    nQtdFat     := nQtdVen - nQtdEnt
                        
                            lCred := MaAvalCred(SC5->C5_CLIENTE,SC5->C5_LOJACLI,nValFat,SC5->C5_MOEDA,.T.,aEmpenho,0,nValCred)		
                                    
                            iif(Select(cAliasSC9)>0,(cAliasSC9)->(DbCloseArea()),Nil)

                            cQuery :=		 "				   										   "
                            cQuery += CRLF + " SELECT R_E_C_N_O_  as REC                               "
                            cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
                            cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ SC5->C5_NUM+"'                   "
                            cQuery += CRLF + " AND   C9_ITEM    = '" + cItem +"'                       "
                            cQuery += CRLF + " AND   C9_CLIENTE    = '" + SC5->C5_CLIENTE +"'          "
                            cQuery += CRLF + " AND   C9_LOJA       = '" + SC5->C5_LOJACLI +"'          "
                            cQuery += CRLF + " AND   C9_FILIAL   = '" + xFilial("SC9")+"'              "
                            //cQuery += CRLF + " AND   C9_XEMBARQ  = ''                                  "
                            cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
                            cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
                            cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

                            TcQuery cQuery New Alias (cAliasSC9)

                            If !empty((cAliasSC9)->REC)
                            
                                dbSelectArea("SC9")
                                SC9->(DbGoTo((cAliasSC9)->REC))
                            
                                        lRet:=   SC9->(A460Estorna())

                                u_UnLkLibEstor()

                            endif

                                if M->C5_XLIBEMB = 'S'

                                        MaLibDoFat((SC6->(RecNo())) , nQtdFat,.T.,.F.,.F.,.F.,.F.,.F.) //Sem bloqueio

                                else

                                        if lCred 
                                        
                                            MaLibDoFat((SC6->(RecNo())) , nQtdFat,.T.,.F.,.F.,.F.,.F.,.F.) //Sem bloqueio
                                        
                                        else	
                                        
                                            MaLibDoFat((SC6->(RecNo())) , nQtdFat,.F.,.F.,.F.,.F.,.F.,.F.) // Com bloqueio

                                            RecLock("SC5",.F.)

                                                SC5->C5_XLIBEMB := "N"

                                            SC5->(MsUnlock())

                                        endif
                                        
                                endif        

            next nx
            
            //-Atualiza o Cabec do PV
            MaLiberOk({ SC5->C5_NUM }, .T.)
    endif

     Restarea(aArea) 
     
Return lRet
