#INCLUDE 'Protheus.ch'
#INCLUDE 'TopConn.ch'

/*/{Protheus.doc} RETIQPROD
Funcao para Reimpressao da Etiqueta de Identificacao da producao e recebimento.
@type function
@author Cristiano Pedroni
@since 04/05/2024
@version 1.0
@return lRet
/*/

User Function RETIQPROD()

	Local aArea     := lj7GetArea({"SC2", "SD3", "SH6"})
	Local cTitulo   := "Impressão Etiqueta"
	Local cProduto  := SH6->H6_PRODUTO
	Local nQuant    := SH6->H6_QTDPROD
	Local cLote     := SH6->H6_LOTECTL
	Local dValidade := SH6->H6_DTVALID
	Local lRet      := .T.

	If MsgYesNo("Deseja fazer a Reimpressão da Etiqueta de Identificação do Produto ?",cTitulo)
		U_ETIQPROD(cProduto,nQuant,cLote,dValidade)
	Else
		lRet := .F.
	EndIf

	lj7RestArea(aArea)

Return(lRet)
