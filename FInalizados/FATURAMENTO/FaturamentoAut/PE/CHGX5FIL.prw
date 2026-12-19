#INCLUDE "PROTHEUS.CH"

/*********************************************************************************
CHGX5FIL
   Utiliza Tabela 01 exclusiva em um SX5 compartilhado	
   Os registros da tabela 01 deve ter o campo X5_FILIAL preechido para cada filial.

@author  Eduardo Cestari
@since   06/01/2021
@version P12.1.027
*********************************************************************************/

User Function CHGX5FIL()

Local cRetorno := cFilant	// Retorna a filial da NF a ser gerada

Return cRetorno
