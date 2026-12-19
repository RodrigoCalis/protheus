#INCLUDE "PROTHEUS.CH"

//-------------------------------------------------------------------
/*/{Protheus.doc} MT410TOK
Ponto de entrada para efetuar validações na inclusão de pedido de 
vendas.

@version P12.1.27
@ return lRet
/*/
//-------------------------------------------------------------------
User Function MT410TOK()

Local lRet 	:= .t.

// Validações Universais TOTVS IP
If ExistBlock("TIPAC008",.F.,.T.)
    lRet := ExecBlock("TIPAC008",.F.,.T.,{})
Endif

Return lRet
