#include "TOTVS.ch"
#include "topconn.ch"
#include "tbiconn.ch"
#Include 'Protheus.ch'
#Include 'FWPrintSetup.ch'
#INCLUDE 'FILEIO.CH'
#INCLUDE 'RPTDEF.CH'
#INCLUDE 'PARMTYPE.CH'

/*/{Protheus.doc} AltAlcContabil
Metodo para visualizar o documento
@type class 
@version 1.0
@author Manoel Nesio - Geeker Company
@since 14/01/2023
/*/ 

Class GKFATAUT From LongClassName
	Data oGKFATAUT
	Data cIdent
	Data lCte
	Data cAmbiente
	Data cModalidade
	Data cModelo
	Data cVersao
	Data nTpMonitor
	Data cURL
	Data cSerie
	Data cNotaIni
	Data cNotaFim
	Data cImpressora
	Data cCliente
	Data cLoja
	Data nTry
	Data nSleep
	Data lDanfe
	Data COD_RETNFE
	Data COD_MSGNFE
	
	data cError

	Method New() Constructor
	Method GetInfTss(cSeri1,cDoc,cClie,cLoj)
	Method Transmitir()
	Method Monitorar()
	Method ImpDanfe()
	method ImpBol()
	method TstTSS()

EndClass

/*/{Protheus.doc} New  
Metodo construtor
@type method   
@version 1.0
@author Manoel Nesio - Geeker Company
@since 14/01/2023
/*/
Method New() Class GKFATAUT
	
	::cImpressora	:= ALLTRIM(SuperGetMv("GK_IMPDANF",.F.,""))
	::nTry			:= SuperGetMv("GK_TRYMONI",.F.,5)
	::nSleep 		:= SuperGetMv("GK_SLEPMON",.F.,5500)
	::lDanfe		:= .F.
	::COD_RETNFE	:= 5
	::COD_MSGNFE	:= 9

	::cError		:=""
Return

/*/{Protheus.doc} Transmitir
Metodo para carregar
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
Method GetInfTss(cSeri1,cDoc,cClie,cLoj) Class GKFATAUT
	Local cError	:= ""
	::cSerie		:= cSeri1
	::cNotaIni		:= cDoc
	::cNotaFim		:= cDoc
	::cCliente		:= cClie
	::cLoja			:= cLoj
	::cModelo		:= "55"
	::lCte			:= .F.
	::cIdEnt		:= RetIdEnti()
	::nTpMonitor	:= 1
	::cURL			:= PadR(GetNewPar("MV_SPEDURL","http://localhost:8080/sped"),250)
	

	If !Empty( ::cIdEnt )
		::cAmbiente := getCfgAmbiente(@cError, ::cIdEnt, ::cModelo)

	EndIF

	if( !empty(::cAmbiente))

		::cModalidade := getCfgModalidade(@cError, ::cIdEnt, ::cModelo)

		if( !empty(::cModalidade) )
			::cVersao	:= getCfgVersao(@cError, ::cIdEnt, ::cModelo)

			lOk := !empty(::cVersao)

		endif
	endif

Return

/*/{Protheus.doc} Transmitir
Metodo para carregar
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
Method Transmitir() Class GKFATAUT

	local lEnd			:= .F.
	
	//For nX:=1 to ::nTry
		//FwMsgRun(,{|| SpedNFeTrf("SF2",::cSerie,::cNotaIni,::cNotaFim,::cIdEnt,::cAmbiente,::cModalidade,::cVersao,@lEnd,::lCte,.T.,nil,nil)  }, , "Transmitindo..." )
		cRetorno := SpedNFeTrf("SF2",::cSerie,::cNotaIni,::cNotaFim,::cIdEnt,::cAmbiente,::cModalidade,::cVersao,@lEnd,::lCte,.T.,nil,nil)
		//alert(cRetorno)
	//Next

Return

