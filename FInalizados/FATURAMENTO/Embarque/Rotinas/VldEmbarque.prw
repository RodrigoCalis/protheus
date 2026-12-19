#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} VldExcEmb
Funcao para validar exclusao do embarque

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/


User Function VldEmbarque(oModel)
Local nOperation := oModel:GetOperation()
Local lRet          := .T.


        If ( nOperation == 5 )
          lRet:= u_VldExcEmb()
        EndIf

        If ( nOperation == 4 )

         lRet:= u_VldAltera()

        EndIf

return lRet


User Function VldExcEmb()
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local cEmbarque     := oModelZ99:GETVALUE("Z99_COD")
Local cStatus       := alltrim(oModelZ99:GETVALUE("Z99_STATUS"))
Local lRet          := .T.
Local cErro         := ""

        If cStatus = 'F'

            lRet := .F.

            cErro +=  CRLF+"Agendamento faturado"+ CRLF 

                Help( , ,'Operação inválida',, cErro, 1, 0, , , , , , {"Estorne as etapas para continuar."})
                return

       else

            if cStatus = 'DP'

                    lRet := .F.

                    cErro += CRLF+"Agendamento carregado"+ CRLF 

            endif

            DbSelectArea("Z96") 
            DbSetOrder(1)//Z96_FILIAL+Z96_COD+Z96_PEDIDO+Z96_ITEM+Z96_SEQPES

            if Z96->(DbSeek(xFilial("Z96")+cEmbarque))

                lRet := .F.

                cErro += CRLF+"Existe pesagem registrada para este Agendamento"+ CRLF 

            endif


            DbSelectArea("Z97")
            DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

            if Z97->(DbSeek(xFilial("Z97")+cEmbarque))

                lRet := .F.
                cErro += CRLF+"Existe aferição para este Agendamento"+ CRLF

            endif


            if lRet

                execEstorno()
            else
                
                Help( , ,'Operação inválida',, cErro, 1, 0, , , , , , {"Estorne as etapas para continuar."})
                return

            endif

        endif


return lRet


Static Function execEstorno()
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local cEmbarque     := oModelZ99:GETVALUE("Z99_COD")
Local cPedido       := oModelZ99:GETVALUE("Z99_PEDIDO")
Local lRet          := .T.
local cAliasTmp := GetNextAlias() 

            iif(Select(cAliasTmp)>0,(cAliasTmp)->(DbCloseArea()),Nil)

            cQuery :=		 "				   										   "
            cQuery += CRLF + " SELECT R_E_C_N_O_ as RECNO                              "
            cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
            cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ cPedido   +"'                    "
            cQuery += CRLF + " AND   C9_FILIAL  = '" + xFilial("SC9")+"'               "
            cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
            cQuery += CRLF + " AND   C9_XEMBARQ  = '"+cEmbarque+"'   			       "
            cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
            cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

            TcQuery cQuery New Alias (cAliasTmp)
                
            
            While (cAliasTmp)->(!Eof())

                dbSelectArea("SC9")
                SC9->(DbGoTo((cAliasTmp)->RECNO))
            
                    Reclock("SC9",.F.)

                        SC9->C9_XEMBARQ	:= ''

                    SC9->(MsUnlock())
                
               (cAliasTmp)->(DbSkip())
               
            EndDo

return lRet
