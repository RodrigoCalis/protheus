#Include 'Totvs.ch'
#Include 'TopConn.ch'

/*/{Protheus.doc} F050ROT

	Ponto de entrada que permite adicionar nova opção no menu/browse do 
	contas a pagar (FINA050) e funções do contas a pagar (FINA750).
	O retorno deve conter a variável aRotina customizada, com as opções que podem ser selecionadas.

	@author 	Cassandra J. Silva
	@since 		03/12/2026
/*/
//======================================================================================================================================= 
User Function F050ROT()
//=======================================================================================================================================     
	Local aArea   := FWGetArea()
    Local aRotina := Paramixb       //--- Array contendo os botoes padrões da rotina.
	
	aAdd(aRotina,{"# Muda Vencto.", "U_MudaVencto()", 0, 8})
    
    FWRestArea(aArea)
 
Return aRotina


//=======================================================================================================================================     
User Function MudaVencto()
//=======================================================================================================================================     
	Local aParamBox	:= {}

	aAdd(aParamBox,{1,"Vencimento De "	, Ctod("")				 , "", "", ""   , "", 80, .T.})
	aAdd(aParamBox,{1,"Vencimento Até"	, Ctod("")				 , "", "", ""   , "", 80, .T.})
	aAdd(aParamBox,{1,"NOVO Vencto"		, Ctod("")				 , "", "", ""   , "", 80, .T.})
	aAdd(aParamBox,{1,"Fornecedor De "	, Space(Len(SA2->A2_COD)), "", "", "SA2", "", 80, .F.})
	aAdd(aParamBox,{1,"Fornecedor Até"	, Space(Len(SA2->A2_COD)), "", "", "SA2", "", 80, .T.})

	If ParamBox(aParamBox,"Parâmetros",,,,,,,,"MudaVencto",.T.,.T.)
		Processa( {|| fProcessa()}, "Aguarde! Processando..." )
	Endif

Return Nil

