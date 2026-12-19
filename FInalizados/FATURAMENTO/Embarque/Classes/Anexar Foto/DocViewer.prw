#include "TOTVS.ch"
#include "topconn.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} T_TESTE3
Funcao para executar os testes
@type function 
@version 1.0 
@author Geeker Company  
@since 19/06/2021
/*/
user function ANEXDOC()
	Private cCadastro 	:= "Visualizador de Documento"

		oDocViewer  := DocViewer():new()

		oDocViewer:start("AG", Z99->Z99_COD,"Anexo AG")

return

/*/{Protheus.doc} T_TESTE2
Funcao para executar sem tela
@type function
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
user function T_TESTE2()
	Local oDocViewer

	PREPARE ENVIRONMENT EMPRESA '01' FILIAL "0101" MODULO "FATURAMENTO"

	MsgInfo("OK")
	oDocViewer  := DocViewer():new()
	
	oDocViewer:start("AG", Z99->Z99_COD,"Anexo AG")
	
	MsgInfo("FIM")

	RESET ENVIRONMENT
return

/*/{Protheus.doc} DocViewer
Classe para visualizar do documento
@type class
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Class DocViewer From LongClassName
	Data cTipo
	Data cChave
	Data cTitulo
	Data nLimiteAnexo

	Data oDocViewerBLL

	data lInclui
	data lVisualiza
	data lAltera
	data lExcluir
	data lPodeExcluir
	data lVldCria

	// public
	Method New()
	Method Start()

	// protected
	Method Visualizar()
	Method Editar()
	Method Salvar()
	Method Adicionar()
	Method Excluir()
	Method LimEspaco()

	// private
	Method FPanel02()
	Method CriaCabec()
	Method Carregar()
	Method Legenda()
EndClass

/*/{Protheus.doc} New
Metodo construtor
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method New(cTipo, cChave) class DocViewer
	Default nLimiteAnexo := -1
	Default cTipo	:= ""
	Default cChave	:= ""
	::oDocViewerBLL	:= DocViewerBLL():New()

	::cTipo			:= cTipo
	::cChave		:= cChave
	::nLimiteAnexo	:= nLimiteAnexo
	::lInclui		:= .T.
	::lVisualiza	:= .T.
	::lAltera		:= .T.
	::lExcluir		:= .T.
	::lPodeExcluir	:= .T.
	::lVldCria		:= .T.
Return

/*/{Protheus.doc} Start
Metodo para iniciar
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Start(cTipo, cChave, cTitulo, nLimiteAnexo) Class DocViewer
	//Declare as variáveis como Private para que elas possam ser utilizadas fora da função principal
	Private oGetDados
	Private aBotoes := {}
	Private aColsEx := {}

	Static oDlg
	Static oBtnExec
	Static oPanel
	Static oBtnCnfrm
	Static oFont
	Static cTitulo

	::cTipo			:= cTipo
	::cChave		:= cChave
	::cTitulo		:= cTitulo
	::nLimiteAnexo	:= nLimiteAnexo

	if( ::lExcluir )
		Aadd( aBotoes, {"", {|| ::Excluir()}, "Excluir", "Excluir" , {|| .T.}} )
	endif

	cTitulo := AllTrim(cTitulo) + ": " + AllTrim(cChave)

	// Exibo apenas os complementos
	DEFINE MSDIALOG oDlg TITLE "Visualizador de Documento" FROM 0,0 TO 480,725 COLORS 0, 16777215 PIXEL STYLE DS_MODALFRAME
	
	oLayer := FWLayer():New()
	oLayer:Init( oDlg, .F. )
	oLayer:AddLine( "LINE02", 95 )
	oLayer:AddCollumn( "BOX02", 100,, "LINE02" )
	oLayer:AddWindow( "BOX02", "PANEL02", cTitulo, 80, .F.,,, "LINE02" )

	oGetDados := ::FPanel02( oLayer:GetWinPanel( "BOX02", "PANEL02", "LINE02" ) )

	oFont := TFont():New('Arial',,-11,.T.)

	oPanel := TPanel():New(30,0,'',oDlg,, .T., .T.,, ,415,20,.T.,.T. )
	
	if(::lVisualiza)
		@003,012 BUTTON "Visualizar" SIZE 060, 015 PIXEL OF oPanel ACTION (::Visualizar())
	endIf
	if(::lAltera)
		@003,090 BUTTON "Editar" SIZE 060, 015 PIXEL OF oPanel ACTION (::Editar())
	endif
	@003,168 BUTTON "Exportar" SIZE 060, 015 PIXEL OF oPanel ACTION (::Salvar())
	if(::lInclui)
		@003,246 BUTTON "Adicionar" SIZE 060, 015 PIXEL OF oPanel ACTION (::Adicionar())
	endIf

	ACTIVATE MSDIALOG oDlg ON INIT (EnchoiceBar(oDlg,{|| oDlg:End() },{|| oDlg:End()},,aBotoes,/*NrEG*/,/*VALIAS*/,.F.,.F.,.F.,.F.,.F.,"TITULO"), oPanel:Align := CONTROL_ALIGN_BOTTOM) CENTERED

