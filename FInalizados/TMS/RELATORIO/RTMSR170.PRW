#Include "Totvs.ch"

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Programa  ³ TMSR170  ³ Autor ³ Eduardo de Souza      ³ Data ³ 08/05/06 ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡…o ³ Relacao dos documentos emitidos                            ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Uso       ³ SIGATMS                                                    ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/
User Function RTMSR170()

	Local oReport

	//-- Interface de impressao
	oReport := ReportDef()
	oReport:PrintDialog()

Return

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Programa  ³ReportDef ³ Autor ³ Eduardo de Souza      ³ Data ³ 08/05/06 ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡…o ³A funcao estatica ReportDef devera ser criada para todos os ³±±
±±³          ³relatorios que poderao ser agendados pelo usuario.          ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Uso       ³ TMSR170                                                    ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/
Static Function ReportDef()

	Local oReport
	Local oFilOri
	Local oTotal
	Local oTotaliz
	Local cAliasQry := GetNextAlias()
	Local aOrdem    := {}
	Local aAreaSM0  := SM0->(GetArea())

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Criacao do componente de impressao                                      ³
	//³                                                                        ³
	//³TReport():New                                                           ³
	//³ExpC1 : Nome do relatorio                                               ³
	//³ExpC2 : Titulo                                                          ³
	//³ExpC3 : Pergunte                                                        ³
	//³ExpB4 : Bloco de codigo que sera executado na confirmacao da impressao  ³
	//³ExpC5 : Descricao                                                       ³
	//³                                                                        ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	oReport:= TReport():New("TMSR170","Documentos emitidos","TMR170", {|oReport| ReportPrint(oReport,cAliasQry)},"Este relatório irá imprimir a relação dos documentos emitidos.") // "Documentos emitidos" ### "Este relatório irá imprimir a relação dos documentos emitidos."
	oReport:SetLandscape()
	oReport:SetTotalInLine(.F.)
	Pergunte(oReport:uParam,.F.)
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Criacao da secao utilizada pelo relatorio                               ³
	//³                                                                        ³
	//³TRSection():New                                                         ³
	//³ExpO1 : Objeto TReport que a secao pertence                             ³
	//³ExpC2 : Descricao da seçao                                              ³
	//³ExpA3 : Array com as tabelas utilizadas pela secao. A primeira tabela   ³
	//³        sera considerada como principal para a seção.                   ³
	//³ExpA4 : Array com as Ordens do relatório                                ³
	//³ExpL5 : Carrega campos do SX3 como celulas                              ³
	//³        Default : False                                                 ³
	//³ExpL6 : Carrega ordens do Sindex                                        ³
	//³        Default : False                                                 ³
	//³                                                                        ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Criacao da celulas da secao do relatorio                                ³
	//³                                                                        ³
	//³TRCell():New                                                            ³
	//³ExpO1 : Objeto TSection que a secao pertence                            ³
	//³ExpC2 : Nome da celula do relatório. O SX3 será consultado              ³
	//³ExpC3 : Nome da tabela de referencia da celula                          ³
	//³ExpC4 : Titulo da celula                                                ³
	//³        Default : X3Titulo()                                            ³
	//³ExpC5 : Picture                                                         ³
	//³        Default : X3_PICTURE                                            ³
	//³ExpC6 : Tamanho                                                         ³
	//³        Default : X3_TAMANHO                                            ³
	//³ExpL7 : Informe se o tamanho esta em pixel                              ³
	//³        Default : False                                                 ³
	//³ExpB8 : Bloco de código para impressao.                                 ³
	//³        Default : ExpC2                                                 ³
	//³                                                                        ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	Aadd( aOrdem, 'Filial + Documento + Serie' ) // 'Filial + Documento + Serie'
	Aadd( aOrdem, 'Filial + Emissão + Documento + Serie' ) // 'Filial + Emissão + Documento + Serie'

	oFilOri := TRSection():New(oReport,"Filial",{"DT6"},aOrdem,/*Campos do SX3*/,/*Campos do SIX*/) // "Filial"
	oFilOri:SetTotalInLine(.F.)
	TRCell():New(oFilOri,"DT6_FILDOC","DT6",'Filial Origem',/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // 'Filial Origem'
	TRCell():New(oFilOri,"DES.FILIAL",""   ,'Descrição',""        ,15         ,          , {|| Posicione("SM0",1,cEmpAnt+(cAliasQry)->DT6_FILDOC,"M0_FILIAL") }) // 'Descrição'

	oSection := TRSection():New(oFilOri,"Documento",{"DT6","SA1"},/*{Array com as ordens do relatório}*/,/*Campos do SX3*/,/*Campos do SIX*/) // "Documento"
	oSection:SetTotalInLine(.F.)
	TRCell():New(oSection,"DT6_DATEMI","DT6","Emissão",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
	TRCell():New(oSection,"DT6_DOC"   ,"DT6","Documento",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // "Documento"
	TRCell():New(oSection,SerieNfId("DT6",3,"DT6_SERIE"),"DT6",'Serie',/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // 'Serie'
	TRCell():New(oSection,"DT6_DOCTMS","DT6","Tipo",/*Picture*/,/*Tamanho*/,/*lPixel*/,{|| TMSValField(cAliasQry+'->DT6_DOCTMS',.F.) }) // Tipo
	TRCell():New(oSection,"DT6_FILDES","DT6",'Fil.Dest.',/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // 'Fil.Dest.'
	TRCell():New(oSection,"DT6_TIPTRA","DT6","Transporte",/*Picture*/,/*Tamanho*/,/*lPixel*/,{|| TMSValField(cAliasQry+'->DT6_TIPTRA',.F.) }) // Transporte
	TRCell():New(oSection,"DT6_TIPFRE","DT6",'Frete',/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // Frete
	TRCell():New(oSection,"A1_NREDUZ" ,"SA1",'Devedor',/*Picture*/,25/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // 'Devedor'
	TRCell():New(oSection,"DT6_PESO"  ,"DT6",/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
	TRCell():New(oSection,"DT6_PESOM3","DT6",/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
	TRCell():New(oSection,"DT6_PESCOB","DT6",/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
	TRCell():New(oSection,"DT6_VOLORI","DT6","Volume"/*Titulo*/,/*Picture*/,08/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
	TRCell():New(oSection,"DT6_VALTOT","DT6",/*Titulo*/,/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/)
	TRCell():New(oSection,"DT6_PESCOB","DT6","Frete/Cobrado",/*Picture*/,/*Tamanho*/,/*lPixel*/,{|| Iif((cAliasQry)->DT6_PESCOB>0,((cAliasQry)->DT6_VALTOT/(cAliasQry)->DT6_PESCOB)*1000,0)}) // "Frete/Cobrado"
	TRCell():New(oSection,"DT6_XCDMOT","DT6","Motorista",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) //-> Codigo do Motorista
	TRCell():New(oSection,"DT6_XNMMOT","DT6","Nome Motorista",/*Picture*/,20/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) //-> Codigo do Motorista
	TRCell():New(oSection,"VEIPLACA","VEI","Veiculo",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) //-> Codigo do Motorista
	TRCell():New(oSection,"RB1PLACA","RB1","Plac.Reb.1",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) //-> Codigo do Motorista
	TRCell():New(oSection,"RB2PLACA","RB2","Plac.Reb.2",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) //-> Codigo do Motorista
	TRCell():New(oSection,"RB3PLACA","RB3","Plac.Reb.3",/*Picture*/,/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) //-> Codigo do Motorista




	//-- Totalizador Pago Remetente
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_1" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_1"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_1","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_1","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_1","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_1","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pago Destinatario
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_2" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_2"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_2","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_2","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_2","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_2","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pago Consignatario
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_3" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_3"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_3","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_3","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_3","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_3","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pago Despachante
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_4" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_4"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_4","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_4","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_4","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_4","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(1,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pagar Remetente
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_5" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_5"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_5","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_5","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_5","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_5","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(1,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pagar Destinatario
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_6" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_6"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_6","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_6","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_6","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_6","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(2,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pagar Consignatario
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_7" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_7"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_7","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_7","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_7","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_7","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(3,Len(DT6->DT6_DEVFRE)) })

	//-- Totalizador Pagar Despachante
	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"COUNT_8" ,"COUNT",/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESO"  ),"PESO_8"  ,"SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESOM3"),"PESOM3_8","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_PESCOB"),"PESCOB_8","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VOLORI"),"QTDVOL_8","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	oTotaliz := TRFunction():New(oSection:Cell("DT6_VALTOT"),"VALTOT_8","SUM"  ,/*oBreak*/,/*cTitle*/,/*cPicture*/,/*uFormula*/,.F./*lEndSection*/,.F./*lEndReport*/,.F./*lEndPage*/)
	oTotaliz:SetCondition({ || (cAliasQry)->DT6_TIPFRE == StrZero(2,Len(DT6->DT6_TIPFRE)) .And. (cAliasQry)->DT6_DEVFRE == StrZero(4,Len(DT6->DT6_DEVFRE)) })

	//-- Secao Totalizadora
	oTotal := TRSection():New(oReport,"Total Geral",{},/*{Array com as ordens do relatório}*/,/*Campos do SX3*/,/*Campos do SIX*/) // "Total Geral"
	oTotal:SetHeaderSection()
	oTotal:SetPageBreak()
	TRCell():New(oTotal,"TEXTO"     ,"   ","Total Geral",/*cPicture*/          ,25         ,/*lPixel*/,/*{|| code-block de impressao }*/) // "Total Geral"
	TRCell():New(oTotal,"QTDE"      ,"   ","Quantidade" ,"@E 99,999,999,999.99",18         ,/*lPixel*/,/*{|| code-block de impressao }*/) // "Quantidade"
	TRCell():New(oTotal,"DT6_PESO"  ,"DT6","Peso Real","@E 99,999,999,999.99",18/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // "Peso Real"
	TRCell():New(oTotal,"DT6_PESOM3","DT6","Peso Cubado","@E 99,999,999,999.99",18/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // "Peso Cubado"
	TRCell():New(oTotal,"DT6_PESCOB","DT6","Peso Cobrado","@E 99,999,999,999.99",18/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // "Peso Cobrado"
	TRCell():New(oTotal,"QTDVOL"    ,"   ","Volumes","@E 99,999,999,999.99",18         ,/*lPixel*/,/*{|| code-block de impressao }*/) // "Volumes"
	TRCell():New(oTotal,"DT6_VALTOT","DT6","Valor Frete","@E 99,999,999,999.99",18/*Tamanho*/,/*lPixel*/,/*{|| code-block de impressao }*/) // "Valor Frete"

	RestArea(aAreaSM0)

Return(oReport)

/*ÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜÜ
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
±±ÚÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÂÄÄÄÄÄÄÂÄÄÄÄÄÄÄÄÄÄ¿±±
±±³Programa  ³ReportPrin³ Autor ³Eduardo de Souza       ³ Data ³ 08/05/06 ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄ´±±
±±³Descri‡…o ³A funcao estatica ReportDef devera ser criada para todos os ³±±
±±³          ³relatorios que poderao ser agendados pelo usuario.          ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Parametros³ExpO1: Objeto Report do Relatório                           ³±±
±±ÃÄÄÄÄÄÄÄÄÄÄÅÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ´±±
±±³Uso       ³ TMSR170                                                    ³±±
±±ÀÄÄÄÄÄÄÄÄÄÄÁÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ±±
±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±±
ßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßßß*/
Static Function ReportPrint(oReport,cAliasQry)

	Local lQuery    := .F.
	Local cFetch		:= ""

	//-- Transforma parametros Range em expressao SQL
	MakeSqlExpr(oReport:uParam)

	//-- Filtragem do relatório
	//-- Query do relatório da secao 1
	lQuery := .T.
	oReport:Section(1):BeginQuery()	

	If oReport:Section(1):GetOrder() == 2
		cOrder := "%DT6_DATEMI,%"
	Else
		cOrder := "%%"
	EndIf

	If SerieNfId("DT6",3,"DT6_SERIE")=="DT6_SDOC"
		cFetch := "%,DT6_SDOC%"
	Else
		cFetch := "%%"	
	EndIf

	BeginSql Alias cAliasQry
		SELECT 	DT6_FILDOC,DT6_DATEMI,DT6_DOCTMS,DT6_TIPTRA,DT6_DOC,DT6_SERIE,DT6_FILDES,DT6_TIPFRE,
				DT6_XCDMOT, DT6_XNMMOT, VEI.DA3_PLACA VEIPLACA, RB1.DA3_PLACA RB1PLACA, RB2.DA3_PLACA RB2PLACA, RB3.DA3_PLACA RB3PLACA,  
				DT6_CLIDEV,DT6_LOJDEV,DT6_PESO,DT6_PESOM3,DT6_PESCOB,DT6_VOLORI,DT6_DEVFRE,DT6_VALTOT,A1_NREDUZ%Exp:cFetch%
				
		FROM %table:DT6% DT6
		LEFT JOIN %table:SA1% SA1 ON A1_FILIAL = %xFilial:SA1%
			AND A1_COD    = DT6_CLIDEV
			AND A1_LOJA   = DT6_LOJDEV
			AND SA1.%NotDel%
		
		LEFT JOIN %table:DA3% VEI ON 
			VEI.DA3_FILIAL = %xFilial:DA3% AND 	
			VEI.DA3_COD = DT6_XCDVEI AND 	
			VEI.%NotDel%
		
		LEFT JOIN %table:DA3% RB1 ON 
			RB1.DA3_FILIAL = %xFilial:DA3% AND 	
			RB1.DA3_COD = DT6_XCDRB1 AND 	
			RB1.%NotDel%

		LEFT JOIN %table:DA3% RB2 ON 
			RB2.DA3_FILIAL = %xFilial:DA3% AND 	
			RB2.DA3_COD = DT6_XCDRB2 AND 	
			RB2.%NotDel%

		LEFT JOIN %table:DA3% RB3 ON 
			RB3.DA3_FILIAL = %xFilial:DA3% AND 	
			RB3.DA3_COD = DT6_XCDRB3 AND 	
			RB3.%NotDel%

		WHERE  DT6_FILIAL = %xFilial:DT6% 
			AND DT6_FILDOC >= %Exp:mv_par01%
			AND DT6_FILDOC <= %Exp:mv_par02%
			AND DT6_DATEMI >= %Exp:DTOS(mv_par03)%
			AND DT6_DATEMI <= %Exp:DTOS(mv_par04)%
			AND DT6_DOCTMS >= %Exp:mv_par05%
			AND DT6_DOCTMS <= %Exp:mv_par06%
			AND DT6_TIPTRA >= %Exp:mv_par07%
			AND DT6_TIPTRA <= %Exp:mv_par08%
			AND DT6.%NotDel%
			
		ORDER BY DT6_FILDOC, %Exp:cOrder% DT6_DOC, DT6_SERIE
	EndSql 

	//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
	//³Metodo EndQuery ( Classe TRSection )                                    ³
	//³                                                                        ³
	//³Prepara o relatório para executar o Embedded SQL.                       ³
	//³                                                                        ³
	//³ExpA1 : Array com os parametros do tipo Range                           ³
	//³                                                                        ³
	//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
	oReport:Section(1):EndQuery(/*Array com os parametros do tipo Range*/)

	//-- Inicio da impressao do fluxo do relatório
	oReport:SetMeter(DT6->(LastRec()))

	//-- Utiliza a query do Pai
	oReport:Section(1):Section(1):SetParentQuery()

	oReport:Section(1):Section(1):SetParentFilter( { |cParam| DT6_FILDOC == cParam },{ || (cAliasQry)->DT6_FILDOC })

	oReport:Section(1):Print()

	//-- Impressao dos totalizadores
	oReport:Section(2):Init()

	oReport:Section(2):Cell("TEXTO"):SetValue("Pago Remetente") // "Pago Remetente"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_1"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_1"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_1"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_1"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_1"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_1"):ReportValue())
	oReport:Section(2):PrintLine()
	
	oReport:Section(2):Cell("TEXTO"):SetValue("Pago Destinatário") // "Pago Destinatário"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_2"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_2"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_2"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_2"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_2"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_2"):ReportValue())
	oReport:Section(2):PrintLine()

	oReport:Section(2):Cell("TEXTO"):SetValue("Pago Consignatário") // "Pago Consignatário"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_3"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_3"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_3"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_3"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_3"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_3"):ReportValue())
	oReport:Section(2):PrintLine()

	oReport:Section(2):Cell("TEXTO"):SetValue("Pago Despachante") // "Pago Despachante"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_4"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_4"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_4"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_4"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_4"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_4"):ReportValue())
	oReport:Section(2):PrintLine()

	//-- Pula Linha
	oReport:SkipLine()

	oReport:Section(2):Cell("TEXTO"):SetValue("Pagar Remetente") // "Pagar Remetente"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_5"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_5"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_5"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_5"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_5"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_5"):ReportValue())
	oReport:Section(2):PrintLine()

	oReport:Section(2):Cell("TEXTO"):SetValue("Pagar Destinatário") // "Pagar Destinatário"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_6"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_6"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_6"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_6"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_6"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_6"):ReportValue())
	oReport:Section(2):PrintLine()

	oReport:Section(2):Cell("TEXTO"):SetValue( "Pagar Consignatário") // "Pagar Consignatário"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_7"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_7"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_7"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_7"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_7"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_7"):ReportValue())
	oReport:Section(2):PrintLine()

	oReport:Section(2):Cell("TEXTO"):SetValue("Pagar Despachante") // "Pagar Despachante"
	oReport:Section(2):Cell("QTDE"):SetValue(oReport:Section(1):Section(1):GetFunction("COUNT_8"):ReportValue())
	oReport:Section(2):Cell("DT6_PESO"):SetValue(oReport:Section(1):Section(1):GetFunction("PESO_8"):ReportValue())
	oReport:Section(2):Cell("DT6_PESOM3"):SetValue(oReport:Section(1):Section(1):GetFunction("PESOM3_8"):ReportValue())
	oReport:Section(2):Cell("DT6_PESCOB"):SetValue(oReport:Section(1):Section(1):GetFunction("PESCOB_8"):ReportValue())
	oReport:Section(2):Cell("QTDVOL"):SetValue(oReport:Section(1):Section(1):GetFunction("QTDVOL_8"):ReportValue())
	oReport:Section(2):Cell("DT6_VALTOT"):SetValue(oReport:Section(1):Section(1):GetFunction("VALTOT_8"):ReportValue())
	oReport:Section(2):PrintLine()

	oReport:Section(2):Finish()

Return
