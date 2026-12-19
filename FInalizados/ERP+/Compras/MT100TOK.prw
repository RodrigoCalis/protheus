#INCLUDE "PROTHEUS.CH"

//-------------------------------------------------------------------
/*/{Protheus.doc} MT100TOK
Ponto de entrada para efetuar validações na inclusão de documento de
entrada.

@version P12.1.27
@ return lRet
/*/
//-------------------------------------------------------------------
User Function MT100TOK()

Local lRet 	:= .t.

// Validações Universais TOTVS IP
If ExistBlock("TIPAC007",.F.,.T.)
    lRet := ExecBlock("TIPAC007",.F.,.T.,{})
Endif

Return lRet
