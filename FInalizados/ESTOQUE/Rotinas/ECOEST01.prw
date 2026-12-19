#Include 'Protheus.ch'
#Include 'TopConn.ch'

/*/{Protheus.doc} ECOEST01
Função para atualização da Conta Contábil do movimento interno gerado a partir da rotina MNTA655 (Abastecimento Posto Interno - Gestão de Frotas).
@type function
@version 12.1.2410
@author Cristiano Pedroni
@since 06/08/2025
@return Nil
/*/

User Function ECOEST01()

	Local aArea          := lj7GetArea({"SD3"})
	Local cContaContabil := GetNewPar("ZZ_INTAB11","5201001004")  // Informar a conta contabil para gravacao do Movimento Interno - Gestao de Frotas.
	Local cUserFrotas    := GetNewPar("ZZ_INTAB09","user.frotas") // Informar o usuario para integracao Abastecimento.
	Local nRecnoSD3      := SD3->(Recno())

	If nRecnoSD3 > 0
		dbSelectArea("SD3")
		SD3->(dbGoTo(nRecnoSD3))
		Reclock("SD3",.F.)
		SD3->D3_CONTA := cContaContabil
		If Empty(SD3->D3_USUARIO)
			SD3->D3_USUARIO := cUserFrotas
		EndIf
		SD3->(MsUnlock())
	EndIf

	Lj7RestArea(aArea)

Return(Nil)
