#INCLUDE "protheus.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} MA410MNU
Ponto de Entrada para inclusão de opções personalizadas no menu
"Outras Ações" da rotina de Pedido de Vendas (MATA410):
Monitor NF-e Sefaz (SPEDNFE) e Impressão de DANFE (u_uImpDanfe).

@type user function
@author Cristiano Pedroni
@since 17/12/2026
@version 1.0
@return Nil
@see U_uImpDanfe
/*/
//-------------------------------------------------------------------
User Function MA410MNU()
	AAdd( aRotina, { '# Monitor NF-e Sefaz', 'SPEDNFE'    , 0, 8, 0, NIL } )
	AAdd( aRotina, { '# DANFE'             , 'u_uImpDanfe', 0, 8, 0, NIL } )
Return
