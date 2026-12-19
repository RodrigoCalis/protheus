#INCLUDE 'Protheus.ch'
#INCLUDE 'TopConn.ch'

/*/{Protheus.doc} ETIQPROD
Funcao para imprimir Etiqueta de Identificacao da producao e recebimento.
@type function
@author Cristiano Pedroni
@since 15/01/2025
@version 1.0
@return 
/*/

User Function ETIQPROD(cProduto,nQuant,cLote,dValidade)

	Local aArea        := lj7GetArea({"SB1", "SC2", "SD3", "SH6"})
	Local oCadastro    := ClassCadastros():New()
	Local cParTurnoA   := GetNewPar("ZZ_ETIQP01","06:01|15:00")
	Local cParTurnoB   := GetNewPar("ZZ_ETIQP02","15:01|22:00")
	Local cParTurnoC   := GetNewPar("ZZ_ETIQP03","22:01|06:00")
	Local cSite        := GetNewPar("ZZ_ETIQP04","www.ecoprimospolimeros.com.br")
	Local cSep         := GetNewPar("ZZ_ACDSEP",";")
	Local dDataEmissao := DTOC(dDataBase)
	Local cSequencia   := ""
	Local cHoraEmissao := Time()
	Local cFil         := FWCodFil()
	Local aEmpresa     := {}
	Local lReimpressao := FWIsInCallStack("U_RETIQPROD")
	Local lProducao    := FWIsInCallStack("MATA681")
	Local cEmpresa     := ""
	Local cCnpj        := ""
	Local cEtiq        := ""
	Local cEtiqueta    := ""
	Local cDescricao   := ""
	Local cTurno       := ""
	Local cRastro      := ""
	Local cDensidade   := ""
	Local cViscosidade := ""
	Local cMfr         := ""
	Local cResTracao   := ""
	Local cResImpacto  := ""
	Local cUmidade     := ""
	Local cTurnoAIni   := SUBSTR(cParTurnoA,1,5) // Pega o inicio do horario do turno A
	Local cTurnoAFim   := SUBSTR(cParTurnoA,7,5) // Pega o fim do horario do turno A
	Local cTurnoBIni   := SUBSTR(cParTurnoB,1,5) // Pega o inicio do horario do turno B
	Local cTurnoBFim   := SUBSTR(cParTurnoB,7,5) // Pega o fim do horario do turno B
	Local cTurnoCIni   := SUBSTR(cParTurnoC,1,5) // Pega o inicio do horario do turno C
	Local cTurnoCFim   := SUBSTR(cParTurnoC,7,5) // Pega o fim do horario do turno C
	Local cTime        := ""
	Local cTimeIni     := "" // Acrecentado hora inicio do apontamento - 05/08/2026 - Rodrigo Calis
	Local sConteudo

	Default cProduto   := ""
	Default cLote      := ""
	Default dValidade  := ""
	Default nQuant     := 0

	If lReimpressao .or. lProducao
		cTime := SH6->H6_HORAFIN
		cTimeIni := SH6->H6_HORAINI
		cSequencia :=  SD3->D3_NUMSEQ
	Else
		cTime := SUBSTR(Time(),1,5)
		cTimeIni := SUBSTR(Time(),1,5)
		cSequencia :=  SD3->D3_NUMSEQ
	EndIf

	aEmpresa   := oCadastro:GetEmpresa(cFil)
	cEmpresa   := Alltrim(aEmpresa[2])                                      // Nome Comercial da Empresa
	cCnpj      := "CNPJ: " + Transform(aEmpresa[8],"@R 99.999.999/9999-99") // CNPJ da Empresa

	cDescricao := POSICIONE("SB1",1,xFilial("SB1") + cProduto,"B1_DESC")
	cRastro    := SB1->B1_RASTRO

	If cRastro == "L"
		cEtiq  := Alltrim(cProduto) + cSep + Alltrim(cLote) + cSep + Alltrim(cValToChar(nQuant))
	Else
		cEtiq  := Alltrim(cProduto) + cSep + Alltrim(cValToChar(nQuant))
	EndIf

	If (cTime >= cTurnoAIni) .and. (cTime <= cTurnoAFim)
		cTurno := "1"
	Elseif (cTime >= cTurnoBIni) .and. (cTime <= cTurnoBFim)
		cTurno := "2"
	Elseif (cTime >= cTurnoCIni) .and. (cTime <= cTurnoCFim)
		cTurno := "3"
	Endif

	If lReimpressao
		 CB5SetImp(U_SELIMP())
	Endif

	MSCBBEGIN(1,6)

	// Bordas da Etiqueta
	cEtiqueta := "^XA" + CRLF
	cEtiqueta += "^FO26,21^GB748,129,4^FS" + CRLF
	cEtiqueta += "^FO26,145^GB748,162,4^FS" + CRLF
	cEtiqueta += "^FO26,304^GB748,171,4^FS" + CRLF
	cEtiqueta += "^FO26,472^GB748,260,4^FS" + CRLF
	cEtiqueta += "^FO26,727^GB748,454,4^FS" + CRLF

	// Dados da Empresa
	cEtiqueta += "^FT242,70^A0N,28,28^FH\^CI28^FD" + cEmpresa + "^FS^CI27" + CRLF
	cEtiqueta += "^FT242,116^A0N,28,28^FH\^CI28^FD" + cCnpj + "^FS^CI27" + CRLF

	// Produto
	cEtiqueta += "^FT54,206^A0N,28,28^FH\^CI28^FDProduto: ^FS^CI27" + CRLF
	cEtiqueta += "^FT216,206^A0N,28,28^FH\^CI28^FD" + cProduto + "^FS^CI27" + CRLF

	// Descrição do Produto
	cEtiqueta += "^FT54,268^A0N,28,28^FH\^CI28^FDDescricao:^FS^CI27" + CRLF
	cEtiqueta += "^FT216,268^A0N,28,28^FH\^CI28^FD" + cDescricao + "^FS^CI27" + CRLF

	// Turno
	cEtiqueta += "^FT54,365^A0N,28,28^FH\^CI28^FDTurno:^FS^CI27" + CRLF
	cEtiqueta += "^FT209,371^A0N,28,28^FH\^CI28^FD" + cTurno + " HI: " + cTimeIni" HF: " + cTime + "^FS^CI27" + CRLF

	// Data
	cEtiqueta += "^FT54,427^A0N,28,28^FH\^CI28^FDData:^FS^CI27" + CRLF
	cEtiqueta += "^FT209,427^A0N,28,30^FH\^CI28^FD" + dDataEmissao + "^FS^CI27" + CRLF

	// Peso
	cEtiqueta += "^FT416,365^A0N,28,28^FH\^CI28^FDPeso:^FS^CI27" + CRLF
	cEtiqueta += "^FT526,365^A0N,28,28^FH\^CI28^FD" + cValToChar(nQuant) + "^FS^CI27" + CRLF

	// Lote
	cEtiqueta += "^FT416,427^A0N,28,28^FH\^CI28^FDLote:^FS^CI27" + CRLF
	cEtiqueta += "^FT526,427^A0N,28,28^FH\^CI28^FD" + cLote + "^FS^CI27" + CRLF

	// Sequencia
	cEtiqueta += "^FT54,520^A0N,28,28^FH\^CI28^FDData:^FS^CI27" + CRLF
	cEtiqueta += "^FT526,427^A0N,28,30^FH\^CI28^FD" + cSequencia + "^FS^CI27" + CRLF

	// Densidade (qualidade)
	cEtiqueta += "^FT54,544^A0N,28,28^FH\^CI28^FDDensidade:^FS^CI27" + CRLF
	cEtiqueta += "^FT526,365^A0N,28,28^FH\^CI28^FD" + cDensidade + "^FS^CI27" + CRLF

	// Viscosidade (qualidade)
	cEtiqueta += "^FT54,614^A0N,28,28^FH\^CI28^FDViscosidade:^FS^CI27" + CRLF
	cEtiqueta += "^FT216,614^A0N,28,28^FH\^CI28^FD" + cViscosidade + "^FS^CI27" + CRLF

	// MFR (qualidade)
	cEtiqueta += "^FT54,680^A0N,28,28^FH\^CI28^FDMFR:^FS^CI27" + CRLF
	cEtiqueta += "^FT216,680^A0N,28,28^FH\^CI28^FD" + cMfr + "^FS^CI27" + CRLF

	// Resistência Tração (qualidade)
	cEtiqueta += "^FT416,544^A0N,28,28^FH\^CI28^FDResist. Tracao:^FS^CI27" + CRLF
	cEtiqueta += "^FT678,544^A0N,28,30^FH\^CI28^FD" + cResTracao + "^FS^CI27" + CRLF

	// Resistência Impacto (qualidade)
	cEtiqueta += "^FT416,614^A0N,28,30^FH\^CI28^FDResist. Impacto:^FS^CI27" + CRLF
	cEtiqueta += "^FT678,614^A0N,28,30^FH\^CI28^FD" + cResImpacto + "^FS^CI27" + CRLF

	// Umidade (qualidade)
	cEtiqueta += "^FT416,680^A0N,28,30^FH\^CI28^FDUmidade:^FS^CI27" + CRLF
	cEtiqueta += "^FT678,680^A0N,28,28^FH\^CI28^FD" + cUmidade + "^FS^CI27" + CRLF

	// Site empresa
	cEtiqueta += "^FT200,1157^A0N,28,30^FH\^CI28^FD" + cSite + "^FS^CI27" + CRLF

	// QR Code
	cEtiqueta += "^FT293,1195^BQN,2,9" + CRLF
	cEtiqueta += "^FH\^FDLA," + cEtiq + "^FS" + CRLF

	cEtiqueta += "^XZ" + CRLF

	memoWrite("\etiqueta\etiqueta_producao_"+DTOS(DDATABASE)+"_"+cHoraEmissao+"_"+".txt" ,cEtiqueta)

	MSCBWRITE(cEtiqueta)
	MSCBInfoEti("Produto","100X150")

	If lReimpressao
		cEtiqueta := MSCBEND()
	Else
		sConteudo := MSCBEND()
	EndIf

	FreeObj(oCadastro)
	lj7RestArea(aArea)

Return Nil



