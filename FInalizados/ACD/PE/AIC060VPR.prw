#Include "apvt100.ch"
#Include "Protheus.ch"
#Include "Topconn.ch"

/*


*/

User Function AIC060VPR()

// Declaração de variaveis.
Local lRet     := .T.
Local cProduto := Alltrim(PARAMIXB[3,1])
Local TpValid  := Alltrim(SuperGetMv("MV_ZZTPVLD", ," "))
Local cTpProd  := Alltrim(Posicione("SB1", 1, xFilial("SB1")+cProduto, "B1_TIPO"))
Local cEndPro  := Alltrim(Posicione("SB1", 1, xFilial("SB1")+cProduto, "B1_ZZENDER"))

// Validação de o tipo do produto em questão deverá ser exibido os endereços padrão.
If cTpProd $ TpValid
    If !Empty(Alltrim(cEndPro))
        VTAlert("Endereço padrão " + cEndPro, "Atencao", .T., 5000, 2)
    Endif
Endif
	
Return(lRet)
