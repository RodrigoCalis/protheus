#Include "Protheus.ch"
#Include "FwPrintSetup.ch"
#Include "RptDef.ch"
#Include "Topconn.ch"

#Define IMP_DISCO  	1
#Define IMP_SPOOL  	2
#Define IMP_EMAIL  	3
#Define IMP_EXCEL  	4
#Define IMP_HTML  	5
#Define IMP_PDF   	6

/*
Na linguagem AdvPL, as classes FWMsPrinter e TMSPrinter são duas classes distintas, que têm objetivos diferentes em relação 
à impressão de documentos e relatórios.

A classe TMSPrinter é uma classe do Protheus que permite enviar dados de impressão para uma impressora local ou para um servidor 
de impressão. Ela é utilizada para imprimir documentos simples, como notas fiscais, etiquetas e recibos, diretamente no sistema.

Já a classe FWMsPrinter é uma classe do Fluig, plataforma de gestão de processos e documentos da TOTVS, que permite imprimir 
documentos e relatórios gerados por aplicativos desenvolvidos em AdvPL ou em outras linguagens de programação.
A classe FWMsPrinter é mais indicada para a impressão de relatórios complexos, que podem ser gerados a partir de dados armazenados 
em sistemas diversos. Ela permite a criação de relatórios com recursos avançados de formatação, como gráficos, tabelas e imagens, 
e possibilita a personalização do layout e do conteúdo do relatório.

FWMsPrinter():New( <cFilePrintert>,[nDevice],[lAdjustToLegacy],[cPathInServer],[lDisabeSetup],[lTReport],[@oPrintSetup],;
                    [cPrinter],[lServer],[lPDFAsPNG],[lRaw],[lViewPDF],[nQtdCopy]) --> oPrinter

Observaçao:
- caso precise realizar a impressão de um relatório via JOB, utilizando a impressão via Spool, informe a impressora diretamente para ser considerada na impressão
- exemplo => oPrinter:cPrinter := "\\printserver-02.sp01.local\SPCloudPrinter-Mono"
*/

/*/{Protheus.doc} EcoRelVend
Relatório do Projeto da Balança - Ticket de Venda
@type function
@version 1.0
@author Ademar Fernandes Jr.
@since 31/03/2023
@link https://gkcmp.com.br (Geeker Company)
@see https://tdn.totvs.com/display/public/framework/FWMsPrinter
@return variant, Nil
/*/
User function EcoRelVend(aParam)
    local cPerg		:= "ZRELVEND" //-Limite: 10 caracteres
	local cTitulo1	:= FunName()+" - "+FunDesc()
	local cMsg1		:= 'Iniciando o Processamento ...'
	local lAborta1	:= .F.

	private oRelat
	private aLjArea	:= Lj7GetArea({"SX1","SC5","SC6","SC9","SD2","SF2","Z99","Z98","Z97","Z96"})

	default aParam  := {Z99->Z99_FILIAL,Z99->Z99_COD}
	// aParam  := {cEmpAnt,cFilAnt}

	/*
	//--->>>> Trecho utilizando durante o Desenvolvimento e Testes da rotina <<<<---// ((???))
	if GetTempPath() <> "C:\Users\adema\AppData\Local\Temp\"
		MsgAlert(OemToAnsi("TAKE EASY... Rotina ainda em construção !!!"),FunDesc())
		Return
	endif
	*/
	
    // Processa( {|| lRet := procRelat()}, cTitulo1, cMsg1, lAborta1 )
	oRelat := EcoRelVend():new_EcoRelVend()
	oRelat:cPerg := cPerg
	oRelat:cFilEmb := iif(!Empty(aParam[01]),aParam[01],cFilAnt)
	oRelat:cEmbarq := aParam[02]

	dbSelectArea("Z99")
	dbSetOrder(1)	//-Z99_FILIAL+Z99_COD

	Processa({|| oRelat:execRelat_EcoRelVend()}, cTitulo1, cMsg1, lAborta1)

	Lj7RestArea(aLjArea)

Return Nil

/*/{Protheus.doc} EcoRelVend
Relatório do Projeto da Balança - Ticket de Venda
@type class
@version 1.0
@author Ademar Fernandes Jr.
@since 31/03/2023
@link https://gkcmp.com.br (Geeker Company)
@return variant, Nil
/*/
Class EcoRelVend

	data oGkMail		&& Objeto do GkEnviaMail
	data cError			&& Variavel preenchida caso ocorra algum erro na rotina/processo 
	data cAlias1Q		&& alias da query principal a ser processada
	data cPerg			&& nome da pergunta (sx1) a utilizar nos filtros de envio
	data cFilEmb		&& filial do embarque (tabela Z99)
	data cEmbarq		&& numero do embarque (tabela Z99)
	data lDelPdfs		&& indica se apaga os arquivo PDFs ja existentes na pasta, antes de criar novos

	method new_EcoRelVend() constructor

	method createSx1_EcoRelVend()			// Cria as Perguntas, se necessario
	method createPath_EcoRelVend(cFullPath)	// Cria as Pastas utilizadas para gravar o PDF
	method execRelat_EcoRelVend()			// Executa a chamada dos metodos na ordem
	method getProtheus_EcoRelVend()		    // Busca no Protheus os dados necessarios 
	method procRelat_EcoRelVend()			// Inicia o processamento das informaçoes
	method impCabec_EcoRelVend()			// Metodo responsável por imprimir o cabecalho
	method impCliente_EcoRelVend()			// Metodo responsável por imprimir dados cliente
	method impVendas_EcoRelVend()			// Metodo responsável por imprimir dados das vendas
	method impMotor_EcoRelVend()			// Metodo responsável por imprimir dados do Motorista
	method impObsFim_EcoRelVend()			// Metodo responsável por imprimir observaçoes finais
	method impFoto_EcoRelVend()				// Metodo responsável por imprimir foto no relatório
	method CalcVolumes() 					//metodo calcula o total de volumes


