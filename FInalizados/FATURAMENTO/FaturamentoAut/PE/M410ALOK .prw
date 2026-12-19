#include 'protheus.ch'
#include 'topconn.ch'

User Function M410ALOK()
Local aArea := (GetArea())
Local lRet  := .T.
/* retirar ponto de entrada
if !FWIsInCallStack('U_uExecFatAut')

    if SC5->C5_XPEDEMB = 'S' .And. ALTERA

            DelSC9()

    Endif
    
endif
*/
Restarea(aArea)   

Return lRet

Static Function DelSC9()
local cAliasSC9 := GetNextAlias() 
local lRet      := .T.
            iif(Select(cAliasSC9)>0,(cAliasSC9)->(DbCloseArea()),Nil)

            cQuery :=		 "				   										        "
            cQuery += CRLF + " SELECT R_E_C_N_O_ AS REC , C9_PEDIDO , C9_ITEM,C9_PRODUTO    "
            cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9                    "
            cQuery += CRLF + " WHERE C9_PEDIDO   = '" + SC5->C5_NUM +"'                     "
            cQuery += CRLF + " AND   C9_CLIENTE  = '" + SC5->C5_CLIENTE+"'                  "
            cQuery += CRLF + " AND   C9_LOJA     = '" + SC5->C5_LOJACLI+"'                  "
            cQuery += CRLF + " AND   C9_FILIAL   = '" + xFilial("SC9")+"'                   "
            cQuery += CRLF + " AND   C9_NFISCAL  = ''                                       "
            //cQuery += CRLF + " AND   C9_XEMBARQ  = ''                                     "
            cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                      "

            TcQuery cQuery New Alias (cAliasSC9)
     

                While (cAliasSC9)->(!Eof()) 
                        
                        dbSelectArea("SC9")
                        SC9->(DbGoTo((cAliasSC9)->REC))                                            
                    
                           lRet:=   SC9->(A460Estorna())

						u_UnLkLibEstor()

               (cAliasSC9)->(DbSkip())

                Enddo
return
