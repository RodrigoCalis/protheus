#Include "Totvs.ch"
#DeFine Enter Chr(13) + Chr(10)
//-------------------------------------------------------------------
/*/{Protheus.doc} TM200PRC
Descricao:	Ponto de Entrada na Finalização da Gravação do Lote  

@author Hermiro Júnior
@since 20/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TM200PRC( )

	Local aAreaDE5		as Array
	Local aAreaDTC 		as Array

	Local oSay 			as Object
	Local lRet 			as Logical

	Private cFilLote 	as Character
	Private cNumLote	as Character
	Private lAltera 	as Logical
	Private aAltera 	as Array
	Private aAutDF0		as Array
	Private aAutDF1		as Array
	Private aAutDF2		as Array
	Private nRecDTC 	as Numeric
	Private ALTERA	 	as Logical

	Default ParamIXB 	:= {}

	aAreaDE5	:= DE5->(  FwGetArea() )
	aAreaDTC	:= DTC->(  FwGetArea() )
	oSay 		:= Nil
	lRet 		:= .T.
	lAltera 	:= .F.
	aAutDF0		:= {}
	aAutDF1		:= {}
	aAutDF2		:= {}
	aAltera 	:= {}
	nRecDTC		:= 0


	If !Empty(ParamIXB)
		cFilLote	:= ParamIXB[1]
		cNumLote	:= ParamIXB[2]
	EndIf

	//-> Verifica se está vindo da rotina de EDI Automatico
	If AllTrim( FunName() ) == "TMSAE75" .Or. FWIsInCallStack("TMSAE75")
		//-> Funcao que realiza a compatibilização dos dados para a Geração do Agendamento
		FwMsgRun( Nil, {|oSay| fRunProcess( oSay, @lRet )}, "Processando", "Realizando a busca de dados para o Agendamento...")

		If lRet
			FwMsgRun( Nil, {|oSay| fRunAgenda( oSay )}, "Processando", "Criando o Agendamento Automático para a NF...")
		EndIf

	EndIf

	//-> Retorna os Posicionamentos das Tabelas
	FwRestArea(aAreaDE5)
	FwRestArea(aAreaDTC)

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fRunAgenda
Descricao: Realiza a Inclusão do Agendamento Automatico PFB 

@author Hermiro Júnior
@since 23/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fRunAgenda( oSay )

	Local nX 		as Numeric
	Local nY 		as Numeric


	//-> Analisando se há Alteração
	//-> Se houver, realiza a deleção para a nova inclusão
	If lAltera
		If !Empty( aAltera )
			For nX := 1 to Len( aAltera )
				Begin Transaction

					dbSelectArea("DF1")
					DF1->( dbGoTo( aAltera[nX] ) )

					//-> Posiciona e Deleta a DF0
					dbSelectArea("DF0")
					DF0->( dbSetOrder(1) )
					MsSeek( xFilial("DF0") + DF1->DF1_NUMAGE )
					RecLock("DF0", .F.)
					dbDelete()
					DF0->( MsUnlock() )

					//-> Posiciona e Deleta a DF2
					dbSelectArea("DF2")
					DF2->( dbSetOrder(1) )
					MsSeek( xFilial("DF2") + DF1->DF1_NUMAGE )
					RecLock("DF2", .F.)
					dbDelete()
					DF2->( MsUnlock() )

					//-> Posiciona e Deleta a DF1
					dbSelectArea("DF1")
					RecLock("DF1", .F.)
					dbDelete()
					DF1->( MsUnlock() )

				End Transaction

			Next nX
		EndIf
	EndIf


	Begin Transaction
		//-> Realiza a Inclusão do Agendamento - DF0
		RecLock("DF0", .T.)
		For nX := 1 to Len( aAutDF0 )
			cCampo 	:= "DF0->"+aAutDF0[nX][1]
			Replace &(cCampo)	With 	aAutDF0[nX][2]
		Next nX
		DF0->( MsUnlock() )

		//-> Realiza a Inclusão do Agendamento - DF1
		RecLock("DF1", .T.)
		For nX := 1 to Len( aAutDF1 )
			For nY := 1 to Len( aAutDF1[nX] )
				cCampo 	:= "DF1->"+aAutDF1[nX][nY][1]
				Replace &(cCampo)	With 	aAutDF1[nX][nY][2]
			Next nY
		Next nX
		DF1->( MsUnlock() )

		//-> Realiza a Inclusão do Agendamento - DF2
		RecLock("DF2", .T.)
		For nX := 1 to Len( aAutDF2 )
			For nY := 1 to Len( aAutDF2[nX] )
				cCampo 	:= "DF2->"+aAutDF2[nX][nY][1]
				Replace &(cCampo)	With 	aAutDF2[nX][nY][2]
			Next nY
		Next nX
		DF2->( MsUnlock() )

	End Transaction

	ALTERA := .T.

	//-> Realiza a Confirmação do Agendamento
	TMSF05Mnt( "DF0", DF0->(Recno()), 6, .F. )

	//-> Cria a Amarração do Agendamento a Coleta
	dbSelectArea("DTC")
	DTC->( dbGoTo( nRecDTC ))

	RecLock("DTC", .F.)

	Replace DTC->DTC_FILCFS With DF1->DF1_FILDOC
	Replace DTC->DTC_NUMSOL With DF1->DF1_DOC

	DTC->( MsUnlock() )

Return
//-------------------------------------------------------------------
/*/{Protheus.doc} fRunProcess
Descricao: 	Funcao de obtenção dos dados para a geração do Agendamento
			automatico PFB

