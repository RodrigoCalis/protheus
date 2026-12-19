#INCLUDE "protheus.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} MA461ROT
Ponto de Entrada para inclusão de opções personalizadas no menu
"Outras Ações" da rotina de Documento de Saída (MATA460/MATA460A):
Monitor NF-e Sefaz (SPEDNFE) e Impressão de DANFE (u_uImpDanfe).

@type user function
@author Cristiano Pedroni
@since 17/12/2026
@version 1.0
@return array, Array com as novas opções a adicionar no aRotina
@see U_uImpDanfe
/*/
//-------------------------------------------------------------------
User Function MA461ROT()
	Local aRotUser := {}

	AAdd( aRotUser, { '# Transf. e Prep. Doc. Saída', 'u_TrfM460'  , 0, 8, 0, NIL } )
	AAdd( aRotUser, { '# Monitor NF-e Sefaz'        , 'SPEDNFE'    , 0, 8, 0, NIL } )
	AAdd( aRotUser, { '# DANFE'                     , 'u_uImpDanfe', 0, 8, 0, NIL } )
Return aRotUser
