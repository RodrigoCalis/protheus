#INCLUDE "PROTHEUS.CH"

//-------------------------------------------------------------------
/*/{Protheus.doc} A010TOK
Ponto de entrada para efetuar validações na inclusão de cadastro de
produto.

@version P12.1.27
@ return lRet
/*/
//-------------------------------------------------------------------
User Function A010TOK()

Local lRet 	:= .t.

// Validações Universais TOTVS IP
If ExistBlock("TIPAC005",.F.,.T.)
    lRet := ExecBlock("TIPAC005",.F.,.T.,{})
Endif

Return lRet