@author Hermiro Júnior
@since 26/05/2025
@version 1.0
/*/
//-------------------------------------------------------------------
Static Function fRunProcess( oSay, lRet  )

	Local cQuery 		as Character
	Local cAlias		as Character
	Local cTpOper		as Character

	Local cNFeID 		as Character
	Local cCGCRem 		as Character
	Local cCGCDes 		as Character
	Local cCliRem		as Character
	Local cLJRem 		as Character
	Local cCliDes		as Character
	Local cLJDes		as Character
	Local cFilOri 		as Character
	Local cCodItem 		as Character
	Local cNrAgenda 	as Character

	Local aAux 			as Array

	cQuery 		:= ""
	cAlias 		:= ""
	cNFeID		:= ""
	cCGCRem		:= ""
	cCGCDes		:= ""
	cCLiRem 	:= ""
	cLJRem 		:= ""
	cCliDes		:= ""
	cLJDes		:= ""
	cFilOri 	:= ""
	cCodItem	:= StrZero( 0, TamSX3("DF1_ITEAGE")[1] )
	aAux 		:= {}

	cNrAgenda	:= GetSxeNum("DF0","DF0_NUMAGE")
	ConfirmSX8()

	//-> Busca dados das NFs na DTC pelo Numero do Lote
	cQuery := "SELECT 								"+Enter
	cQuery += "		DTC_FILORI, 					"+Enter
	cQuery += "		DTC_LOTNFC, 					"+Enter
	cQuery += "		DTC_NUMNFC, 					"+Enter
	cQuery += "		DTC_SERNFC, 					"+Enter
	cQuery += "		DTC_EMINFC,  					"+Enter
	cQuery += "		DTC_CDRORI,  					"+Enter
	cQuery += "		DTC_CDRDES,  					"+Enter
	cQuery += "		DTC_NFEID,						"+Enter
	cQuery += "		DTC.R_E_C_N_O_ DTCRECNO 		"+Enter
	cQuery += "FROM " + RetSqlName("DTC") + " DTC 	"+Enter
	cQuery += "WHERE 								"+Enter
	cQuery += "	 DTC_FILORI = '" + cFilLote + "' AND"+Enter
	cQuery += "	 DTC_LOTNFC = '" + cNumLote + "' AND"+Enter
	cQuery += "	 DTC.D_E_L_E_T_ = ''				"+Enter

	cAlias := MpSysOpenQuery( cQuery )

	dbSelectArea(cAlias)

	While (cAlias)->( !Eof() )

		//-> Armazena o RECNO da DTC para ser Usado posteriormente
		nRecDTC		:= (cAlias)->DTCRECNO

		//-> Obtem o NFeID
		cNFeID	:= (cAlias)->DTC_NFEID
		cFilOri	:= (cAlias)->DTC_FILORI

		//-> Verifica se não há Agendamentos criados para Origem e Destino
		dbSelectArea("DE5")
		DE5->( dbSetOrder(5) )
		If MsSeek( xFilial("DE5") + cNFeID )
			While DE5->( !Eof() ) .And. AllTrim( cNFeID ) == AllTrim( DE5->DE5_NFEID )

				//-> Se não for gerado pela Rotina PFBTMS02 - Edi Ipiranga Não cria agendamento automatico
				// If DE5->DE5_XFLEDI != 'S'
				// 	dbSelectArea("DE5")
				// 	DE5->( dbSkip() )
				// 	Loop
				// EndIf

				cCGCRem	:= DE5->DE5_CGCREM
				cCGCDes	:= DE5->DE5_CGCDES

				//-> Busca o Codigo e Loja do Remetente na SA1
				dbSelectArea("SA1")
				SA1->( dbSetOrder(3) )
				If MsSeek( xFilial("SA1") + cCGCRem )

					cCLiRem := SA1->A1_COD
					cLJRem 	:= SA1->A1_LOJA

					//-> Busca o Codigo e Loja do Destinatario na SA1
					dbSelectArea("SA1")
					SA1->( dbSetOrder(3) )
					If MsSeek( xFilial("SA1") + cCGCDes )

						cCliDes := SA1->A1_COD
						cLJDes 	:= SA1->A1_LOJA

						//-> Busca agendamentos anteriores que ainda não foram processados e confirmados
						cQuery := "	SELECT 												"+Enter
						cQuery += "	 *, 												"+Enter
						cQuery += "	 DF1.R_E_C_N_O_ RECNODF1							"+Enter
						cQuery += "	FROM " + RetSqlName("DF1")+ " DF1					"+Enter
						cQuery += "	WHERE 												"+Enter
						cQuery += "		DF1_FILIAL = '" + xFilial("DF1") + "' AND 		"+Enter
						cQuery += "		DF1_FILORI = '" + cFilOri + "' AND 				"+Enter
						cQuery += "		DF1_CLIREM = '" + cCLiRem + "' AND 				"+Enter
						cQuery += "		DF1_LOJREM = '" + cLJRem + "' AND 				"+Enter
						cQuery += "		DF1_CLIDES = '" + cCliDes + "' AND 				"+Enter
						cQuery += "		DF1_LOJDES = '" + cLJDes + "' AND 				"+Enter
						cQuery += "		DF1_STACOL = '1' AND 							"+Enter
						cQuery += "		DF1_STAENT = '1' AND 							"+Enter
						cQuery += "		DF1.D_E_L_E_T_ = ''								"+Enter

						If Select( cTpOper ) > 0
							dbSelectArea(cTpOper)
							(cTpOper)->( dbCloseArea() )
						EndIf

						cTpOper := MpSysOpenQuery( cQuery )

						dbSelectArea(cTpOper)
						If (cTpOper)->( !Eof() )
							lAltera	:= .T.
							aAdd( aAltera, (cTpOper)->RECNODF1 )
						EndIf

						//-> Realiza a Criação dos itens do Agendamento
						cCodItem	:= Soma1( cCodItem )
						aAux 		:={}

						aAdd( aAux, { "DF1_FILIAL",	xFilial("DF1") 		} )
						aAdd( aAux, { "DF1_NUMAGE",	cNrAgenda			} )
						aAdd( aAux, { "DF1_ITEAGE",	cCodItem			} )
						aAdd( aAux, { "DF1_STACOL",	'1'					} )
						aAdd( aAux, { "DF1_STAENT",	'1'					} )
						aAdd( aAux, { "DF1_LOCCOL",	'1'					} )
						aAdd( aAux, { "DF1_FILORI",	DE5->DE5_FILORI		} )
						aAdd( aAux, { "DF1_CLIREM",	cCLiRem				} )
						aAdd( aAux, { "DF1_LOJREM",	cLJRem				} )
						aAdd( aAux, { "DF1_TIPTRA",	DE5->DE5_TIPTRA		} )
						aAdd( aAux, { "DF1_SELORI",	DE5->DE5_SELORI		} )
						aAdd( aAux, { "DF1_SERVIC",	DE5->DE5_SERVIC		} )
						aAdd( aAux, { "DF1_TIPFRE",	DE5->DE5_TIPFRE		} )
						aAdd( aAux, { "DF1_CLIDES",	cCliDes				} )
						aAdd( aAux, { "DF1_LOJDES",	cLJDes				} )
						aAdd( aAux, { "DF1_CDRORI",	(cAlias)->DTC_CDRORI} )
						aAdd( aAux, { "DF1_CDRDES",	(cAlias)->DTC_CDRDES} )
						aAdd( aAux, { "DF1_CLIDEV",	cCLiRem				} )
						aAdd( aAux, { "DF1_LOJDEV",	cLJRem				} )
						aAdd( aAux, { "DF1_QTDVOL",	DE5->DE5_QTDVOL		} )
						aAdd( aAux, { "DF1_PESO",	DE5->DE5_PESO		} )
						aAdd( aAux, { "DF1_PESOM3",	DE5->DE5_PESOM3 	} )
						aAdd( aAux, { "DF1_PESOM3",	DE5->DE5_PESOM3 	} )
						aAdd( aAux, { "DF1_VALMER",	DE5->DE5_VALOR		} )

						aAdd( aAutDF1, aAux )

						//-> Cria a DF2 com base nos Produtos da DE5
						aAux 	:= {}

						aAdd( aAux, { "DF2_FILIAL",	xFilial("DF2")		} )
						aAdd( aAux, { "DF2_NUMAGE",	cNrAgenda			} )
						aAdd( aAux, { "DF2_ITEAGE",	cCodItem			} )
						aAdd( aAux, { "DF2_CODPRO",	DE5->DE5_CODPRO		} )
						aAdd( aAux, { "DF2_CODEMB",	DE5->DE5_CODEMB		} )
						aAdd( aAux, { "DF2_QTDVOL",	DE5->DE5_QTDVOL 	} )
						aAdd( aAux, { "DF2_QTDUNI",	0					} )
						aAdd( aAux, { "DF2_PESO",	DE5->DE5_PESO		} )
						aAdd( aAux, { "DF2_PESOM3",	DE5->DE5_PESOM3 	} )
						aAdd( aAux, { "DF2_VALMER",	DE5->DE5_VALOR		} )
						aAdd( aAux, { "DF2_BASSEG",	0					} )
						aAdd( aAux, { "DF2_METRO3",	DE5->DE5_METRO3 	} )

						aAdd( aAutDF2, aAux )

					Else
						FwAlertError("CNPJ do Destinatario não encontrado no Cadastro de Clientes ( SA1 )" + Enter + "CNPJ: " + cCGCRem , "TM200PRC - ERRO")
						lRet 	:= .F.
						Exit
					EndIf
				Else
					FwAlertError("CNPJ do Remetente não encontrado no Cadastro de Clientes ( SA1 )" + Enter + "CNPJ: " + cCGCRem , "TM200PRC - ERRO")
					lRet 	:= .F.
					Exit
				EndIf

				dbSelectArea("DE5")
				DE5->( dbSkip() )
			End

			//-> Cria a DF0 - Cabeçalho do Agendamento
			dbSelectArea("DUE")
			DUE->( dbSetOrder(5) )
			MsSeek( xFilial("DUE") + cCGCRem )

			aAdd( aAutDF0, { "DF0_FILIAL", xFilial("DF0")						} )
			aAdd( aAutDF0, { "DF0_NUMAGE", cNrAgenda							} )
			aAdd( aAutDF0, { "DF0_CODSOL", DUE->DUE_CODSOL						} )
			aAdd( aAutDF0, { "DF0_DATCAD", Date()								} )
			aAdd( aAutDF0, { "DF0_STATUS", '1'									} )
			aAdd( aAutDF0, { "DF0_QTDITE", Len( aAutDF1 )						} )
			aAdd( aAutDF0, { "DF0_TIPDIS", '1'									} )
			aAdd( aAutDF0, { "DF0_INIDIS", '1'									} )
			aAdd( aAutDF0, { "DF0_DISTIV", '2'									} )
			aAdd( aAutDF0, { "DF0_STATUS", StrZero( 2, TamSX3("DF1_STACOL")[1] )} )

		Else
			FwAlertError("NFEID não encontrado na tabela DE5" + Enter + "Não será possível gerar agendamento automático!", "TM200PRC - ERRO")
			lRet 	:= .F.
			Exit
		EndIf

		(cAlias)->( dbSkip() )
	End

Return
