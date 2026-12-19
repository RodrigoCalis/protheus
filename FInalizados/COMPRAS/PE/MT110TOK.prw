#include "Totvs.ch"

/*/{Protheus.doc} MT110TOK
O ponto se encontra no final da função e deve ser utilizado para validações especificas
do usuario onde será controlada pelo retorno do ponto de entrada o qual se for .F. 
o processo será interrompido e se .T. será validado.
@author TOTVS IP
@since 11/09/2025
@version 1.0
@return lRet

@type function
/*/

User Function MT110TOK()

	Local lRet := .T.

	// Trata a regra de negocio por armazem apenas as filiais 0101,0102,0103,0201,0202,0401
	If FWCodFil() $ "0101|0102|0103|0201|0202|0401"
		lRet := VldArmazem()
	Endif

Return(lRet)

// Função para validar os armazens disponivels para inclusão de solicitação de compras 
Static Function VldArmazem()

	Local cItemSC   := ""
    Local cArmazem  := ""
    Local cArmAlmox := Alltrim(SuperGetMV("ZZ_ARMALMOX",.F.,"")) 
    Local aGrupos   := UsrRetGrp(,RetCodUsr())
	Local cGrpAlmox := Alltrim(SuperGetMV("ZZ_GRUPALM",.F.,""))
	Local lGrpAlmox := aScan(aGrupos,{|x|x == cGrpAlmox}) > 0
	Local nX
    Local lRet := .T.

	// Valida se o usuario tem permissão para incluir a solicitação de compra no armazem em questão
    For nX:=1 to len(Acols)
		If !GdDeleted(nX)
            cItemSC  := GdFieldGet("C1_ITEM",nX)
			cArmazem := GdFieldGet("C1_LOCAL",nX)
			If cArmazem $ cArmAlmox .and. !lGrpAlmox
				MsgAlert("Você não tem permissão para incluir solicitação no armazem "+cArmazem+" para o item "+cItemSC)
				lRet := .F.
				Exit
			Endif
		Endif
	Next nX

Return(lRet)