endClass

/*
	Metodo Construtor
 */
method new_EcoRelVend() class EcoRelVend

    ::cError	:= ""
	::cAlias1Q	:= ""
	::cPerg		:= ""
	::cFilEmb	:= ""
	::cEmbarq	:= ""
	::lDelPdfs	:= .F.

return

/*
	Metodo que chama os métodos de execução do relatorio
*/
method execRelat_EcoRelVend() class EcoRelVend

	dbSelectArea("SX1")
	dbSetOrder(1)	//-X1_GRUPO+X1_ORDEM

	if !dbSeek(PadR(::cPerg, Len(SX1->X1_GRUPO)), .F.)
	    ::createSx1_EcoRelVend()
	endif
    
	//-Limpa os parametros para forçar recarregar
	MV_PAR01 := ""
	MV_PAR02 := ""
	MV_PAR03 := ""
	MV_PAR04 := ""
	MV_PAR05 := ""

	if Empty(oRelat:cEmbarq) .And. !Pergunte(::cPerg, .T.)
		Lj7RestArea(aLjArea)
        Return Nil
    endif

    if( Empty(::cError) )
        ::createPath_EcoRelVend()
    endIf

	//-Inicia o processamento do relatorio
    if( Empty(::cError) )
        ::getProtheus_EcoRelVend()
    endIf

    if( Empty(::cError) )
        ::procRelat_EcoRelVend()
    endIf

	if !Empty(::cAlias1Q) .And. Select(::cAlias1Q) > 0
		(::cAlias1Q)->(dbCloseArea())
	endif

return

/*
    Cria o Grupo de Perguntas caso ainda nao exista
*/
method createSx1_EcoRelVend() class EcoRelVend
	Local a1Area := GetArea()
	local cPerg	 := PADR(::cPerg, Len(SX1->X1_GRUPO))
	Local aRegs  := {}
    Local i,j

	// Grupo/Ordem/Pergunta/Variavel/Tipo/Tamanho/Decimal/Presel/GSC/Valid/Var01/Def01/Cnt01/Var02/Def02/Cnt02/Var03/Def03/Cnt03/Var04/Def04/Cnt04/Var05/Def05/Cnt05
	aAdd(aRegs, {cPerg, "01", "Filial "        	,"" ,"" ,"mv_ch1", "C", 04, 0, 0, "G", "", "MV_PAR01", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "SM0"})
	aAdd(aRegs, {cPerg, "02", "Cliente "        ,"" ,"" ,"mv_ch2", "C", 06, 0, 0, "G", "", "MV_PAR02", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "SA1"})
	aAdd(aRegs, {cPerg, "03", "Loja "        	,"" ,"" ,"mv_ch3", "C", 02, 0, 0, "G", "", "MV_PAR03", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "   "})
	aAdd(aRegs, {cPerg, "04", "Nr. Pedido "     ,"" ,"" ,"mv_ch4", "C", 06, 0, 0, "G", "", "MV_PAR04", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "SC5"})
	aAdd(aRegs, {cPerg, "05", "Cod. Agendamento "	,"" ,"" ,"mv_ch5", "C", 09, 0, 0, "G", "", "MV_PAR05", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "Z99"})

	For i:=1 to Len(aRegs)
		If !dbSeek(cPerg+aRegs[i,2])
			RecLock("SX1",.T.)
			For j:=1 to FCount()
				If j <= Len(aRegs[i])
					FieldPut(j,aRegs[i,j])
				EndIf
			Next
			MsUnlock()
		EndIf
	Next

	RestArea(a1Area)
Return

