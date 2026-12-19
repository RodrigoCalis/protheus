#include "totvs.ch"
#include "topconn.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} MS520DEL
Ponto de Entrada executado após a exclusão do Documento de Saída
(MATA521). Realiza a transferência reversa da totalidade dos itens
(TES com F4_ESTOQUE = 'S') do produto destino (D2_COD / D2_LOCAL)
de volta para o produto origem (BM_ZZPROD / BM_ZZLOCAL).

@type user function
@author Cristiano Pedroni
@since 17/12/2026
@version 1.0
@return Nil
@see custom.estoque.EstoqueExecAuto, custom.utilitarios.ClassUtilitarios
/*/
//-------------------------------------------------------------------
User Function MS520DEL()
	Local aArea      := lj7GetArea({"SF2", "SD2", "SB1", "SBM", "SF4"}) as array
	Local lAtivaTrf  := SuperGetMV("ZZ_TRFPV", .F., .T.) as logical
	Local cAlias     := GetNextAlias() as character
	Local aTransf    := {} as array
	Local aProdSB2   := {} as array
	Local aRetTransf := {} as array
	Local cProdOri   := "" as character
	Local cLocOri    := "" as character
	Local cProdDes   := "" as character
	Local cLocDes    := "" as character
	Local cQuery     := "" as character
	Local cLog       := "" as character

	If !lAtivaTrf
		lj7RestArea(aArea)
		Return
	EndIf

	// Busca os itens da NF excluída (D_E_L_E_T_ = '*') cuja TES movimenta estoque
	cQuery := " SELECT SD2.D2_COD, SD2.D2_LOCAL, SD2.D2_PEDIDO, "
	cQuery += "        SBM.BM_ZZPROD, SBM.BM_ZZLOCAL, "
	cQuery += "        SUM(SD2.D2_QUANT) AS QTD_EST "
	cQuery += " FROM " + RetSqlName("SD2") + " SD2 "
	cQuery += " INNER JOIN " + RetSqlName("SF4") + " SF4 "
	cQuery += "    ON SF4.F4_FILIAL  = '" + xFilial("SF4") + "' "
	cQuery += "   AND SF4.F4_CODIGO  = SD2.D2_TES "
	cQuery += "   AND SF4.F4_ESTOQUE = 'S' "
	cQuery += "   AND SF4.D_E_L_E_T_ = ' ' "
	cQuery += " INNER JOIN " + RetSqlName("SB1") + " SB1 "
	cQuery += "    ON SB1.B1_FILIAL  = '" + xFilial("SB1") + "' "
	cQuery += "   AND SB1.B1_COD     = SD2.D2_COD "
	cQuery += "   AND SB1.D_E_L_E_T_ = ' ' "
	cQuery += " INNER JOIN " + RetSqlName("SBM") + " SBM "
	cQuery += "    ON SBM.BM_FILIAL  = '" + xFilial("SBM") + "' "
	cQuery += "   AND SBM.BM_GRUPO   = SB1.B1_GRUPO "
	cQuery += "   AND SBM.BM_ZZPROD <> ' ' "
	cQuery += "   AND SBM.D_E_L_E_T_ = ' ' "
	cQuery += " WHERE SD2.D2_FILIAL  = '" + SF2->F2_FILIAL + "' "
	cQuery += "   AND SD2.D2_DOC     = '" + SF2->F2_DOC + "' "
	cQuery += "   AND SD2.D2_SERIE   = '" + SF2->F2_SERIE + "' "
	cQuery += "   AND SD2.D2_CLIENTE = '" + SF2->F2_CLIENTE + "' "
	cQuery += "   AND SD2.D2_LOJA    = '" + SF2->F2_LOJA + "' "
	cQuery += "   AND SD2.D_E_L_E_T_ = '*' "
	cQuery += " GROUP BY SD2.D2_COD, SD2.D2_LOCAL, SD2.D2_PEDIDO, SBM.BM_ZZPROD, SBM.BM_ZZLOCAL "

	cQuery := ChangeQuery(cQuery)
	dbUseArea(.T., "TOPCONN", TcGenQry(,, cQuery), cAlias, .F., .T.)

	While !(cAlias)->(Eof())
		// No estorno: Origem = D2_COD/D2_LOCAL | Destino = BM_ZZPROD/BM_ZZLOCAL
		cProdOri := AllTrim((cAlias)->D2_COD)
		cLocOri  := AllTrim((cAlias)->D2_LOCAL)
		cProdDes := AllTrim((cAlias)->BM_ZZPROD)
		cLocDes  := AllTrim((cAlias)->BM_ZZLOCAL)

		If Empty(cLocDes)
			cLocDes := cLocOri
		EndIf

		If !Empty(cProdDes) .And. (cProdOri <> cProdDes .Or. cLocOri <> cLocDes)
			cLog := "Estorno transferencia automatica PV: " + AllTrim((cAlias)->D2_PEDIDO) + ;
				" / NF: " + AllTrim(SF2->F2_DOC) + "/" + AllTrim(SF2->F2_SERIE) + ;
				" realizada em " + DToC(Date()) + " as " + Left(Time(), 5) + ;
				", usuario " + AllTrim(cUserName)

			aAdd(aProdSB2, {cProdDes, cLocDes})
			aAdd(aTransf, { ;
				cProdOri, ;          // 1 - Produto Origem (D2_COD)
			cLocOri, ;           // 2 - Armazém Origem (D2_LOCAL)
			cProdDes, ;          // 3 - Produto Destino (BM_ZZPROD)
			cLocDes, ;           // 4 - Armazém Destino (BM_ZZLOCAL)
			"", ;                // 5 - Endereço Origem
			"", ;                // 6 - Endereço Destino
			(cAlias)->QTD_EST, ; // 7 - Quantidade Total da NF
			"", ;                // 8 - Lote
			CToD(""), ;          // 9 - Data Validade
			cLog ;               // 10 - Log (D3_ZZLOG)
			})
		EndIf

		(cAlias)->(DbSkip())
	EndDo

	(cAlias)->(DbCloseArea())

	If Len(aTransf) > 0
		If !IsBlind()
			FwMsgRun(, {|| ;
				aRetTransf := ExecEstTrf(aProdSB2, aTransf) ;
				}, "Estorno de Transferência", "Estornando saldo para o produto de origem...")
		Else
			aRetTransf := ExecEstTrf(aProdSB2, aTransf)
		EndIf

		If ValType(aRetTransf) == "A" .And. Len(aRetTransf) >= 2 .And. !aRetTransf[1]
			FwAlertError("NF excluída, porém houve falha ao retornar o saldo para o produto de origem:" + CRLF + aRetTransf[2], "Estorno de Transferência")
		EndIf
	EndIf

	lj7RestArea(aArea)
Return

//-------------------------------------------------------------------
/*/{Protheus.doc} ExecEstTrf
Cria SB2 pendente e executa o MATA261 de estorno dentro do FwMsgRun.

@type static function
@author Cristiano Pedroni
@since 17/12/2026
@version 1.0
@param aProdSB2, array, Lista de produtos/armazéns para garantir SB2
@param aTransf, array, Itens para transferência reversa via MATA261
@return array, Retorno do método EstoqueExecAuto:TransferirMATA261()
/*/
//-------------------------------------------------------------------
Static Function ExecEstTrf(aProdSB2, aTransf)
	Local aRetTransf := {}
	Local oUtils     := custom.utilitarios.ClassUtilitarios():New()
	Local oEstAuto   := custom.estoque.EstoqueExecAuto():New()

	oUtils:AtualizaSB2(aProdSB2)
	FreeObj(oUtils)

	aRetTransf := oEstAuto:TransferirMATA261(aTransf)
	FreeObj(oEstAuto)

Return aRetTransf
