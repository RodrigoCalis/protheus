#Include 'Protheus.ch'
#Include 'TopConn.ch'

/*/{Protheus.doc} MTA681MNU
Ponto de Entrada para adicionar rotina no Outras Acoes da rotina MATA681 (Apontamento Producao PCP Mod2).
@type function
@author Cristiano Pedroni
@since 30/01/2025
@version 1.0
@return 
/*/

User Function MTA681MNU()

	aAdd(aRotina, {"# Reimpressao Etiqueta Producao", "u_RETIQPROD()", 0 , 2, 0, .F.})

Return