/*/{Protheus.doc} Monitorar
Metodo para monitoramento das notas
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
Method Monitorar() Class GKFATAUT

	Local cAviso		:=""
	Local aRetorno		:={}
	//Local aParam	:= {SF3->F3_SERIE+SF3->F3_NFISCAL}
	Local aParam   		:= {::cSerie,::cNotaIni,::cNotaIni}
	Local nI 			:=1
	Local nX 			:=1

	For nX:=1 to ::nTry

		aRetorno := procMonitorDoc(::cIdEnt, ::cUrl, aParam, ::nTpMonitor, ::cModelo, ::lCte, @cAviso,.F.)

			if len(aRetorno)>0

					If ALLTRIM(aRetorno[1][::COD_RETNFE]) == "100"

						::lDanfe		:= .T.
						exit

					elseif  ALLTRIM(aRetorno[1][::COD_RETNFE]) == "" .OR. ALLTRIM(aRetorno[1][::COD_RETNFE]) == "009"

						aRetorno := procMonitorDoc(::cIdEnt, ::cUrl, aParam, ::nTpMonitor, ::cModelo, ::lCte, @cAviso,.F.)

					else

						::lDanfe		:= .F.

					EndIF

					Sleep( ::nSleep )
			else

					FWAlertError("NF "+::cSerie+" "+::cNotaIni+" Nao autorizada, erro de conexão com o TSS ! ")
					
			endif

	Next

	If !::lDanfe .And. len(aRetorno) > 0

		FWAlertError("NF "+::cSerie+" "+::cNotaIni+" Nao autorizada! "+ALLTRIM(aRetorno[1][::COD_MSGNFE]))
		::cError := ALLTRIM(aRetorno[1][::COD_MSGNFE])

	elseif !::lDanfe .And. len(aRetorno) < 1
		
		FWAlertError("NF "+::cSerie+" "+::cNotaIni+" Nao autorizada! ")
		::cError := "NF "+::cSerie+" "+::cNotaIni+" Nao autorizada! "
		
	EndIF

Return ::cError

/*/{Protheus.doc} Monitorar
Metodo para carregar
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
Method ImpDanfe() Class GKFATAUT

	Local aParam   := {::cNotaIni,::cSerie}
	local oDanfe   := Nil
	Local aNf      := aParam//PARAMIXB[1]
	//local   cDocto          := aNf[1]
	//local   cSerie          := aNf[2]

	local cPath             := ""
	local cFile             := "DANFE_" + dTos(dDataBase) + "_" + strTran(time(), ":", "")
	local lEnd              := .F.

	local lExistNFe         := .F.
	local lIsLoja           := .F.
	local lNoSetup          := IIF(EMPTY(::cImpressora),.F.,.T.) //PEDE A IMPRESSORA
	Local lUsaColab         := UsaColaboracao( IIF(::lCte,"2","1") )
	local cPath 			:= ""
	local nTamNota        := TamSX3('F2_DOC')[1]
	local nTamSerie       := TamSX3('F2_SERIE')[1]

	private oRetNF          := Nil
	private nConsNeg        := 0.4 // Constante para concertar o calculo retornado pelo GetTextWidth para fontes em negrito.
	private nConsTex        := 0.5 // Constante para concertar o calculo retornado pelo GetTextWidth.
	private lAuto           := .F.
	private PixelX :=       0
	private PixelY :=       0


	cPath := GetTempPath(.T.)

	if !existDir(cPath)
		makeDir(cPath)
	endIf


	if !empty(::cNotaIni)

		Pergunte("NFSIGW",.F.)
		MV_PAR01 := PadR(::cNotaIni, nTamNota)     // Nota Inicial
		MV_PAR02 := PadR(::cNotaIni, nTamNota)     // Nota Final
		MV_PAR03 := PadR(::cSerie, nTamSerie)    // Serie da Nota
		MV_PAR04 := 2                          // NF de Saida
		MV_PAR05 := 2                          // Frente e Verso = Sim
		MV_PAR06 := 2                          // DANFE simplificado = Nao
		MV_PAR07 := cTod("01/01/2020")         // Data De:
		MV_PAR08 := cTod("31/12/2099")         // Data Até:

		//cIdent  := retIdEnti(lUsaColab) // obtem o IDENT da empresa

		//definePergsDanfe(cDocto, cSerie)

		//oDanfe := FWMSPrinter():New(cFile, IMP_PDF, .F.,cPath , .T., , , , , , , .F.)
		oDanfe := FWMSPrinter():New(cFile+ ".rel" , IMP_PDF, .F.,cPath, lNoSetup,NIL,NIL,::cImpressora,.T.,nil,nil,.T.)
		//oDanfe := FWMSPrinter():New(cFile + ".rel", IMP_PDF, .F.,cPath , .T., , , , , , , .f. /*lViewPDF*/)

		// propriedades da DANFE
		oDanfe:SetResolution(78)
		oDanfe:SetPortrait()
		oDanfe:SetPaperSize(DMPAPER_A4)
		oDanfe:SetMargin(60, 60, 60, 60)
		// Configura o objeto de impressão com o que foi configurado na interface.
		oDanfe:setCopies( 1 )
		PixelX := odanfe:nLogPixelX()
		PixelY := odanfe:nLogPixelY()

		//Se impressora padrão vazia, pega o conteudo do setup
		IF EMPTY(::cImpressora)
			::cImpressora	:= oDanfe:cPrinter
		EndIf

		// Gera PDF da DANFE
		// staticCall("danfeii", "DANFEProc", @oDanfe, @lEnd, ::cIDEnt, Nil, Nil, @lExistNFe, lIsLoja)
		u_DANFEProc( @oDanfe, @lEnd, ::cIDEnt, Nil, Nil, @lExistNFe, lIsLoja)

		oDanfe:Print()
		/*
		cFullPath := cPath + "totvsprinter\" +  cFile + ".pdf"
		if File(cFullPath)
			AdobePDF():print(cFullPath,::cImpressora)
		endif
		*/
	endif

