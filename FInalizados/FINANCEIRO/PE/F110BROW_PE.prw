
#Include 'Totvs.ch'

/*/{Protheus.doc} F110BROW
	
    PE - Baixa a Receber Automática.

	@author 	Cassandra J. Silva
	@since 		03/12/2026
/*/
//======================================================================================================================================= 
User Function F110BROW()
//======================================================================================================================================= 
    //--- Define o indice de ordenacao da tabela SE1:
    SE1->(dbSetOrder(3)) //--- E1_FILIAL+E1_NATUREZ+E1_NOMCLI...

Return Nil
