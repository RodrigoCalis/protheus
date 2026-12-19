#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} VldAltera
Funcao para validar carregamento

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
user function TrDelOpc()

    local oModel	:= FWModelActive()
    local oView     := FWViewActive()           
    local oModCab   := oModel:getModel('Z99MASTER')
    local oModPrd   := oModel:getModel('Z98DETAIL')
    local oModAfer  := oModel:getModel('Z97DETAIL')
    local oModPeso  := oModel:getModel('Z96DETAIL')
    local cCodEmb   := ""
    local cCodCac   := ""
    local cTpTran   := ""
    local lTemAfer  := .F.
    
    lAltCab := .T.
	lAltZ98	:= .T.
	lAltZ96	:= .T.
    lAltZ97 := .T.
 
    if( !INCLUI )
        cCodEmb     := oModCab:GetValue('Z99_COD')
        cTpTran     := oModCab:GetValue('Z99_TPTRAN')
        cCodCac     := oModAfer:GetValue('Z97_NUMCAC')
        lTemAfer    := temAfericao( cCodEmb )
        lTemPeso    := temPeso( cCodEmb,cCodCac,cTpTran )

        if( FWIsInCallStack("u_TlCarregamento") )         

            //02 - Carregamento só pode alterar fardo, bag e tara.
            lAltCab := .F.
            lAltZ96 := .F.

            //Melhoria 150 - David Oliveira - Geeker company
            lAltZ98 := .F.

            oModPrd:SetNoDeleteLine ( .T. )                
            oModPrd:SetNoInsertLine ( .T. )

            oModAfer:SetNoDeleteLine ( .T. )    
            oModPeso:SetNoDeleteLine ( .T. )

        elseIf( FWIsInCallStack("u_uEmbarque") )

            //01 - Alteração, não pode alterar fardo, bag e tara
            lAltZ98 := .F.

            //Melhoria 150 - David Oliveira - Geeker company
            lAltZ97 := .F.

            //04 - Alteração com aferiacao, nao pode excluir os produtos
            //03 - Alteração com aferiacao, nao pode alterar os campos do cabeçalho
            //08 - Alteração com aferiacao, nao pode alterar os dados da afericao, apenas excluir ou incluir uma nova
            if( lTemAfer )
                lAltCab := .F.
                //lAltZ97 := .F.
                          
            endIf

            //07 - Alteracao, nao pode alterar a parte da pesagem
            //09 - Alteracao, nao pode incluir pesagem
            lAltZ96 := .F.

            //oModPeso:SetNoDeleteLine ( .F. )
        endIf
    endIf
    
    //oModPrd:SetNoDeleteLine ( .T. ) 
    oModAfer:SetNoInsertLine ( .T. )
    oModPrd:SetNoInsertLine ( .T. ) 
    oModPeso:SetNoInsertLine ( .T. )
    oView:refresh()

return

/*/{Protheus.doc} temAfericao
Funcao pra identificar se existe efericao

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
static function temAfericao( cCodEmb )
    local cQuery    := ""    
    local cAliasQry := GetNextAlias()
    local lTemAfer  := .F.

    cQuery += CRLF + "  SELECT COUNT( * ) CONTA
    cQuery += CRLF + "  FROM "+ RetSqlName("Z97") +" Z97    
    cQuery += CRLF + "  WHERE   
    cQuery += CRLF + "          Z97.D_E_L_E_T_ = ''
    cQuery += CRLF + "      AND Z97.Z97_COD     = '"+ cCodEmb +"'
	
	TcQuery cQuery New Alias (cAliasQry)

    if( Select( cAliasQry ) > 0 )

        if( ( cAliasQry )->CONTA > 0 )
            lTemAfer := .T.
        endIf

        ( cAliasQry )->( DbCloseArea() )
    endIf
    
return lTemAfer

/*/{Protheus.doc} temPeso
Funcao pra identificar se existe peso

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
static function temPeso( cCodEmb,cCodCac,cTpTran )
    local cQuery    := ""    
    local cAliasQry := GetNextAlias()
    local lTemPeso  := .F.

    cQuery += CRLF + "  SELECT COUNT( * ) CONTA
    cQuery += CRLF + "  FROM "+ RetSqlName("Z96") +" Z96
    cQuery += CRLF + "  WHERE   
    cQuery += CRLF + "          Z96.D_E_L_E_T_ = ''
    cQuery += CRLF + "      AND Z96.Z96_COD    = '"+ cCodEmb +"'

    If cTpTran == '1'
         cQuery += CRLF + "      AND Z96.Z96_NUMCAC    = '"+ cCodCac +"'
    endif
    
	TcQuery cQuery New Alias (cAliasQry)

    if( Select( cAliasQry ) > 0 )

        if( ( cAliasQry )->CONTA > 0 )
            lTemPeso := .T.
        endIf

        ( cAliasQry )->( DbCloseArea() )
    endIf
    
return lTemPeso
