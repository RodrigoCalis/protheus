#include "totvs.ch"

static cProdutos := ""
static cItem     := ""
static cDesc     := ""

/*/{Protheus.doc} ConsProd
Rotina de consulta específica do produto.
@type function
@author Raphael Koury Giusti
@since 04/05/2020
/*/
user function zConsProd()
    local oConsProd := ConsProdAgend():new()
    local cVariavel	:= alltrim(ReadVar())
    local oModel    := FwModelActive()
    local oView      := FWViewActive()
    local oModAfer  := oModel:getModel('Z97DETAIL')

        oConsProd:exec()

        if !empty(alltrim(oConsProd:cItemSel))

            cItem       := alltrim(oConsProd:cItemSel)
            cProdutos   := alltrim(oConsProd:cProdSel)
            cDesc       := alltrim(oConsProd:cDescSel)

            FreeObj(oConsProd)

            oModAfer:loadValue('Z97_ITEM' , cItem)     
            oModAfer:loadValue('Z97_NOMPRD' , cDesc)     
            M->Z97_PRODUT   := cProdutos

            oView:refresh()
                    
            oView:lModify := .T.   

        endif
    
return .T.