Return

/*/{Protheus.doc} FPanel02
Metodo para o paniel
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method FPanel02( oPanel ) Class DocViewer
	Local aaCampos  	:= {} //Variável contendo o campo editável no Grid
	Private oLista                    //Declarando o objeto do browser
	Private aCabecalho  := {}         //Variavel que montará o aHeader do grid

	//chamar a função que cria a estrutura do aHeader
	::CriaCabec()

	//Monta o browser com inclusão, remoção e atualização
	//oLista := MsNewGetDados():New( 053, 078, 415, 775, GD_INSERT+GD_DELETE+GD_UPDATE, "AllwaysTrue", "AllwaysTrue", "AllwaysTrue", aACampos,1, 999, "AllwaysTrue", "", "AllwaysTrue", oPanel, aCabecalho, aColsEx)
	oLista := MsNewGetDados():New( 053, 078, 200, 300, , "AllwaysTrue", "AllwaysTrue", "AllwaysTrue", aaCampos,1, 999, "AllwaysTrue", "", "AllwaysTrue", oPanel, aCabecalho, aColsEx)

	//Carregar os itens que irão compor o conteudo do grid
	::Carregar()

	//Alinho o grid para ocupar todo o meu formulário
	oLista:oBrowse:Align := CONTROL_ALIGN_ALLCLIENT

	//Ao abrir a janela o cursor está posicionado no meu objeto
	oLista:oBrowse:SetFocus()

	//Crio o menu que irá aparece no botão Ações relacionadas
	Aadd(aBotoes,{"NG_ICO_LEGENDA", {||::Legenda()},"Legenda","Legenda"})

Return oLista

/*/{Protheus.doc} Carregar
Metodo para carregar
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Carregar(nTipo) Class DocViewer
	Local nI
	Local aItens	:=	{}
	Default nTipo	:= 1

	aItens			:= ::oDocViewerBLL:Carregar(::cTipo, ::cChave)

	aColsEx := {}
	For nI := 1 to Len(aItens)
		AAdd(aColsEx,{})
		AAdd(aColsEx[nI], Cores(aItens[nI]))
		AEval(aItens[nI], {|x| AAdd(aColsEx[nI], x)},/*nStart*/,/*nCount*/)
		AAdd(aColsEx[nI], .F.)
	Next nI

	If nTipo <> 1
		//Setar array do aCols do Objeto.
		oGetDados:SetArray(aColsEx,.T.)

		//Atualizo as informações no grid
		oGetDados:Refresh()
	Else
		//Setar array do aCols do Objeto.
		oLista:SetArray(aColsEx,.T.)

		//Atualizo as informações no grid
		oLista:Refresh()
	EndIf
Return