Return


/*/{Protheus.doc} ImpBol
Metodo para carregar
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
Method ImpBol() Class GKFATAUT

	Local aCabec		:= {}
	//Local cGeraBol		:= RETFIELD("SA1",1,xFilial("SA1")+::cCliente+::cLoja,"A1_ZZBOL")
	Local cBanco		:= ""
	Local cAgenci		:= ""
	Local cConta		:= ""
	Local cSubConta		:= ""
	Local cPath			:= GetTempPath() 

	Private lMsErroAuto	:= .F.
	/*
	//Executa chamada para integração de etiquetas com correios
	If ExistBlock("AutoBoleto",.F.,.T.)
		ExecBlock("AutoBoleto",.F.,.T.,{aParam,::cImpressora})
	Endif
	*/
	
	//IF ALLTRIM(cGeraBol) == "S"

		dbSelectArea("ZB1")
		ZB1->(dbSetOrder(1))
		ZB1->(DbSeek(xFilial("ZB1")))

		cBanco		:= ALLTRIM(ZB1->ZB1_BANCO)
		cAgenci		:= ALLTRIM(ZB1->ZB1_AGENCI)
		cConta		:= ALLTRIM(ZB1->ZB1_CONTA)
		cSubConta	:= ALLTRIM(ZB1->ZB1_SUBCON)

		dbSelectArea("SE1")
		SE1->(dbSetOrder(2))
		SE1->(DbSeek(SF2->(F2_FILIAL + F2_CLIENTE + F2_LOJA + F2_SERIE + F2_DOC)))

		While SE1->(!Eof()) .And. ;
				SE1->(E1_FILIAL+E1_CLIENTE+E1_LOJA+E1_PREFIXO+E1_NUM) == FWxFilial("SE1")+SF2->(F2_CLIENTE+F2_LOJA+F2_SERIE+F2_DOC)
			aCabec := {}

			cFile := cPath+SE1->E1_NUM+SE1->E1_PARCELA+".pdf"

			aAdd(aCabec, {"E1_PREFIXO",     SE1->E1_PREFIXO})
			aAdd(aCabec, {"E1_NUM",         SE1->E1_NUM})
			aAdd(aCabec, {"E1_PARCELA",     SE1->E1_PARCELA})
			aAdd(aCabec, {"E1_TIPO",        SE1->E1_TIPO})
			aAdd(aCabec, {"EE_CODIGO",      cBanco})
			aAdd(aCabec, {"EE_AGENCIA",     cAgenci})
			aAdd(aCabec, {"EE_CONTA",       cConta})
			aAdd(aCabec, {"EE_SUBCTA",      cSubConta})
            //aADD(aCabec, {"PRINTER",        ::cImpressora})
			aADD(aCabec, {"ARQUIVO",cFile })


			U_AutoBolFlex( aCabec )

                    if lMsErroAuto
                        mostraerro()
                    else
                           		nRet := ShellExecute("open", SE1->E1_NUM+SE1->E1_PARCELA+".pdf", "", cPath, 1)
                                
                                //Se houver algum erro
                                If nRet <= 32
                                    MsgStop("Não foi possível abrir o arquivo " +cPath+SE1->E1_NUM+SE1->E1_PARCELA+".pdf"+ "!", "Atenção")
                                EndIf 
                    endIf

			SE1->(DbSkip())
		EndDo

	//endIf

Return



/*/{Protheus.doc} TstTSS
Metodo para testar TSS
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
Method TstTSS() Class GKFATAUT
	local cError	:= ""
	::cModelo		:= "55"
	::lCte			:= .F.
	::cIdEnt		:= RetIdEnti()
	::nTpMonitor	:= 1
	::cURL			:= PadR(GetNewPar("MV_SPEDURL","http://localhost:8080/sped"),250)
	::cModalidade 	:= ""
	::cVersao		:= ""

	If !Empty( ::cIdEnt )
		
		::cModalidade := getCfgModalidade(@cError, ::cIdEnt, ::cModelo)

			if !empty(@cError)

				::cError := "Erro de conexão com TSS. Favor verificar serviço."

			endif
	else

		::cError := "Erro de conexão com TSS. Favor verificar serviço."

	EndIF

	


Return
