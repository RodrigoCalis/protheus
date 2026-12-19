#Include 'Protheus.ch'
#Include 'TopConn.ch'

/*/{Protheus.doc} MT241SD3
Ponto de Entrada executado logo após a gravação dos movimentos internos (SD3), na inclusão e tem como finalidade a atualização de algum arquivo ou campo.
@type function
@version 12.1.2410
@author Cristiano Pedroni
@since 06/08/2025
@return Nil
/*/

User Function MT241SD3()

	Local lAbastFrotas := FWIsInCallStack("MNTA655") // Valida se chamada do movimento interno foi Abastecimento Posto Interno (Gestão de Frotas).

	// Funcao para atualizar Conta Contábil do movimento interno (requisição) gerado a partir do Gestão de Frotas.
	If ExistBlock("ECOEST01",.F.,.T.) .and. lAbastFrotas
	    	lRet	:= ExecBlock("ECOEST01",.F.,.F.)
	Endif

Return(Nil)