/*/{Protheus.doc} Cores
Metodo para retornar o anexo
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Static Function Cores(aItem)
	Local cTipoArq		:= Lower(SubStr(AllTrim(aItem[3]), RAt(".", aItem[3]) + 1))
	Local aResources	:= GetResources()

	Do Case
	Case cTipoArq $ 'jpg,jpeg,png,bmp'
		oDocumento := LoadBitmap(aResources, "ANEX_IMAGEM")
	Case cTipoArq $ 'pdf'
		oDocumento := LoadBitmap(aResources, "ANEX_PDF")
	Case cTipoArq $ 'xls,xlsx,csv'
		oDocumento := LoadBitmap(aResources, "ANEX_PLANILHA")
	Case cTipoArq $ 'doc,docx'
		oDocumento := LoadBitmap(aResources, "ANEX_DOC")
	Case cTipoArq $ 'zip,rar,7zip,gzip'
		oDocumento := LoadBitmap(aResources, "ANEX_WINRAR")
	OtherWise
		oDocumento := LoadBitmap(aResources, "ANEX_DESCONH")
	EndCase

Return oDocumento

/*/{Protheus.doc} CriaCabec
Metodo para criacao do cabecalho o documento
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method CriaCabec() Class DocViewer
	Local cCampos	:= "ZG9_TITULO/ZG9_OBS/ZG9_ANEXO/ZG9_DTCRI/ZG9_USR/"
	Local aCampos	:= StrTokArr(cCampos, "/")
	Local nI

	// Incluo um ícone na primeira coluna do cabeçalho
	Aadd(aCabecalho, {;
						"",;		//X3Titulo()
						"IMAGEM",;  //X3_CAMPO
						"@BMP",;	//X3_PICTURE
						3,;			//X3_TAMANHO
						0,;			//X3_DECIMAL
						".F.",;		//X3_VALID
						"",;		//X3_USADO
						"C",;		//X3_TIPO
						"",; 		//X3_F3
						"V",;		//X3_CONTEXT
						"",;		//X3_CBOX
						"",;		//X3_RELACAO
						"",;		//X3_WHEN
						"V"})		//

	For nI := 1 to Len(aCampos)
		DbSelectArea("SX3")
		DbSetOrder(2)
		If DbSeek(aCampos[nI])
			Aadd(aCabecalho, {;
								X3_TITULO,;		//X3Titulo()
								X3_CAMPO,;  	//X3_CAMPO
								X3_PICTURE,;	//X3_PICTURE
								X3_TAMANHO,;	//X3_TAMANHO
								X3_DECIMAL,;	//X3_DECIMAL
								X3_VALID,;		//X3_VALID
								X3_USADO,;		//X3_USADO
								X3_TIPO,;		//X3_TIPO
								X3_F3,;			//X3_F3
								X3_CONTEXT,;	//X3_CONTEXT
								X3_CBOX,;		//X3_CBOX
								X3_RELACAO,;	//X3_RELACAO
								".F."})			//X3_WHEN
		EndIf
	Next nI
Return

