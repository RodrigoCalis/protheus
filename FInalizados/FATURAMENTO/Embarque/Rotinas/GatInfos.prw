#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} GATZ98
Gatilhos

@author 	David de Oliveira - Geeker Company
@since 		30/01/2023
@version	1.0
/*/

User Function GatInfos(nOperation)

        U_GATZ98()

        U_GATZ99()

    //Ajuste dos bloequeios da telas
    u_TrDelOpc()
    
    U_FocusGrid()

return

/*/{Protheus.doc} GATZ98
Gatilho para o grid Z98

@author 	David de Oliveira - Geeker Company
@since 		30/01/2023
@version	1.0
/*/

User Function GATZ98()
local oModel    := FwModelActive()
Local oModelZ98 := oModel:GetModel( 'Z98DETAIL' )
local oView     := FWViewActive()  
Local nPesoLiq  := 0
Local nx
Local nOperation:= oModel:GetOperation()
Local cProduto  := ""
Local aVolumes  := {}


    if  nOperation != 5 

           for nX = 1 to oModelZ98:Length()

	        oModelZ98:GoLine(nX)

            cProduto := alltrim(oModelZ98:GetValue("Z98_PRODUT"))
            cItem    := alltrim(oModelZ98:GetValue("Z98_ITEM"))


                    nPesoLiq := CalPesoTot(cProduto,cItem)
                    aVolumes := CalcVolumes(cProduto,cItem)

                    oModelZ98:loadValue('Z98_PESO'  , nPesoLiq)

                    if len(aVolumes) > 0

                        oModelZ98:loadValue('Z98_FARDO' , aVolumes[1][1])
                        oModelZ98:loadValue('Z98_BAG'   , aVolumes[1][2])
                        oModelZ98:loadValue('Z98_TARA'  , aVolumes[1][3])
                    else

                        oModelZ98:loadValue('Z98_FARDO' , 0)
                        oModelZ98:loadValue('Z98_BAG'   , 0)
                        oModelZ98:loadValue('Z98_TARA'  , 0)

                    endif
                    
            next nx

        oView:refresh()
        
        oView:lModify := .T.  

    endif

return 

/*/{Protheus.doc} GATZ99
Gatilho para  Z99

@author 	David de Oliveira - Geeker Company
@since 		30/01/2023
@version	1.0
/*/

User Function GATZ99()
Local oModel     := FwModelActive() 
Local oModelZ99  := oModel:GetModel( 'Z99MASTER' ) 
local oView      := FWViewActive()
Local nOperation := oModel:GetOperation()  
Local cNewStat   := oModelZ99:GetValue("Z99_STATUS")
Local cStatus    := ""

    if  cNewStat = 'EA'

        cStatus :=   "Agendado"

    elseif cNewStat = 'DC' 

        cStatus := "Disp.Carregamento"

    elseif cNewStat = 'DP' 

        cStatus := "Disp.Pesagem"	

    elseif cNewStat = 'PC' 

        cStatus := "Pesagem Concluída"

    elseif cNewStat = 'VD' 

        cStatus := "Venda Direta" 	 

    elseif cNewStat = 'F'  

        cStatus := "Faturado"	 	 

    else

        cStatus := "NF não autorizada"
        
    endif

        if  nOperation != 5 
                oModelZ99:loadValue('Z99_DSTAT' , cStatus)    
                
                oView:refresh()
                
                oView:lModify := .T.   
        endif

return

/*/{Protheus.doc} CalPesoTot
Funcao calcula peso total
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

Static Function CalPesoTot(cProduto,cItem)
Local nPeso		:= 0
Local cAliasZ96 := GetNextAlias()
Local cQuery    := " "

			cQuery :=        "													 						"
			cQuery += CRLF + " SELECT SUM(Z96_PESOL) PESOL                                          	"
			cQuery += CRLF + " FROM "+ RetSqlName("Z96") +"	Z96 				 						"
			cQuery += CRLF + " WHERE											 						"
			cQuery += CRLF + " Z96.Z96_COD='"+Z99->Z99_COD+"'							 				"
			cQuery += CRLF + " AND Z96.Z96_PEDIDO='"+Z99->Z99_PEDIDO+"'					 				"
			cQuery += CRLF + " AND Z96.Z96_PRODUT='"+cProduto+"'						                "
			cQuery += CRLF + " AND Z96.Z96_ITEM='"+cItem+"'	 						                    "
			cQuery += CRLF + " AND Z96.D_E_L_E_T_ = ''       	                 						"

			TcQuery cQuery New Alias (cAliasZ96)

				If empty((cAliasZ96)->PESOL)

					nPeso   := 0

				else

					nPeso 	:= (cAliasZ96)->PESOL

				endif

            if( Select (cAliasZ96) > 0 )
                (cAliasZ96) ->( DbCloseArea() )
            endIf

return nPeso

/*/{Protheus.doc} CalcVolumes
Funcao totaliza fardos e bags
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

Static Function CalcVolumes(cProduto,cItem)
Local cAliasZ97 := GetNextAlias()
Local cQuery    := " "
Local aVolumes  := {}

			cQuery :=        "													 						        "
			cQuery += CRLF + " SELECT SUM(Z97_FARDO) AS FARDO, SUM(Z97_BAG) AS BAG, SUM(Z97_TRBAG) AS TRBAG     "
			cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 				 						        "
			cQuery += CRLF + " WHERE											 						        "
			cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'							 				        "
			cQuery += CRLF + " AND Z97.Z97_PRODUT='"+cProduto+"'						                        "
			cQuery += CRLF + " AND Z97.Z97_ITEM='"+cItem+"'	 						                            "
			cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                 						        "

			TcQuery cQuery New Alias (cAliasZ97)

				If !empty((cAliasZ97)->FARDO) .Or. !empty((cAliasZ97)->BAG) .Or. !empty((cAliasZ97)->TRBAG)

                        aadd(aVolumes,{(cAliasZ97)->FARDO,(cAliasZ97)->BAG,(cAliasZ97)->TRBAG})

				endif

            
            if( Select (cAliasZ97) > 0 )
                (cAliasZ97) ->( DbCloseArea() )
            endIf

return aVolumes




/*/{Protheus.doc} FocusGrid
Funcao ajusta foco nos grids
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

User Function FocusGrid()
local oView     := FWViewActive()
Local oModel    := FwModelActive() 
Local oModelZ98 := oModel:GetModel( 'Z98DETAIL' )
Local oModelZ97 := oModel:GetModel( 'Z97DETAIL' )
Local oModelZ96 := oModel:GetModel( 'Z96DETAIL' )


    oModelZ98:SetLine(1)
    oModelZ97:SetLine(1)
    oModelZ96:SetLine(1)


    oView:refresh()

return
