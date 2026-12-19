#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"


/*/{Protheus.doc} GATZ97
Gatilho para o grid Z97

@author 	David de Oliveira - Geeker Company
@since 		30/01/2023
@version	1.0
/*/

User Function GATZ97(nOpc)
local oModel    := FwModelActive()
Local oModelZ97:= oModel:GetModel( 'Z97DETAIL' )
local cDescTran := ""
local cNomMot	:= ""
local cRet		:= ""
Local lRet		:= .T.

	if !empty(oModelZ97:GETVALUE("Z97_PRODUT")) .And. nOpc = 4

			lRet := u_qryZ97(oModelZ97:GETVALUE("Z97_PRODUT"))

			if !lRet

				alert( "Produto não disponível para carregamento.")

					oModelZ97:loadValue('Z97_PRODUT' , '') 
					oModelZ97:loadValue('Z97_ITEM'   , '') 
					oModelZ97:loadValue('Z97_NOMPRD' , '') 
			endif
			
	elseif empty(oModelZ97:GETVALUE("Z97_PRODUT")) .And. nOpc = 4

					oModelZ97:loadValue('Z97_PRODUT' , '') 
					oModelZ97:loadValue('Z97_ITEM'   , '') 
					oModelZ97:loadValue('Z97_NOMPRD' , '') 
					oModelZ97:loadValue('Z97_FARDO'  , 0) 
					oModelZ97:loadValue('Z97_BAG'    , 0) 
					oModelZ97:loadValue('Z97_TRBAG'  , 0) 


	endif

	if !empty(oModelZ97:GETVALUE("Z97_TRANSP")) .And. nOpc = 1

		cDescTran := ALLTRIM(POSICIONE("SA4",1,xFilial("SA4")+oModelZ97:GETVALUE("Z97_TRANSP"),"A4_NREDUZ"))

		cRet:=cDescTran

			if empty(cDescTran)

				alert( "Transportadora não existe")

			endif

	endif

	if !empty(oModelZ97:GETVALUE("Z97_NUMCAC")) .And. nOpc = 3

			DbSelectArea("Z95")
			DbSetOrder(1)

        	
			if !Z95->(DbSeek(xFilial("Z95")+oModelZ97:GETVALUE("Z97_NUMCAC")))

					alert( "Caçamba não existe")
					oModelZ97:loadValue('Z97_NUMCAC' , "") 

			end


	endif

	if !empty(oModelZ97:GETVALUE("Z97_CODMOT")) .And. nOpc = 2

		cNomMot := ALLTRIM(POSICIONE("DA4",1,xFilial("DA4")+oModelZ97:GETVALUE("Z97_CODMOT"),"DA4_NOME"))
		
		cRet:=cNomMot

			if empty(cNomMot)

				alert("Motorista não existe")

			endif

	endif

	
	if !empty(oModelZ97:GETVALUE("Z97_PLACA")) .And. nOpc = 3

		DbSelectArea("DA3")
		DbSetOrder(1)

		if !DA3->(DbSeek(xFilial("DA3")+oModelZ97:GETVALUE("Z97_PLACA")))

			alert("Veículo não existe")
			oModelZ97:loadValue('Z97_PLACA' , "") 
			oModelZ97:loadValue('Z97_DECPLA' ,"") 
		else

				oModelZ97:loadValue('Z97_DECPLA' , DA3->DA3_PLACA) 

				DbSelectArea("Z99") 
				DbSetOrder(1)

				if Z99->(DbSeek(xFilial("Z99")+Z99->Z99_COD))
					
					Reclock("Z99",.F.)

					Z99->Z99_PLACA := oModelZ97:GETVALUE("Z97_PLACA")

					Z99->(MsUnlock())

				endif

		endif
		
	elseif empty(oModelZ97:GETVALUE("Z97_PLACA")) .And. nOpc = 3

			oModelZ97:loadValue('Z97_DECPLA' ,"") 

	endif

return cRet



/*/{Protheus.doc} GATZ98
Gatilho para validar o grid Z98

@author 	David de Oliveira - Geeker Company
@since 		30/01/2023
@version	1.0
/*/

User Function VldZ98(nOpc)
local oModel    := FwModelActive()
Local oModelZ98:= oModel:GetModel( 'Z98DETAIL' )
local cDescTran := ""
local cNomMot	:= ""
local cRet		:= .T.
local cCodCac	:= oModelZ98:GETVALUE("Z98_NUMCAC")

		if Z99->Z99_TPTRAN  == '1'

				if empty(cCodCac) .And. nOpc == 1

					alert("Preencha o número da caçamba")
					oModelZ98:loadValue('Z98_FARDO' , 0) 
					oModelZ98:loadValue('Z98_BAG'   , 0) 
					
				endif

				if !empty(oModelZ98:GETVALUE("Z98_NUMCAC")) .And. nOpc = 2

				DbSelectArea("Z95")
				DbSetOrder(1)

				
				if !Z95->(DbSeek(xFilial("Z95")+oModelZ98:GETVALUE("Z98_NUMCAC")))

						alert( "Caçamba não existe")
						oModelZ98:loadValue('Z98_NUMCAC' , "") 

				end


		endif

	endif

return
/*/{Protheus.doc} getDadPrdAgend
Busca dados do produto.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
User Function qryZ97(cProduto) 
local cSql  := ""
local cAliasProd := getNextAlias()
Local lRet := .T.
        
        cSql += " SELECT " + CRLF
        cSql += "       Z98_ITEM,Z98_PRODUT,Z98_NOMPRD " + CRLF
        cSql += " FROM "+RetSQLName("Z98")+" Z98 (NOLOCK)  " + CRLF
        cSql += " WHERE Z98_COD = '"+Z99->Z99_COD+"'       " + CRLF
		cSql += " AND Z98_PRODUT = '"+cProduto+"'    	   " + CRLF
        cSql += " AND   Z98_PFIM !='S'                     " + CRLF
        cSql += " AND D_E_L_E_T_= ''                       " + CRLF


        dbUseArea(.T.,'TOPCONN',TCGENQRY(,,cSql),(cAliasProd),.F.,.T.)
        
		if empty((cAliasProd)->Z98_PRODUT )

			lRet:=.F.

		endif
		

return lRet