/*/{Protheus.doc} Adicionar
Metodo para adicionar o documento
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Adicionar() Class DocViewer
	Local aPergs   := {}
	Local cTitulo  		:= Space(100)//Space(TamSX3('G9_TITULO')[01])
	Local cObservacao  	:= Space(100)//Space(TamSX3('G9_TITULO')[01])
	Local cArquivo  	:= Space(100)
	Local dData			:= Date()
	Local cUser			:= CUSERNAME
	Local nResultado	:= 0
	Local lCopia, cNomeArq, cDiretorio, cDestino, cArqAux, aArquivos, nI
	Local nI

	If ::nLimiteAnexo > 0 .And. ::nLimiteAnexo <= Len(oGetDados:aCols)
		MsgInfo("Quantidade total de documentos excedeu o limite máx. de " + cValToChar(::nLimiteAnexo) + " documento(s).")
		Return
	EndIf

    cArqAux := cGetFile( 'Arquivo PNG|*.png', 'Seleção de arquivos', 0, 'C:\', .T., GETF_LOCALHARD + GETF_LOCALFLOPPY + GETF_NETWORKDRIVE + GETF_MULTISELECT, .F., .T. )
						  
	aArquivos := StrTokArr(cArqAux,'|')

	Do Case
		Case Len(aArquivos) == 0
		Case Len(aArquivos) == 1			
			cDestino		:= ::oDocViewerBLL:Destino(, ::cTipo, ::cChave)
			cNomeArq		:= SubStr(cArqAux, RAt("\", cArqAux) + 1)		
			cDiretorio		:= Left(cArqAux, RAt("\", cArqAux))

			// aAdd(aParamBox,{1,"Data"  ,Ctod(Space(8)),"","","","",50,.F.}) // Tipo data
			// Tipo 1 -> MsGet()
			//           [2]-Descricao
			//           [3]-String contendo o inicializador do campo
			//           [4]-String contendo a Picture do campo
			//           [5]-String contendo a validacao
			//           [6]-Consulta F3
			//           [7]-String contendo a validacao When
			//           [8]-Tamanho do MsGet
			//           [9]-Flag .T./.F. Parametro Obrigatorio ?
			aAdd(aPergs, {1, "Título",		cTitulo,	  "",             ".T.",        "", ".T.", 80,  .T.})
			aAdd(aPergs, {1, "Observacao",  cObservacao,  "",             ".T.",        "", ".T.", 80,  .F.})
			aAdd(aPergs, {1, "Arquivo",		cNomeArq,	  "",             ".T.",        "", ".F.", 80,  .T.})
			aAdd(aPergs, {1, "Criador",		cUser,		  "",             ".T.",        "", ".F.", 80,  .F.})
			aAdd(aPergs, {1, "Data Criação",dData,		  "",             ".T.",        "", ".F.", 80,  .F.})

			If ParamBox(aPergs, "Novo Documento")
				cTitulo			:= MV_PAR01
				cObservacao		:= MV_PAR02

				MsgRun("Adicionando arquivo " + cNomeArq, "Copiando....",{|| CursorWait(), nResultado:=::oDocViewerBLL:Salvar(cNomeArq, cDiretorio, cDestino, ::cTipo, ::cChave) ,CursorArrow()})
				If nResultado <> 0
					MsgInfo("Não foi possível enviar o arquivo. Por favor, tente novamente mais tarde.", "Erro " + StrZero(nResultado, 4))
				Else
					::oDocViewerBLL:Adicionar(::cTipo, ::cChave, cTitulo, cObservacao, cDestino + "\" + cNomeArq)
					MsgInfo("Documento adicionado com sucesso", "Documento adicionado")
					::Carregar(2)
				Endif
			EndIf

		OtherWise
			nTotalSucesso := 0
			nTotalErro  := 0
			For nI := 1 to Len(aArquivos)
				cDestino		:= ::oDocViewerBLL:Destino(, ::cTipo, ::cChave)
				cArquivo		:= AllTrim(aArquivos[nI])
				cNomeArq		:= SubStr(cArquivo, RAt("\", cArquivo) + 1)
				cDiretorio		:= ::LimEspaco( Left(cArquivo, RAt("\", cArquivo)) )
				cTitulo			:= SubStr(cNomeArq, 1, Rat(".",cNomeArq) - 1)
				cObservacao		:= ""

				MsgRun("Adicionando arquivo " + cNomeArq, "Copiando....",{|| CursorWait(), nResultado:=::oDocViewerBLL:Salvar(cNomeArq, cDiretorio, cDestino, ::cTipo, ::cChave) ,CursorArrow()})
				
				If nResultado <> 0
					nTotalErro++
				Else
					::oDocViewerBLL:Adicionar(::cTipo, ::cChave, cTitulo, cObservacao, cDestino + "\" + cNomeArq)
					nTotalSucesso++
				Endif
			Next nI

			If nTotalSucesso > 0
				MsgInfo(cValToChar(nTotalSucesso) + " documento(s) de " + cValToChar(Len(aArquivos)) + " adicionado(s) com sucesso", "Documento(s) adicionado(s)")
			Else
				MsgInfo("Não foi possível enviar o arquivo. Por favor, tente novamente mais tarde.", "Erro " + StrZero(nResultado, 4))
			EndIf
			::Carregar(2)
	EndCase
Return

/*/{Protheus.doc} Visualizar
Metodo para visualizar o documento
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Visualizar() Class DocViewer
	Local cDestino		:= GetTempPath(.T.)
	Local nResultado	:= 0
	Local cArquivo, cNomeArq, cDiretorio, cId

	If Len(oGetDados:aCols) == 0
		MsgInfo("Nenhum documento selecionado", "Atenção")
		Return
	EndIf

	cId	  		:= AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][7])//"texto.txt"
	cArquivo  	:= oGetDados:aCols[oGetDados:oBrowse:nAt][4]//"texto.txt"

	cDiretorio  := ::LimEspaco( AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][8]) )
	cNomeArq  	:= AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][9])

	MsgRun("Abrindo arquivo " + cNomeArq, "Copiando....",{|| CursorWait(), nResultado:=::oDocViewerBLL:Salvar(cNomeArq, cDiretorio, cDestino, ::cTipo, ::cChave, cId) ,CursorArrow()})
	If nResultado <> 0
		MsgInfo("Não foi possível visualizar o arquivo. Por favor, tente novamente mais tarde.", "Erro " + StrZero(nResultado, 4))
	Else
		cNomeArq := ::oDocViewerBLL:NomeArquivo(cNomeArq, cId)
		
		nRet := ShellExecute("open", cNomeArq, "", cDestino, 1)

		//Se houver algum erro
		If nRet <= 32
			MsgInfo("Não foi possível abrir o arquivo " + cDestino + cNomeArq + ".", "Atenção")
		EndIf
	EndIf
