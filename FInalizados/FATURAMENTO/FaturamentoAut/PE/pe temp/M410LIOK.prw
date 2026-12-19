#include 'protheus.ch'
#include 'topconn.ch'

User Function M410LIOK()
Local aArea := (GetArea())
Local lRet  := .T.

if !FWIsInCallStack('U_uExecFatAut') .And. ALTERA

    if SC5->C5_XPEDEMB = 'S' 

        lRet:=  U_validSC6() 
        
    endif  

endif

restArea(aArea)
return lRet

User Function validSC6(lAllLines)
	Local aArea:= getArea()
	Local lRet := .T.
	Local nI,nY:=1,nX,nZ:=0
	Local cCampoMEM
	Local cCampoSC6
	Local aCampos  := strtokarr("C6_PRODUTO,C6_QTDVEN,C6_PRCVEN,C6_QTDLIB",',')
	Default lAllLines := .F.
	
	
	dbSelectArea("SC6")
	SC6->(dbSetOrder(1))
	SC6->(dbGoTop())
	

	IF lAllLines
		nY:= len(aCols)
	ENDIF
	
	For nX := 1 to nY

	SC6->(dbSeek(xFilial("SC6") + SC5->C5_NUM + aCols[n,aScan(aHeader,{|x| ALLTRIM(x[2]) == "C6_ITEM"})]))

		For nI := 1 to len(aCampos)
	
			cCampoMEM := aCols[n,aScan(aHeader,{|x| ALLTRIM(x[2]) == aCampos[nI]})]
			cCampoSC6 := SC6->(&(aCampos[nI]))
		
			IF cCampoMEM != cCampoSC6

				lRet := vldPedEmb() 

			ENDIF
			
		Next nI
	
		IIF(lRet,nZ++,)
	
		IF nY > 1 .AND. n < nY 
			n++ 
		ENDIF
		
	Next nX	
	
	lRet:= IIF(nY == nZ,.T., .F.)

	RestArea(aArea)
Return lRet

  Static Function vldPedEmb()
  Local lRet := .T.                            // Conteudo de retorno
   local cAliasZ99 := GetNextAlias()
   local cQuery := ""
       
    iif(Select(cAliasZ99)>0,(cAliasZ99)->(DbCloseArea()),Nil)
     

    cQuery += CRLF + " SELECT Z99_COD                                        "
    cQuery += CRLF + " FROM "         + RetSqlName("Z99") +" Z99             "
    cQuery += CRLF + " WHERE Z99_PEDIDO = '"+ SC5->C5_NUM+"'                 "
    cQuery += CRLF + " AND Z99_FILIAL = '"+xFilial("Z99")+"'                 "
    cQuery += CRLF + " AND Z99_STATUS IN ('EA','DC','DP','PC')               "
    cQuery += CRLF + " AND Z99.D_E_L_E_T_=''                                 "

    TcQuery cQuery New Alias (cAliasZ99)


         If !empty((cAliasZ99)->Z99_COD)

            lRet := .F.
            Help( , , "M410LIOK", , "Existem agendamentos em andamento para o pedido", 1, 0,,,,,,{"Alteração não será permitida"})

         endif

  Return(lRet)
