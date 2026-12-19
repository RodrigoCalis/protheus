#include 'protheus.ch'
#include 'topconn.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} AjCpNvZ97
Ajustar os campos indicando que não é mais uma linha nova

@type function
@version 1.0
@author Fabio Hayama - Geeker Company
@since 08/05/2023
@link https://gkcmp.com.br (Geeker Company)
@return variant, Nil
/*/
user function AjCpNvZ97( oModel )    
    local cCodigo       := FwFldGet("Z99_COD")
    local cAliasQry     := qryInfo( cCodigo )

    while( !(cAliasQry)->( Eof() ) )

        Z97->( DbGoTo( (cAliasQry)->Z97RECNO ) )
        Z97->( RecLock("Z97", .F.) )
            Z97->Z97_NVLIN := "N"

        Z97->( MsUnlock() )

        ( cAliasQry )->( DbSkip() )
    endDo

    if( Select( cAliasQry ) > 0 )
        ( cAliasQry )->( DbCloseArea() )
    endIf
    
return

static function qryInfo( cCodigo )
    local cQuery    := ""
    local cAliasQry := GetNextAlias()

    cQuery += CRLF + "  SELECT Z97.R_E_C_N_O_ Z97RECNO
    cQuery += CRLF + "  FROM "+ RetSqlName("Z97") +" Z97
    cQuery += CRLF + "  WHERE   
    cQuery += CRLF + "          Z97.Z97_FILIAL  = '"+ xFilial("Z97")    +"'
    cQuery += CRLF + "      AND Z97.Z97_COD     = '"+ cCodigo           +"'
    cQuery += CRLF + "      AND Z97.D_E_L_E_T_  = ''


    TcQuery cQuery New Alias (cAliasQry)
    
return cAliasQry