Return

/*/{Protheus.doc} Editar
Metodo para editar o documento
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Editar() Class DocViewer
	Local aPergs   := {}
	Local cTitulo, cObservacao, dData, cUser, cId
	Local cArquivo, cNomeArq
	Local dData, cUser, cId

	If Len(oGetDados:aCols) == 0
		MsgInfo("Nenhum documento selecionado", "Atenção")
		Return
	EndIf

	cTitulo  		:= oGetDados:aCols[oGetDados:oBrowse:nAt][2]//"TITULO"//Space(TamSX3('G9_TITULO')[01])
	cObservacao  	:= oGetDados:aCols[oGetDados:oBrowse:nAt][3]//"OBSERVACAO"//Space(TamSX3('G9_TITULO')[01])
	cArquivo  		:= oGetDados:aCols[oGetDados:oBrowse:nAt][4]//"texto.txt"
	dData			:= oGetDados:aCols[oGetDados:oBrowse:nAt][5]
	cUser			:= oGetDados:aCols[oGetDados:oBrowse:nAt][6]
	cId				:= oGetDados:aCols[oGetDados:oBrowse:nAt][7]
	cNomeArq		:= SubStr(cArquivo, RAt("\", cArquivo) + 1)

	// aAdd(aParamBox,{1,"Data"  ,Ctod(Space(8)),"","","","",50,.F.}) // Tipo data
	// Tipo 1 -> MsGet()
	//           [2]-Descricao
	//           [3]-String contendo o inicializador do campo
	//           [4]-String contendo a Picture do campo
	//           [5]-String contendo a validacao
	//           [6]-Consulta F3
	//           [7]-String contendo a validacao When
	//           [8]-Tamanho do MsGet
	//           [9]-Flag .T./.F. Parametro Obrigatorio ?
	aAdd(aPergs, {1, "Título",  	cTitulo,	  "",             ".T.",        "", ".T.", 80,  .T.})
	aAdd(aPergs, {1, "Observacao",  cObservacao,  "",             ".T.",        "", ".T.", 80,  .F.})
	aAdd(aPergs, {1, "Arquivo",  	cNomeArq,	  "",             ".T.",        "", ".F.", 80,  .T.})
	aAdd(aPergs, {1, "Criador",  	cUser,		  "",             ".T.",        "", ".F.", 80,  .F.})
	aAdd(aPergs, {1, "Data Criação",dData,		  "",             ".T.",        "", ".F.", 80,  .F.})

	If ParamBox(aPergs, "Editar Documento")
		::oDocViewerBLL:Editar(::cTipo, ::cChave, cId, MV_PAR01, MV_PAR02)
		MsgInfo("Documento editado com sucesso", "Documento editado")
		::Carregar(2)
	EndIf
Return

/*/{Protheus.doc} Excluir
Metodo para excluir
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Excluir() Class DocViewer
	Local cUser			:= Lower(Lower(cUsername))
	Local nExclusao		:= 0
	Local cId, cCriador, cNomeArq, cArquivo

	If Len(oGetDados:aCols) == 0
		MsgInfo("Nenhum documento selecionado", "Atenção")
		Return
	EndIf

	cId				:= oGetDados:aCols[oGetDados:oBrowse:nAt][7]
	cCriador		:= Lower(AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][6]))
	cArquivo		:= AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][4])
	cDiretorio  	:= ::LimEspaco( AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][8]) )
	cNomeArq  		:= AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][9])
			
	if( ::lVldCria )
		If cUser <> cCriador
			MsgBox("Apenas usuários criadores podem realizar essa operação. Por favor, selecione outro documento.")
			Return
		EndIf
		
	elseIf( !::lPodeExcluir )
		MsgBox("Usuário sem permissõa para realizar essa operação.")
		Return		
	endIf

	If MsgYesNo("Deseja realmente excluir o documento '" + cNomeArq + "'? Essa operação não pode ser desfeita.", "Atenção")
		nExclusao := ::oDocViewerBLL:Excluir(::cTipo, ::cChave, cId, cNomeArq, cDiretorio, cId)
		If nExclusao == 0
			MsgInfo("Documento excluído com sucesso", "Documento excluído")
			::Carregar(2)
		Else
			MsgInfo("Não foi possível excluir o documento. Por favor, tente novamente mais tarde).", "Erro " + StrZero(nExclusao, 4))
		EndIf
	EndIf