//=======================================================================================================================================================================	
Static Function fProcessa() 	
//=======================================================================================================================================================================
	Local oDlg, oFont, oSay, oBtn1, oBtn2, oList
	Local lConfirma	:= .F.
	Local cTexto	:= ""
	Local cTitulos 	:= ""
	Local cQuery	:= ""	
	Local oOk		:= LoadBitmap(GetResources(),"LBOK")
	Local oNo		:= LoadBitmap(GetResources(),"LBNO")
	Local aTitulos	:= {}
	Local aHeader 	:= {" ","Prefixo","Título","Parcela","Tipo","Fornecedor","Loja","Nome Fornecedor","Emissão","Vencto.","Valor","Saldo","Filial"}
	Local nCont		:= 0
	Local nTotal	:= 0
	Local nSaldo	:= 0

	cQuery := " SELECT"+ CRLF
	cQuery += 		" E2_FILIAL, E2_PREFIXO, E2_NUM, E2_PARCELA, E2_TIPO, E2_FORNECE, E2_LOJA, E2_NOMFOR, E2_EMISSAO, E2_VENCTO, E2_VALOR, E2_SALDO, SE2.R_E_C_N_O_ AS RECSE2"+ CRLF
	cQuery += " FROM "+ RetSqlName("SE2") +" SE2"+ CRLF
	cQuery += " WHERE SE2.D_E_L_E_T_ = ' '"+ CRLF
	cQuery += 		" AND SE2.E2_VENCTO BETWEEN '"+ DTOS(MV_PAR01) +"' AND '"+ DTOS(MV_PAR02) +"'"+ CRLF
	cQuery += 		" AND SE2.E2_FORNECE BETWEEN '"+ MV_PAR04 +"' AND '"+ MV_PAR05 +"'"+ CRLF
	cQuery += 		" AND SE2.E2_SALDO > 0"+ CRLF
	cQuery += " ORDER BY SE2.E2_FORNECE, SE2.E2_LOJA, SE2.E2_PREFIXO, SE2.E2_NUM, SE2.E2_PARCELA, SE2.E2_TIPO"+ CRLF

	If Select("QRY") <> 0
		QRY->(dbCloseArea())
	Endif

	TcQuery cQuery Alias "QRY" New

	QRY->(dbGoTop())
	While QRY->(!Eof())
		aAdd(aTitulos,{	.F.,;						//--- 01
						QRY->E2_PREFIXO,;			//--- 02
						QRY->E2_NUM,;				//--- 03
						QRY->E2_PARCELA,;			//--- 04
						QRY->E2_TIPO,;				//--- 05
						QRY->E2_FORNECE,;			//--- 06
						QRY->E2_LOJA,;				//--- 07
						QRY->E2_NOMFOR,;			//--- 08
						STOD(QRY->E2_EMISSAO),;		//--- 09
						STOD(QRY->E2_VENCTO),;		//--- 10
						QRY->E2_VALOR,;				//--- 11
						QRY->E2_FILIAL,;			//--- 12
						QRY->E2_SALDO,;				//--- 13 - Saldo do Titulo
						QRY->RECSE2})				//--- 14 - RECNO
		nTotal += QRY->E2_VALOR
		nSaldo += QRY->E2_SALDO
		QRY->(dbSkip())
	Enddo
	QRY->(dbCloseArea())

	If Len(aTitulos) > 0

		cTexto := "<<< Selecionados: 0 Título(s)  - R$ "+ Alltrim(Transform(nTotal,"@E 999,999,999.99"))+" - Saldo "+ Alltrim(Transform(nSaldo,"@E 999,999,999.99")) +" >>>"

		oDlg:= MSDialog():New(000,000,450,1300,"Altera a Data de Vencimento",,,,,,,,oMainWnd,.T.)
		oDlg:lCentered := .T.
		oFont:= TFont():New( "MS Sans Serif",0,-13,,.T.,0,,700,.F.,.F.,,,,,, )
		oSay := TSay():New(208,150,{|| cTexto },oDlg,,oFont,,,,.T.,,500,500)
		oBtn1:= SButton():New(208,570,1,{|| lConfirma := .T., oDlg:End()})
		oBtn2:= SButton():New(208,600,2,{|| lConfirma := .F., oDlg:End()})
		oBtn3:= TButton():New(208,010,"Inverte Seleção",oDlg,{|| fInvertSel(@aTitulos, @oList) },092,012,,,,.T.,,"",,,,.F. )
		
		oList:= TWBrowse():New(010,010,630,190,,aHeader,{02,40,60,40,40,60,40,100,50,50,50,50},oDlg,,,,,,,,,,,,,,.T.)
		oList:SetArray(aTitulos)
		oList:bLine      := {|| {If(aTitulos[oList:nAt,01],oOk,oNo),;
								aTitulos[oList:nAt,02],;
								aTitulos[oList:nAt,03],;
								aTitulos[oList:nAt,04],;
								aTitulos[oList:nAt,05],;
								aTitulos[oList:nAt,06],;
								aTitulos[oList:nAt,07],;
								aTitulos[oList:nAt,08],;
								aTitulos[oList:nAt,09],;
								aTitulos[oList:nAt,10],;
								aTitulos[oList:nAt,11],;
								aTitulos[oList:nAt,13],;	//--- Saldo do Titulo
								aTitulos[oList:nAt,12] }}
		oList:BLDblClick := {|| fSeleciona(@oList, @aTitulos, @oSay, @cTexto) }
		oDlg:Activate()

		If lConfirma
			If MsgYesNo("Confirma alteração do vencimento para "+ DTOC(MV_PAR03) +"?" )
				For nCont:=1 to Len(aTitulos)
					If aTitulos[nCont,01]
						SE2->(dbGoTo( aTitulos[nCont,14] ))
						If SE2->(!Eof())							
							If RecLock("SE2",.F.)
								cTitulos += SE2->E2_PREFIXO+" - "+SE2->E2_NUM+" - "+SE2->E2_TIPO+" - "+SE2->E2_PARCELA+": Vencto. Antigo "+DTOC(SE2->E2_VENCTO) +CRLF
								SE2->E2_VENCTO 	:= MV_PAR03
								SE2->E2_VENCREA := DataValida(MV_PAR03)
								SE2->(MsUnLock())
							Endif							
						Endif
					Endif
				Next
				Aviso("Atenção","Vencimento Alterado com Sucesso - "+ DTOC(MV_PAR03) +"."+CRLF+CRLF+cTitulos,{"OK"})
			Endif
		Endif
	Else
		Alert("Não existem títulos em aberto no período informado. Verifique!")
	Endif

Return Nil

//===========================================================================================================================================================
Static Function fInvertSel(aTitulos, oList)
//===========================================================================================================================================================
	Local nCont := 0
	
	For nCont:=1 to Len(aTitulos)
		aTitulos[nCont,1] := !aTitulos[nCont,1]
	Next
	oList:Refresh()
	
Return Nil

//=======================================================================================================================================================================
Static Function fSeleciona(oList, aTitulos, oSay, cTexto)
//=======================================================================================================================================================================
	Local nCont 	:= 0
	Local nTitSel	:= 0
	Local nTotal	:= 0
	Local nSaldo    := 0

	aTitulos[oList:nAt][1] := !aTitulos[oList:nAt][1]

	For nCont:=1 to Len(aTitulos)
		If aTitulos[nCont,01]
			nTitSel++
			nTotal += aTitulos[nCont,11] 
			nSaldo += aTitulos[nCont,13] 
		Endif
	Next

    cTexto := "<<< Selecionados: " + Alltrim(Str(nTitSel)) +" - Título(s) R$ "+ Alltrim(Transform(nTotal,"@E 999,999,999.99"))+" - Saldo "+ Alltrim(Transform(nSaldo,"@E 999,999,999.99")) +" >>>"

	oList:Refresh()
	oSay:cCaption := cTexto
	oSay:Refresh()

Return .T.

