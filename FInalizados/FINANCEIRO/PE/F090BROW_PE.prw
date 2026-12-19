#Include 'Totvs.ch'

/*/{Protheus.doc} F090BROW
	
    O ponto de entrada F090BROW sera executado antes da Mbrowse da baixa automática.

	@author 	Cassandra J. Silva
	@since 		03/12/2026
/*/
//======================================================================================================================================= 
User Function F090BROW()
//======================================================================================================================================= 

    //--- Define o indice de ordenacao da tabela SE2:
    SE2->(dbSetOrder(2)) //--- E2_FILIAL+E2_NATUREZ+E2_NOMFOR+E2_PREFIXO+E2_NUM+E2_PARCELA+E2_TIPO+E2_FORNECE

Return Nil
