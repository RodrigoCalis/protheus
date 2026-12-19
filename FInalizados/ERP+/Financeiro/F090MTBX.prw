#INCLUDE "PROTHEUS.CH"

//-------------------------------------------------------------------
/*/{Protheus.doc} F090MTBX
Ponto de entrada para alterar variáveis na tela de baixa automática
do contas a pagar.

@version P12.1.27
@ return lRet
/*/
//-------------------------------------------------------------------
User Function F090MTBX()

Local cRet 	:= cMotBx

// Validações Universais TOTVS IP
If ExistBlock("TIPAC014",.F.,.T.)
    cRet := ExecBlock("TIPAC014",.F.,.T.,{})
Endif

Return cRet