Return

/*/{Protheus.doc} Salvar
Metodo para salvar o documento
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Salvar() Class DocViewer
	Local cMask 		:= ""		//"XLS (*.XLS) | *.XLS"
	Local cTitle 		:= "Salvar em"//"Selecione o arquivo"
	Local nMask 		:= 1
	Local cDir 			:= "C:\"	//SubStr(cTemp, 1, AT("\AppData", cTemp)) + "desktop"
	Local lSave	 		:= .F.
	Local nOpc			:= nOR(GETF_LOCALHARD, GETF_LOCALFLOPPY, GETF_RETDIRECTORY)
	Local lServer		:= .F.
	Local nResultado	:= 0
	Local cArquivo, cNomeArq, cDestino, cId

	If Len(oGetDados:aCols) == 0
		MsgInfo("Nenhum documento selecionado", "Atenção")
		Return
	EndIf

	cDestino := cGetFile(cMask, cTitle, nMask, cDir, lSave, nOpc, lServer)

	If Len(cDestino) == 0
		Return
	EndIf

	cId	  		:= oGetDados:aCols[oGetDados:oBrowse:nAt][7]
	cArquivo  	:= oGetDados:aCols[oGetDados:oBrowse:nAt][4]//"texto.txt"
	
	cDiretorio  := ::LimEspaco( AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][8]) )
	cNomeArq  	:= AllTrim(oGetDados:aCols[oGetDados:oBrowse:nAt][9])

	MsgRun("Salvando arquivo " + cNomeArq, "Copiando....",{|| CursorWait(), nResultado:=::oDocViewerBLL:Salvar(cNomeArq, cDiretorio, cDestino, ::cTipo, ::cChave, cId) ,CursorArrow()})
	If nResultado <> 0
		MsgInfo("Não foi possível salvar o arquivo. Por favor, tente novamente mais tarde.", "Erro " + StrZero(nResultado, 4))
	Else
		nRet := ShellExecute("open", "explorer.exe", "/select," + cDestino + ::oDocViewerBLL:NomeArquivo(cNomeArq, cId), "", 1)

		//Se houver algum erro
		If nRet <= 32
			MsgInfo("Não foi possível abrir o diretório " + cDestino + ".", "Atenção")
		EndIf
	Endif
Return

/*/{Protheus.doc} Legenda
Metodo para legenda
@type method
@version 1.0
@author Geeker Company
@since 19/06/2021
/*/
Method Legenda() Class DocViewer
	Local aLegenda 	:= {}

	AADD(aLegenda,{"ANEX_IMAGEM"	,"   Arquivos de imagem (*.jpg,*.jpeg,*.png,*.bmp)" })
	AADD(aLegenda,{"ANEX_PDF"		,"   Arquivos PDF (*.pdf)" })
	AADD(aLegenda,{"ANEX_PLANILHA"	,"   Arquivos de planilha (*.xls,*.xlsx,*.csv)" })
	AADD(aLegenda,{"ANEX_DOC"		,"   Arquivos Word (*.doc,*.docx)" })
	AADD(aLegenda,{"ANEX_WINRAR"	,"   Arquivos comprimidos (*.zip,*.rar,*.7zip,*.gzip)" })
	AADD(aLegenda,{"ANEX_DESCONH"	,"   Arquivo desconhecido" })

	BrwLegenda("Legenda", "Legenda", aLegenda)
Return Nil


/*/{Protheus.doc} LimEspaco
Funcao para retirar os espacos
@author Fabio Hayama
@since 05/11/2020
@version 1.0
/*/
Method LimEspaco( cTitulo ) Class DocViewer
    local nPosEsp := 0

    cTitulo := Alltrim(cTitulo)
    
    while( .T. )        
        nPosEsp := At( " ", cTitulo)

        if( nPosEsp <= 0 )
            exit
        else
            cTitulo :=  SubStr( cTitulo, 1                      , At( " ", cTitulo) - 1) +;
                        SubStr( cTitulo, At( " ", cTitulo) + 1  , Len( cTitulo ) )
        endIf
    end

return cTitulo
