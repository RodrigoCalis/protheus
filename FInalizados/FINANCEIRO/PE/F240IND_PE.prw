#Include 'Totvs.ch'

/*/{Protheus.doc} F240IND
	
    Ponto de entrada para alterar o índice (ordenação) da tela de seleção do Borderô de Pagamentos (FINA240).

	@author 	Cassandra J. Silva
	@since 		03/12/2026
/*/
//======================================================================================================================================= 
User Function F240IND()
//======================================================================================================================================= 
    Local nIndice := 1

    //--- Define o indice de ordenacao da tabela SE2:
    nIndice := 2 //--- E2_FILIAL+E2_NATUREZ+E2_NOMFOR+E2_PREFIXO+E2_NUM+E2_PARCELA+E2_TIPO+E2_FORNECE

Return nIndice
