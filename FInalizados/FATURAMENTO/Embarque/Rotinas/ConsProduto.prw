#include "totvs.ch"

static cProdutos := ""

/*/{Protheus.doc} ConsProduto
Rotina de consulta específica do produto.
@type function
@author Raphael Koury Giusti
@since 04/05/2020
/*/
user function ConsProduto()
    local oConsProd := ConsEspProd():new()
    local cVariavel	:= alltrim(ReadVar())

        oConsProd:exec()
        cProdutos  := alltrim(oConsProd:cProdSel)
        FreeObj(oConsProd)
    
        M->Z98_NUMCAC:=cProdutos
return .T.

