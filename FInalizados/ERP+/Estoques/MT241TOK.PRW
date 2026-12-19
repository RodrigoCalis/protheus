#INCLUDE "protheus.ch"

User Function MT241TOK()
	Local lAbastFrotas := FWIsInCallStack("MNTA655") // Valida se realizado chamada da rotina MNTA655 (Abastecimento Posto Interno - Gestao de Frotas).
	Local cParModulos  := GetNewPar("ZZ_INTAB13","") // Informar os Modulos para não validar chamada do ponto de entrada.
	Local nPosNumOP    := aScan(aHeader, {|x| AllTrim(Upper(x[2])) == "D3_OP"})
	Local cRotina      := FunName()
	Local lMntng       := (cRotina == "RPC" .or. cRotina == "MNTNG")
	Local lRet         := .T.
	Local cOp          := ""
	Local nI           := 0

	If !(cModulo $ cParModulos) .and. !(lMntng)

		for nI := 1 to len(aCols)
			cOp := aCols[nI, nPosNumOP]
			if empty(cCC)
				if empty(cOp) // Os dois campos vazios nao podem.
					alert("Atencao," + CRLF + CRLF + 'Centro de Custo "D3_CC" sem conteudo e Numero da OP "D3_OP" do item ' + strZero(nI, 2) + ' nao informado.' + CRLF + 'Verifique!')
					lRet := .F.
					Exit
				endIf
			else
				if !Empty(cOp) .and. !(SUBSTR(cOp,7,2) $ 'OS') // Os dois campos preenchidos nao podem.
					alert("Atencao," + CRLF + CRLF + 'Centro de Custo "D3_CC" com conteudo e Numero da OP "D3_OP" do item ' + strZero(nI, 2) + ' tambem informado.' + CRLF + 'Verifique!')
					lRet := .F.
					Exit
				endIf
			endIf
		next nI

		// Ponto de entrada padrão do ERP+ da Totvs IP
		IF lRet .and. !(lAbastFrotas)
			// Validações Universais TOTVS IP
			If ExistBlock("TIPAC011",.F.,.T.)
				lRet := ExecBlock("TIPAC011",.F.,.T.,{})
			Endif
		Endif

		// Valida o retorno do ERP+ para o processo e validação da baixa de S.A. do ACD
		// pois temos uma rotina personaliada para este tratamento.
		IF !lRet .and. Alltrim(Funname()) = "ECOXSA"
			lProERPPlus := .F.
		Endif

	EndIf

Return(lRet)