/*
	Cria as Pastas utilizadas para gravar o PDF
*/
method createPath_EcoRelVend(cFullPath) class EcoRelVend
	Local nX, i
	Local aPath
	Local cDrive
	Local cPasta
	Local cName
	Local cDirPDF
	Local aFilesPDF
	Local cDirectory

	//-->> SuperGetMv("ZZ_PATHRPS",.F.,"F:\FATURAMENTO\EDBR\RET.TXT") <<--//

	//-"...\Faturamento\NF-Servico\<AnoMesDia>\arquivoXYZ.pdf"
	default cFullPath := SuperGetMV("ZZ_NFSEPDF",.F.,"c:\temp\NF-Servico\")
	
	cDirectory	:= cFullPath
	cDirPDF		:= cDirectory+DTOS(dDatabase)+"\"
	
	//-Limpa conteudo dos diretorios, antes do processamento
	if ::lDelPdfs

		aFilesPDF := Directory(cDirPDF+"*.PDF" )
		For nX := 1 to Len(aFilesPDF)
			FErase(cDirPDF+aFilesPDF[nX,1])
		Next

	endif

	/*
	SplitPath( 'c:\path\20230406\arquivo.ext', @cDrive, @cDir, @cNome, @cExt )
	- Retorna o seguinte:
	cDrive // Resultado: "c:"
	cDir   // Resultado: "\path\20230406\"
	cNome  // Resultado: "arquivo"
	cExt   // Resultado: ".ext"
	*/
	//-SplitPath ( <cArquivo>, [@cDrive], [@cDiretorio], [@cNome], [@cExtensao] )
	SplitPath(cDirPDF, @cDrive, @cDirectory, @cName,)

	cPasta := ""
	aPath  := StrToKarr(cDirectory,"\")
	For i:=1 to Len(aPath)
		cPasta += "\"+aPath[i]
		if !ExistDir( cDrive + cPasta )
			MakeDir( cDrive + cPasta )
		endif
	Next                 

Return

/*
	Busca no Protheus os dados complementares
*/
method getProtheus_EcoRelVend() class EcoRelVend
	local nTReg1	:= 0
	local cQuery1	:= ""
/*
	aAdd(aRegs, {cPerg, "01", "Filial "        	,"" ,"" ,"mv_ch1", "C", 04, 0, 0, "G", "", "MV_PAR01", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "SM0"})
	aAdd(aRegs, {cPerg, "02", "Cliente "        ,"" ,"" ,"mv_ch2", "C", 06, 0, 0, "G", "", "MV_PAR02", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "SA1"})
	aAdd(aRegs, {cPerg, "03", "Loja "        	,"" ,"" ,"mv_ch3", "C", 02, 0, 0, "G", "", "MV_PAR03", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "   "})
	aAdd(aRegs, {cPerg, "04", "Nr. Pedido "     ,"" ,"" ,"mv_ch4", "C", 06, 0, 0, "G", "", "MV_PAR04", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "SC5"})
	aAdd(aRegs, {cPerg, "05", "Cod. Embarque "	,"" ,"" ,"mv_ch5", "C", 09, 0, 0, "G", "", "MV_PAR05", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "Z99"})
*/
	cQuery1 += "SELECT DISTINCT "
	cQuery1 += "Z99_COD,Z99_PEDIDO,Z99_DATA,Z99_HORA,Z99_CLIENT,Z99_LOJA, "
    cQuery1 += "Z98_FARDO,Z98_BAG,Z98_NUMNF,Z98_SERNF,Z98_TARA,Z98_PRODUT, "
    cQuery1 += "Z98_FILIAL,Z98_COD,Z98_PEDIDO,Z98_ITEM,Z96_TPPES,Z96_SEQPES, " // PARA O ORDER BY
    cQuery1 += "Z97_HORA,Z97_PLACA,Z97_NUMCAC,Z97_CODMOT,Z97_NOMMOT,Z97_TRANSP,Z97_DESCTR, "
    cQuery1 += "Z96_FILIAL,Z96_PEDIDO,Z96_ITEM,Z96_PESO,Z96_PESOL,Z96_TARA,Z96_HORA,Z96_DESKG,Z96_USRPES, "
    cQuery1 += "ISNULL( CONVERT( VARCHAR(1024), CONVERT( VARBINARY(1024), Z99_OBS)), '') AS OBSERV "
	cQuery1 += "FROM "+RetSqlName("Z99")+" Z99 "

	cQuery1 += "INNER JOIN "+RetSqlName("Z98")+" Z98 "
	cQuery1 += "	ON  Z98.D_E_L_E_T_ = ' ' "
	cQuery1 += "	AND Z98_FILIAL = Z99_FILIAL "
	cQuery1 += "	AND Z98_COD    = Z99_COD "
	cQuery1 += "	AND Z98_PEDIDO = Z99_PEDIDO "

	cQuery1 += "LEFT JOIN "+RetSqlName("Z97")+" Z97 "
	cQuery1 += "	ON  Z97.D_E_L_E_T_ = ' ' "
	cQuery1 += "	AND Z97_FILIAL = Z99_FILIAL "
	cQuery1 += "	AND Z97_COD    = Z99_COD "
	cQuery1 += "    AND Z98_PRODUT = Z97_PRODUT AND Z98_ITEM = Z97_ITEM "
	cQuery1 += "INNER JOIN "+RetSqlName("Z96")+" Z96 "
	cQuery1 += "	ON  Z96.D_E_L_E_T_ = ' ' "
	cQuery1 += "	AND Z96_FILIAL = Z99_FILIAL "
	cQuery1 += "	AND Z96_COD    = Z99_COD "
	cQuery1 += "	AND Z96_PEDIDO = Z98_PEDIDO "
	cQuery1 += "	AND Z96_ITEM   = Z98_ITEM "
	cQuery1 += "    AND Z96_PRODUT = Z98_PRODUT  "
	cQuery1 += "    AND Z96_NUMCAC = Z97.Z97_NUMCAC
	cQuery1 += "WHERE Z99.D_E_L_E_T_ = ' ' "
	
	if Empty(MV_PAR05)
		cQuery1 += "	AND Z99_FILIAL = '"+ ::cFilEmb +"' "
		cQuery1 += "	AND Z99_COD    = '"+ ::cEmbarq +"' "
	else
		cQuery1 += "	AND Z99_FILIAL = '"+ MV_PAR01 +"' "
		cQuery1 += "	AND Z99_CLIENT = '"+ MV_PAR02 +"' "
		cQuery1 += "	AND Z99_LOJA   = '"+ MV_PAR03 +"' "
		cQuery1 += "	AND Z99_PEDIDO = '"+ MV_PAR04 +"' "
		cQuery1 += "	AND Z99_COD    = '"+ MV_PAR05 +"' "
	endif
	cQuery1 += "ORDER BY Z96_SEQPES "

	cQuery1 := ChangeQuery(cQuery1)

	::cAlias1Q := GetNextAlias()
	if !Empty(::cAlias1Q) .And. Select(::cAlias1Q) > 0
		(::cAlias1Q)->(dbCloseArea())
	endif
	TcQuery cQuery1 New Alias (::cAlias1Q)

	COUNT to nTReg1
	(::cAlias1Q)->(dbGoTop())

	if nTReg1 == 0
		::cError := "Nenhuma informação encontrada para os filtros informados!"
	endif

return

/*
	Inicia o processamento do relatorio
*/
method procRelat_EcoRelVend() class EcoRelVend
	local lRet := .T.
    local cFilePrintert   := "RelVend.pdf"
    local nDevice         := IMP_PDF //-Tipos de Saída aceitos:IMP_SPOOL Envia para impressora.IMP_PDF Gera arquivo PDF à partir do relatório
    local lAdjustToLegacy := .F.
    local lDisableSetup   := .T.

	local nI		:= 0
	local nLinIni	:= 020
	// local nTamPag	:= 580
	local nTamCol	:= 0
	local nFardos	:= 0
	local nBags		:= 0
	local aNFSerie	:= {}

	private nLinha	:= 0
	private aColImp	:= {}

	private oPrinter  	:= Nil
	private oBrush   	:= Nil

	//     Objeto            Fonte    Tam   N      SI
	private oFont05    	:= TFont():New("Arial", 05, 05,, .F.,,,,, .F., .F.)
	private oFont05N   	:= TFont():New("Arial", 05, 05,, .T.,,,,, .F., .F.)
	private oFont06 	:= TFont():New("Arial", 06, 06,, .F.,,,,, .F., .F.)
	private oFont06N 	:= TFont():New("Arial", 06, 06,, .T.,,,,, .F., .F.)
	private oFont07 	:= TFont():New("Arial", 07, 07,, .F.,,,,, .F., .F.)
	private oFont08 	:= TFont():New("Arial", 08, 08,, .F.,,,,, .F., .F.)
	private oFont08N 	:= TFont():New("Arial", 08, 08,, .T.,,,,, .F., .F.)
	private oFont09 	:= TFont():New("Arial", 09, 09,, .F.,,,,, .F., .F.)
	private oFont09N 	:= TFont():New("Arial", 09, 09,, .T.,,,,, .F., .F.)
	private oFont10 	:= TFont():New("Arial", 10, 10,, .F.,,,,, .F., .F.)
	private oFont10N 	:= TFont():New("Arial", 10, 10,, .T.,,,,, .F., .F.)
	private oFont11		:= TFont():New("Arial", 11, 11,, .F.,,,,, .F., .F.)
	private oFont11N	:= TFont():New("Arial", 11, 11,, .T.,,,,, .F., .F.)
	private oFont12    	:= TFont():New("Arial", 12, 12,, .F.,,,,, .F., .F.)
	private oFont12N  	:= TFont():New("Arial", 12, 12,, .T.,,,,, .F., .F.)
	private oFont14    	:= TFont():New("Arial", 14, 14,, .F.,,,,, .F., .F.)
	private oFont14N  	:= TFont():New("Arial", 14, 14,, .T.,,,,, .F., .F.)
	private oFont14I  	:= TFont():New("Arial", 14, 14,, .F.,,,,, .F., .T.)
	private oFont14NI  	:= TFont():New("Arial", 14, 14,, .T.,,,,, .F., .T.)
	private oFont16    	:= TFont():New("Arial", 16, 16,, .F.,,,,, .F., .F.)
	private oFont16N  	:= TFont():New("Arial", 16, 16,, .T.,,,,, .F., .F.)
	private oFont16I  	:= TFont():New("Arial", 16, 16,, .F.,,,,, .F., .T.)
	private oFont16NI  	:= TFont():New("Arial", 16, 16,, .T.,,,,, .F., .T.)
	private oFont20    	:= TFont():New("Arial", 20, 20,, .F.,,,,, .F., .F.)
	private oFont20N  	:= TFont():New("Arial", 20, 20,, .T.,,,,, .F., .F.)
	private oFont28    	:= TFont():New("Arial", 28, 28,, .F.,,,,, .F., .F.)
	private oFont28I  	:= TFont():New("Arial", 28, 28,, .F.,,,,, .F., .T.)

	Private cBalanc := ""
	Private cPlaca  := ""
	Private cMotori := ""
	Private nTotLiq := 0
	Private cTransp := ""
	Private nVlrTot := 0
	Private aNFObs  := {}

	nLinha			:= nLinIni
	nMargemDir		:= 0500		//0590-0030//oPrinter:nVertSize()-0030
	nMargemEsq		:= 0015
	
	nTamCol := nMargemDir/20
	For nI := 1 To 23 
		aAdd(aColImp, nI * nTamCol)
	Next nI

	// FWMsPrinter():New( <cFilePrintert>,[nDevice],[lAdjustToLegacy],[cPathInServer],[lDisabeSetup],[lTReport],[@oPrintSetup],;
	// 					[cPrinter],[lServer],[lPDFAsPNG],[lRaw],[lViewPDF],[nQtdCopy]) --> oPrinter
    oPrinter := FWMSPrinter():New(cFilePrintert,nDevice,lAdjustToLegacy,,lDisableSetup)

    oPrinter:SetResolution(72)
    oPrinter:SetPortrait()
    oPrinter:SetPaperSize(DMPAPER_A4)
    oPrinter:SetMargin(60,60,60,60) //-nEsquerda, nSuperior, nDireita, nInferior
    oPrinter:cPathPDF := "c:\temp\" //-Caso seja utilizada impressão em IMP_PDF
    
	::ImpCabec_EcoRelVend()
	::impCliente_EcoRelVend()
	::CalcVolumes(@nFardos,@aNFSerie,@nBags)
	::impVendas_EcoRelVend(@nFardos,@aNFSerie,@nBags)
	::impMotor_EcoRelVend()
	::impObsFim_EcoRelVend(nFardos,aNFSerie,nBags)
	::impFoto_EcoRelVend()	

	oPrinter:EndPage()
    // oPrinter:Print()	//-Envia o relatório para impressora
	oPrinter:Preview()	//-Envia o relatório para tela

	FreeObj(oPrinter)
	oPrinter := Nil

Return lRet

/*
	Metodo responsável por imprimi o cabecalho
	//-Bloco 1 - Logo, Endereço Eco Primos, etc
*/
Method ImpCabec_EcoRelVend() class EcoRelVend
	local cLogo := GetNewPar("ZZ_LOGOEMP","") //Imagem dentro do SYSTEM
	local nRecuo := 0075
	
	cLogo := iif(!Empty(cLogo), Alltrim(cLogo), "D:\iCloud\OneDrive\_GitHub_\Totvs-Protheus\fGeeker\eco-primos\eco-primos-desenv\Faturamento\Imagens\logo-eco_primos.jpg")
	
	oPrinter:StartPage()

	oPrinter:SayBitmap(nLinha-0010,aColImp[01]-0030,cLogo,100,100)

	nLinha += 0020
	oPrinter:Say(nLinha,aColImp[04] - nRecuo,"RAZÃO SOCIAL: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[07] - nRecuo,SM0->M0_NOMECOM,oFont10)

	oPrinter:Say(nLinha,aColImp[17],"AGENDAMENTO: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[20], ( ::cAlias1Q )->Z99_COD,oFont10)

	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[04] - nRecuo,"CNPJ: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[07] - nRecuo,Transform(SM0->M0_CGC,"@R 99.999.999/9999-99"),oFont10)

	oPrinter:Say(nLinha,aColImp[17],"PEDIDO: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[20], ( ::cAlias1Q )->Z99_PEDIDO,oFont10)
	
	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[04] - nRecuo,"ENDEREÇO: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[07] - nRecuo,SM0->M0_ENDENT,oFont10)

	oPrinter:Say(nLinha,aColImp[17],"DATA: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[20],DTOC(STOD((::cAlias1Q)->Z99_DATA)),oFont10)	//-DTOC(dDatabase)	

	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[04] - nRecuo,"CIDADE: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[07] - nRecuo,SM0->M0_CIDENT,oFont10)

	oPrinter:Say(nLinha,aColImp[17],"HORA: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[20],(::cAlias1Q)->(Z99_HORA),oFont10)	//-Time()

	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[04] - nRecuo,"FONE: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[07] - nRecuo,Transform(SM0->M0_TEL,"@R (99) 9999-9999"),oFont10)
	
	If ( ::cAlias1Q )->Z96_TPPES == 'M'
		oPrinter:Say(nLinha,aColImp[17],"PESAGEM MANUAL ",oFont10N)
	else
		oPrinter:Say(nLinha,aColImp[17],"PESAGEM ELETRÔNICA ",oFont10N)
	endif
	
	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[04] - nRecuo,"WWW.ECOPRIMOS.COM.BR ",oFont10N)

	nLinha += 0010
	oPrinter:Line(nLinha-2,aColImp[01]-0015,nLinha-2,aColImp[22])
	oPrinter:Line(nLinha,aColImp[01]-0015,nLinha,aColImp[22])

Return

/*
	Metodo responsável por imprimir o corpo - cliente
	//-Bloco 2 - Informações do cliente
*/
method impCliente_EcoRelVend() class EcoRelVend
	local a1Area := GetArea()

	dbSelectArea("SA1")
	dbSetOrder(1)
	dbSeek(xFilial("SA1")+(::cAlias1Q)->(Z99_CLIENT+Z99_LOJA),.F.)

	nLinha += 0020
	oPrinter:Say(nLinha,aColImp[01],"CÓDIGO: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[03],SA1->A1_COD,oFont10)

	// oPrinter:Say(nLinha,aColImp[02],"RAZÃO SOCIAL: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[05],Alltrim(SA1->A1_NOME),oFont10)

	oPrinter:Say(nLinha,aColImp[15] - 0050,"FANTASIA: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[17] - 0050,Alltrim(SA1->A1_NREDUZ),oFont10)

	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[01],"ENDEREÇO: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[03],Alltrim(SA1->A1_END),oFont10)

	oPrinter:Say(nLinha,aColImp[13],"CIDADE: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[15],Alltrim(SA1->A1_MUN),oFont10)

	oPrinter:Say(nLinha,aColImp[19],"UF: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[20],SA1->A1_EST,oFont10)

	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[01],"BAIRRO: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[03],SA1->A1_BAIRRO,oFont10)

	oPrinter:Say(nLinha,aColImp[13],"CEP: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[15],SA1->A1_CEP,oFont10)

	nLinha += 0010
	oPrinter:Say(nLinha,aColImp[01],"CNPJ: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[03],Transform(SA1->A1_CGC,"@R 99.999.999/9999-99"),oFont10)

	oPrinter:Say(nLinha,aColImp[08] - 0030,"IE/RG: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[10] - 0030,SA1->A1_CGC,oFont10)

	oPrinter:Say(nLinha,aColImp[13],"FONE: ",oFont10N)
	oPrinter:Say(nLinha,aColImp[15],"("+AllTrim(SA1->A1_DDD)+") "+Alltrim(SA1->A1_TEL),oFont10)

	nLinha += 0010
	oPrinter:Line(nLinha-2,aColImp[01]-0015,nLinha-2,aColImp[22])
	oPrinter:Line(nLinha,aColImp[01]-0015,nLinha,aColImp[22])

	RestArea(a1Area)
Return

/*
	Metodo responsável por imprimir dados das vendas
	//-Bloco 3 - Informações sobre a venda
*/
method impVendas_EcoRelVend(nFardos,aNFSerie,nBags) class EcoRelVend
	local a1Area	:= GetArea()
	local cProd1	:= ""
	local nPesoLiq	:= 0
	local nPrecoUn  := 0
	local nPrecoTo  := 0
	local cxFilial  := ""
	local cxNota    := ""
	local cxSerie   := ""
	local cxCliente := ""
	local cxLoja    := ""
	local cxItem    := ""
	local cxProdCod := ""
	local cFardoChv := ""

	default nFardos  := 0
	default nBags	 := 0
	default aNFSerie := {}

	dbSelectArea("SB1")
	dbSetOrder(1)
	dbSelectArea("SD2")
	dbSetOrder(1)
	dbSelectArea("SC6")
	dbSetOrder(1)

	nLinha += 0020
	oPrinter:Say(nLinha,aColImp[09], "TICKET DE VENDA", oFont16N)

	nLinha += 0010
	//-Box(<nRow>,<nCol>,<nBottom>,<nRight>,[cPixel])
	oPrinter:Box(nLinha-00,aColImp[01]-15,205,550,)

	nLinha += 0010
/*
	oPrinter:Say(nLinha,aColImp[01],"PRODUTO "	,oFont10N)
	oPrinter:Say(nLinha,aColImp[07],"BRUTO "	,oFont10N)
	oPrinter:Say(nLinha,aColImp[09],"TARA "		,oFont10N)
	oPrinter:Say(nLinha,aColImp[11],"DESC.KG "	,oFont10N)
	oPrinter:Say(nLinha,aColImp[13],"LIQUIDO "	,oFont10N)
	oPrinter:Say(nLinha,aColImp[15],"PREÇO "	,oFont10N)
	oPrinter:Say(nLinha,aColImp[17],"UN "		,oFont10N)
	oPrinter:Say(nLinha,aColImp[18],"TOTAL R$ "	,oFont10N)
	oPrinter:Say(nLinha,aColImp[20],"HORA "		,oFont10N)
*/
	oPrinter:Say(nLinha,aColImp[01]-5,"PRODUTO "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[07]-10,"CAÇAMBA "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[09]-10,"P.BRUTO "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[11]-10,"TARA "		,oFont09N)
	oPrinter:Say(nLinha,aColImp[12]-5,"DESC.KG "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[14]-5,"LIQUIDO "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[16]-5,"PREÇO "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[18]-5,"UN "		,oFont09N)
	oPrinter:Say(nLinha,aColImp[19]-5,"TOTAL R$ "	,oFont09N)
	oPrinter:Say(nLinha,aColImp[21]-5,"HORA "		,oFont09N)

	nLinha += 0010

	//-Imprime os produtos da venda...
	dbSelectArea( ::cAlias1Q )
	While !Eof()

		/*
		//-Soma o Fardo apenas uma vez !!
		if cFardoChv <> (::cAlias1Q)->(Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM+Z98_PRODUT)
			cFardoChv := (::cAlias1Q)->(Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM+Z98_PRODUT)
			nFardos += ( ::cAlias1Q )->Z98_FARDO
			nBags	+= ( ::cAlias1Q )->Z98_BAG
		endif
		*/

		cxFilial  := ( ::cAlias1Q )->Z96_FILIAL
		cxNota    := ( ::cAlias1Q )->Z98_NUMNF
		cxSerie   := ( ::cAlias1Q )->Z98_SERNF
		cxCliente := ( ::cAlias1Q )->Z99_CLIENT
		cxLoja    := ( ::cAlias1Q )->Z99_LOJA
		cxItem    := ( ::cAlias1Q )->Z96_ITEM
		cxProdCod := ( ::cAlias1Q )->Z98_PRODUT

		if !Empty( ( ::cAlias1Q )->Z98_NUMNF )
			if ( aScan( aNFSerie, { |x| x == ( ( ::cAlias1Q )->Z98_NUMNF + "/" + ( ::cAlias1Q )->Z98_SERNF ) } ) == 0 )
				aAdd( aNFSerie, ( ( ::cAlias1Q )->Z98_NUMNF+"/"+ ( ::cAlias1Q )->Z98_SERNF ))
			endif
		endif

		nPesoLiq := (::cAlias1Q)->Z96_PESOL // -(::cAlias1Q)->Z98_TARA -(::cAlias1Q)->Z96_DESKG)
		cProd1   := (::cAlias1Q)->Z98_PRODUT +Alltrim(Posicione("SB1",1,xFilial("SB1")+((::cAlias1Q)->Z98_PRODUT),"B1_DESC"))

		

		If SC6->(DBSeek(xFilial("SC6")+( ::cAlias1Q )->Z99_PEDIDO+alltrim(cxItem)+cxProdCod))

			nPrecoUn := SC6->C6_PRCVEN
			nPrecoTo := SC6->C6_PRCVEN * nPesoLiq
			
		endif
		/*
		SD2->( DbSetOrder(3) ) // D2_FILIAL+D2_DOC+D2_SERIE+D2_CLIENTE+D2_LOJA+D2_COD+D2_ITEM
		If SD2->( DbSeek(cxFilial + cxNota + cxSerie + cxCliente + cxLoja + cxProdCod + cxItem ))
			nPrecoUn := SD2->D2_PRCVEN
			nPrecoTo := SD2->D2_PRCVEN * nPesoLiq
		EndIf
		*/
		nLinha   += 0010
/*
		oPrinter:Say( nLinha, aColImp[01], Alltrim(cProd1)                                     , oFont10 )
		oPrinter:Say( nLinha, aColImp[07], Transform(( ::cAlias1Q )->Z96_PESO , "@E 999,999.9"), oFont10 )
		oPrinter:Say( nLinha, aColImp[09], Transform(( ::cAlias1Q )->Z98_TARA , "@E 999,999.9"), oFont10 )
		oPrinter:Say( nLinha, aColImp[11], Transform(( ::cAlias1Q )->Z96_DESKG, "@E 999,999.9"), oFont10 )
		oPrinter:Say( nLinha, aColImp[13], Transform(nPesoLiq,"@E 999,999.9")                  , oFont10 )
		oPrinter:Say( nLinha, aColImp[15], Transform(nPrecoUn,"@E 999,999.99")                 , oFont10 )
		oPrinter:Say( nLinha, aColImp[17], "KG"                                                , oFont10 )
		oPrinter:Say( nLinha, aColImp[18], Transform(nPrecoTo,"@E 999,999.99")                 , oFont10 )
		oPrinter:Say( nLinha, aColImp[20], ( ::cAlias1Q )->Z99_HORA                            , oFont10 )
*/
		oPrinter:Say( nLinha, aColImp[01]-5, Alltrim(cProd1)                                     , oFont09 )
		oPrinter:Say( nLinha, aColImp[07]-10, (::cAlias1Q)->Z97_NUMCAC							   , oFont09 )
		oPrinter:Say( nLinha, aColImp[09]-20, Transform((::cAlias1Q)->Z96_PESO   , "@E 9,999,999.999"), oFont09 )
		oPrinter:Say( nLinha, aColImp[11]-20, Transform((::cAlias1Q)->Z96_TARA   , "@E 9,999,999.999"), oFont09 )	//-->Z98_TARA
		oPrinter:Say( nLinha, aColImp[12]-15, Transform((::cAlias1Q)->Z96_DESKG  , "@E 9,999,999.999"), oFont09 )	//-->Z96_DESKG
		oPrinter:Say( nLinha, aColImp[14]-15, Transform(nPesoLiq,"@E 9,999,999.999")                  , oFont09 )
		oPrinter:Say( nLinha, aColImp[16]-5, Transform(nPrecoUn,"@E 999,999.99")                 , oFont09 ) 
		oPrinter:Say( nLinha, aColImp[18]-5, "KG"                                                , oFont09 )
		oPrinter:Say( nLinha, aColImp[19]-5, Transform(nPrecoTo,"@E 999,999.99")                 , oFont09 )
		oPrinter:Say( nLinha, aColImp[21]-5, (::cAlias1Q)->Z96_HORA                              , oFont09 )


		cBalanc := (::cAlias1Q)->Z96_USRPES
		cPlaca  := Alltrim(Posicione("DA3",1,xFilial("DA3")+((::cAlias1Q)->Z97_PLACA),"DA3_PLACA"))
		cMotori := Alltrim((::cAlias1Q)->Z97_NOMMOT)	//--Z97_CODMOT
		nTotLiq += nPesoLiq
		cTransp := Alltrim((::cAlias1Q)->Z97_DESCTR)	//--Z97_TRANSP
		nVlrTot += nPrecoTo
		
		//-Acrescenta a Observaçao apenas uma vez !!
		iF !Empty((self:cAlias1Q)->OBSERV) .And. aScan(aNFObs, { |x| x == (::cAlias1Q)->OBSERV } ) == 0
			AAdd( aNFObs, (::cAlias1Q)->OBSERV )
		endif

		(::cAlias1Q)->( dbSkip() )
	EndDo
	(::cAlias1Q)->( dbGoTop() )

	nLinha += 0010
	oPrinter:Line( nLinha - 2, aColImp[01] - 0015, nLinha - 2, aColImp[22] )
	oPrinter:Line( nLinha    , aColImp[01] - 0015, nLinha    , aColImp[22] )


	RestArea(a1Area)
Return

method CalcVolumes(nFardos,aNFSerie,nBags) class EcoRelVend
Local cAliasZ97 := GetNextAlias()
Local cQuery    := " "

			cQuery :=        "													 						        "
			cQuery += CRLF + " SELECT SUM(Z97_FARDO) AS FARDO, SUM(Z97_BAG) AS BAG, SUM(Z97_TRBAG) AS TRBAG     "
			cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 				 						        "
			cQuery += CRLF + " WHERE											 						        "
			cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'							 				        "
			cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                 						        "

			TcQuery cQuery New Alias (cAliasZ97)

			If !empty((cAliasZ97)->FARDO) .Or. !empty((cAliasZ97)->BAG) .Or. !empty((cAliasZ97)->TRBAG)

				nFardos := (cAliasZ97)->FARDO
				nBags	:= (cAliasZ97)->BAG

			endif

            
            if( Select (cAliasZ97) > 0 )
                (cAliasZ97) ->( DbCloseArea() )
            endIf

return 


/*
	Metodo responsável por imprimir dados do Motorista
	//-Bloco 4 - Informações sobre a balança, caminhao, totais
*/
method impMotor_EcoRelVend() class EcoRelVend
	local axUserData := {}
	local cxUsername := ""

	PswOrder(2)                 // Coloca a busca em ordem de "nome", que na verdade é o login do usuário
	PswSeek(cBalanc, .T.)       // Realiza a busca
	axUserData := PswRet(1)[1]  // Array com os dados do usuário
	cxUsername := axUserData[4] // 1- ID | 2- login | 4- Nome Completo

	nLinha += 0020

	oPrinter:Say( nLinha, aColImp[01]       , "BALANCEIRO: "                    , oFont10N)
	oPrinter:Say( nLinha, aColImp[05] - 0020, cxUsername                        , oFont10 )
	oPrinter:Say( nLinha, aColImp[08]       , "PLACA: "                         , oFont10N)
	oPrinter:Say( nLinha, aColImp[13] - 0070, cPlaca                            , oFont10 )
	oPrinter:Say( nLinha, aColImp[17] - 0020, "TOTAL LÍQ. (QTD): "              , oFont10N)
	oPrinter:Say( nLinha, aColImp[20]       , Transform(nTotLiq,"@E 9,999,999.999"), oFont10 )

	nLinha += 0010

	oPrinter:Say( nLinha, aColImp[01]       , "CLASSIFICADO POR: "              , oFont10N)
	oPrinter:Say( nLinha, aColImp[05] - 0020, ""                                , oFont10 )
	oPrinter:Say( nLinha, aColImp[08]       , "MOTORISTA: "                     , oFont10N)
	oPrinter:Say( nLinha, aColImp[13] - 0070, cMotori                           , oFont10 )
	oPrinter:Say( nLinha, aColImp[17] - 0020, ""                                , oFont10N)
	oPrinter:Say( nLinha, aColImp[20]       , ""                                , oFont10N)

	nLinha += 0010

	oPrinter:Say( nLinha, aColImp[01]       , "IMPRESSO POR: "                  , oFont10N)
	oPrinter:Say( nLinha, aColImp[05] - 0020, USRFULLNAME( __cUserID )          , oFont10 )
	oPrinter:Say( nLinha, aColImp[08]       , "FRETE POR CONTA: "               , oFont10N)
	oPrinter:Say( nLinha, aColImp[13] - 0050, ""                                , oFont10N)
	oPrinter:Say( nLinha, aColImp[17] - 0020, ""                                , oFont10N)
	oPrinter:Say( nLinha, aColImp[20]       , ""                                , oFont10N)

	nLinha += 0010

	oPrinter:Say( nLinha, aColImp[01]       , ""                                , oFont10N)
	oPrinter:Say( nLinha, aColImp[05] - 0020, ""                                , oFont10N)
	oPrinter:Say( nLinha, aColImp[08]  		, "TRANSP: "                        , oFont10N)
	oPrinter:Say( nLinha, aColImp[13] - 0070, cTransp                           , oFont10 )
	oPrinter:Say( nLinha, aColImp[17] - 0020, "VALOR TOTAL (R$):"               , oFont10N)
	oPrinter:Say( nLinha, aColImp[20]       , Transform(nVlrTot,"@E 999,999.99"), oFont10 )

	nLinha += 0010

	oPrinter:Line( nLinha - 2, aColImp[01] - 0025, nLinha - 2, aColImp[22] )
	oPrinter:Line( nLinha    , aColImp[01] - 0025, nLinha    , aColImp[22] )
Return

/*
	Metodo responsável por imprimir observaçoes finais
	//-Bloco 5 - Informações sobre dados adicionais
*/
method impObsFim_EcoRelVend(nFardos,aNFSerie,nBags) class EcoRelVend
	local nX

	default nFardos  := 0
	default nBags	 := 0
	default aNFSerie := {}

	nLinha += 0020

	oPrinter:Say( nLinha, aColImp[01], "EMPRESA COM BALANÇA ELETRÔNICA AUTOMATIZADA ", oFont10N )
	oPrinter:Say( nLinha, aColImp[14], "NOTA(S) FISCAL(IS): "                        , oFont10N )

	For nX := 1 to Len( aNFSerie )
		oPrinter:Say( nLinha, aColImp[17] + 0020, aNFSerie[nX], oFont10N )
		if nX < Len( aNFSerie )
			nLinha += 0010
		endif
	Next nX

	nLinha += 0020

	oPrinter:Say(nLinha,aColImp[01],Alltrim(Str(nFardos))+" - FARDOS "               , oFont10 )
	oPrinter:Say(nLinha,aColImp[04],Alltrim(Str(nBags)) + " - BAGS "                 , oFont10 )

	nLinha += 0010

	oPrinter:Line( nLinha - 2, aColImp[01] - 0015, nLinha - 2, aColImp[22] )
	oPrinter:Line( nLinha    , aColImp[01] - 0015, nLinha    , aColImp[22] )

	nLinha += 0020

	oPrinter:Say( nLinha, aColImp[01], "OBSERVAÇÃO NOTA(S) FISCAL(IS): ", oFont10N )

	For nX := 1 to Len( aNFObs )
		nLinha += 0010
		oPrinter:Say( nLinha, aColImp[01], aNFObs[nX], oFont10 )

		if nX < Len( aNFObs )
			nLinha += 0010
		endif
	Next nX

	nLinha += 0010

	oPrinter:Line( nLinha - 2, aColImp[01] - 0015, nLinha - 2, aColImp[22] )
	oPrinter:Line( nLinha    , aColImp[01] - 0015, nLinha    , aColImp[22] )

Return

/*
	Metodo responsável por imprimir observaçoes finais
	//-Bloco 5 - Informações sobre dados adicionais
*/
method impFoto_EcoRelVend() class EcoRelVend
Local nColum := 50
	 DbSelectArea("ZG9")
	 DbSetOrder(3)

	If ZG9->(DbSeek(xFilial("ZG9")+Z99->Z99_COD))
		
		while ZG9->(!Eof())

				If nColum < 599
					oPrinter:SayBitmap(nLinha+0050,aColImp[01]+ nColum  ,ZG9->ZG9_ANEXO,100,100)

					nColum += 0300
				else

					if nColum = 650

						oPrinter:SayBitmap(nLinha+0250,aColImp[01]+50 ,ZG9->ZG9_ANEXO,100,100)

					else

						oPrinter:SayBitmap(nLinha+0250,aColImp[01]+ 0350  ,ZG9->ZG9_ANEXO,100,100)

					endif

					nColum += 0300

				endif

			ZG9->(DbSkip())

		Enddo

	endif

return
