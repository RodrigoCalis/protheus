#include 'totvs.ch'

/*/{Protheus.doc} NGALTSCP
Ponto de Entrada que possibilita incluir novos campos ou 
alterar o conteúdo de qualquer campo ao gerar uma Solicitação ao Almoxarifado

@author TOTVS IP
@since 26/11/2025
@version 1.0
@return array

@type function
/*/

User Function NGALTSCP()

	Local aArea    := GetArea()
	Local aAreaSB1 := SB1->(GetArea())
	Local aItens   := aClone( ParamIXB[1] )
	Local aCabec   := aClone( ParamIXB[2] )
	Local nPosProd := 0
	Local cProduto := ""
	Local cConta   := ""

	// Adiciona a conta contabil relacionada a operação da frota
	If ( nPosProd := aScan( aItens,{ |x| AllTrim( x[1] )== 'CP_PRODUTO' } ) ) > 0
		cProduto  := aItens[nPosProd,2]
		cConta    := Posicione("SB1",1,xFilial("SB1")+cProduto,"B1_ZZCTA2")
		If !Empty(cConta)
			aAdd(aItens,{"CP_CONTA",cConta,NIL})
		Endif
	Endif

	RestArea(aArea)
	RestArea(aAreaSB1)

Return {aItens,aCabec}
