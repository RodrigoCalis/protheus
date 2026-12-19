#include 'protheus.ch'
#include 'topconn.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} AtuEmbNFe
Atualiza status do embarque nos casos de envio de nf-e pela rotina padrao - Spednfe

@type function
@version 1.0
@author David de Oliveira - Geeker Company
@since 08/09/2023
@link https://gkcmp.com.br (Geeker Company)
@return variant, Nil
/*/
user function AtuEmbNFe(cNota,cSerie)    
local cAliasQry     := qryInfo( cNota,cSerie )
local oAtuStatus    := nil

    if  !empty((cAliasQry)->Z98_COD)

        oAtuStatus  := AtuStatus():new_AtuStatus()

        oAtuStatus:execStatus_AtuStatus(( cAliasQry )->Z98_COD ,'F')

    endif

    if( Select( cAliasQry ) > 0 )
        ( cAliasQry )->( DbCloseArea() )
    endIf
    
return

static function qryInfo( cNota,cSerie )
    local cQuery    := ""
    local cAliasQry := GetNextAlias()

    cQuery += CRLF + "  SELECT Z98_COD
    cQuery += CRLF + "  FROM "+ RetSqlName("Z98") +" Z98
    cQuery += CRLF + "  WHERE   
    cQuery += CRLF + "          Z98.Z98_FILIAL      = '"+ xFilial("Z98")+"'
    cQuery += CRLF + "      AND Z98.Z98_NUMNF   = '"+ cNota +"'
    cQuery += CRLF + "      AND Z98.Z98_SERNF   = '"+ cSerie +"'
    cQuery += CRLF + "      AND Z98.D_E_L_E_T_  = ''

    TcQuery cQuery New Alias (cAliasQry)
    
return cAliasQry
