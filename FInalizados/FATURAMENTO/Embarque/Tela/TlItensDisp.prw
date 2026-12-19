#include 'protheus.ch'
#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

#define   ENTER chr(13) + chr(10)

/*/{Protheus.doc} TlItensDisp
Chama a tela de itens disponivel para embarque

@author Geeker Company - David de Oliveira
@since 13/03/2023
@version 1.0
/*/
user function TlItensDisp()
	local oTlItensDisp 	:= TlItensDisp():new()

	oTlItensDisp:exec()
return

/*/{Protheus.doc} TlItensDisp
Tela para selecionar itens ao embarque.

@author Geeker Company - David de Oliveira
@since 13/03/2023
@version 1.0
/*/
	class TlItensDisp

		data OPC_TUDO
		data OPC_NADA
		data OPC_INVERTE
		data OPC_COFIRMA

		data oDlg
		data oBrwTela
		data aPosObj
		data aSize

		data oFnt19
		data oFnt15

		data aDados
		data cAliasSC9

		data oDados
		data oExecItensDisp

		data cFil
		data cPedido
		data cCliente
		data cLoja
		data cItem
		data cProduto
		data nQtd
		data nQtdEnt
		data nQtdPrev
		data cNomCli
		data cDescProd
		data cTpTransp
		data dDtAgenda
		data cEmbarque

		data cErro
		data lOk

		data cPerg
		data ClienteDe
		data ClienteAte
		data LojaDe
		data LojaAte
		data PedidoDe
		data PedidoAte


		method new() constructor


		method vldManRegis()
		method qrySC9_TlItensDisp()
		method setDados_TlItensDisp()
		method setByAlias_TlItensDisp()
		method getInfo_TlItensDisp()
		method comit_TlItensDisp()
		method filtro_TlItensDisp()
		method pergunte_filtro()



		method marcaOLabId()
		method marcaAmostra()
		method selTudo()
		method sohCarga()
		method editaDados()
		method brwTela()
		method brwCarga()
		method montaTela()
		method marcaBrw()
		method getTamTela()
		method exec()
		method vldMark()
		method UpdateBrw()



	endclass

/*/{Protheus.doc} new
Metodo construtor
@author Geeker Company - David de Oliveira
@since 13/03/2023
@version 1.0
/*/
method new() class TlItensDisp

	::OPC_TUDO		:= 1
	::OPC_NADA		:= 2
	::OPC_INVERTE	:= 3
	::OPC_COFIRMA	:= 4

	::oDlg 			:= nil
	::oBrwTela		:= nil
	::oExecItensDisp:= nil
	::aPosObj		:= {}
	::aSize 		:= nil
	::aDados		:= {}
	::cAliasSC9		:= GetNextAlias()

	::cFil			:= ""
	::cPedido   	:= ""
	::cCliente  	:= ""
	::cLoja     	:= ""
	::cItem     	:= ""
	::cProduto  	:= ""
	::nQtd			:= ""
	::nQtdEnt		:= ""
	::nQtdPrev		:= ""
	::cNomCli		:= ""
	::cDescProd 	:= ""
	::cTpTransp		:= ""
	::dDtAgenda		:= ctod("")
	::cEmbarque		:= ""

	::cErro			:= ""
	::lOk			:= .T.

	::cPerg			:= "TLITENSDISP"
	::ClienteDe     := ""
	::ClienteAte    := ""
	::LojaDe		:= ""
	::LojaAte		:= ""
	::PedidoDe	    := ""
	::PedidoAte	    := ""
	::LojaDe		:= ""

return

/*/{Protheus.doc} exec
Metodo principal para execução das sequencia de métodos

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method exec() class TlItensDisp

	if(Empty(::cErro))

		::filtro_TlItensDisp()

	endIf

	if(Empty(::cErro))
		MsAguarde({|| ::cErro := ::getInfo_TlItensDisp()}			, 'Aguarde...', 'Buscando informações...')
	endIf

	if(Empty(::cErro))
		MsAguarde({|| ::cErro := ::getTamTela()}		, 'Aguarde...', 'Montando a tela - parte 01...')
	endIf

	if(Empty(::cErro))
		MsAguarde({|| ::cErro := ::montaTela()}		, 'Aguarde...', 'Montando a tela - parte 02...')
	endIf

	if(Empty(::cErro))
		MsAguarde({|| ::cErro := ::vldManRegis()}		, 'Aguarde...', 'Validando registros...')
	endIf


	if(!Empty(::cErro))
		Aviso("Primos - Operação inválida", ::cErro, {"OK"}, 3, FunDesc())
	endIf

return ::cErro

/*/{Protheus.doc} getTamTela
Busca o tamanho para dimensionamento de tela

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method getTamTela() class TlItensDisp
	local aObjects 	:= {}

	::aSize := MsAdvSize(.F.)

	AAdd(aObjects, { 100, 94, .T., .T.})
	AAdd(aObjects, { 100, 06, .T., .T.})

	aInfo   	:= {::aSize[ 1 ], ::aSize[ 2 ], ::aSize[ 3 ], ::aSize[ 4 ], 3, 3, .T.}
	::aPosObj 	:= MsObjSize(aInfo, aObjects, .T.)
return

/*/{Protheus.doc} montaTela
Monta a tela para escolher os itens dos dados apresentados

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method montaTela() class TlItensDisp

	DEFINE MSDIALOG ::oDlg TITLE "Itens Disponiveis p/ Agendamento" FROM ::aSize[7],0  TO ::aSize[6],::aSize[5] COLORS 0, 16777215 PIXEL

	::brwTela()
	::selTudo(::OPC_NADA)
	//::editaDados()

	@ ::aPosObj[2,1] + 3, 070 BUTTON oButCan PROMPT "Sair"	 	   		SIZE 057, 014 OF ::oDlg ACTION (iif(MsgYesNo("Deseja sair do agendamento?"), (cRet := "Processo finalizado", ::oDlg:End() ),))	PIXEL
	@ ::aPosObj[2,1] + 3, 190 BUTTON oButCan PROMPT "Agendamento"   		SIZE 057, 014 OF ::oDlg ACTION (Processa( { || ::comit_TlItensDisp(::OPC_COFIRMA) }	, 'Validando marcações.','Aguarde...',.F.))		PIXEL

	ACTIVATE MSDIALOG ::oDlg CENTERED

return

/*/{Protheus.doc} brwTela
Browse mostrando os itens de pedidos liberados

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method brwTela() class TlItensDisp

	@ ::aPosObj[1][1], ::aPosObj[1][2] LISTBOX ::oBrwTela;
		Fields HEADER "","Filial","Cod.Cli","Loja","Nome Cliente","Pedido","Item","Cod.Produto","Produto","Quantidade","Qtde. Entregue","Qtde. Prevista Carregamento";
		SIZE ::aPosObj[1][4], ::aPosObj[1][3]-30 OF ::oDlg PIXEL ColSizes 50,50

	::sohCarga()

	::oBrwTela:bLDblClick	:= {|| iif(::vldMark(),;
		(::marcaBrw(),);
		,)}

return

/*/{Protheus.doc} vldMark
Valida a marcação do browse

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method vldMark() class TlItensDisp
	local lRet     := .T.
	local nx
	local cPedido  := ""
	local nQtdPrev := 0
	local nSaldo   := 0

	for nx :=1 to len(::aDados)

		if ::aDados[nx]:lOK

			cPedido := ::aDados[nx]:cPedido

		endif

	next nx

	if empty(cPedido)

		lRet := .T.
	else
		if ::aDados[::oBrwTela:nAt]:cPedido !=  cPedido

			lRet := .F.

		endif
	endif

	If lRet .and. ::oBrwTela:nColPos == 12 // Se estiver editando a Coluna 12 (Qtde. Prevista Carregamento)
		nSaldo := (::aDados[::oBrwTela:nAt]:nQtd - ::aDados[::oBrwTela:nAt]:nQtdEnt)
		GetQtdePrevista(@lRet,@nQtdPrev,nSaldo)
		If lRet
			::aDados[::oBrwTela:nAt]:NQTDPREV := nQtdPrev
		EndIf
	EndIf

return lRet

/*/{Protheus.doc} marcaBrw
Marca os browse

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method marcaBrw() class TlItensDisp

	::aDados[::oBrwTela:nAt]:lOK := !::aDados[::oBrwTela:nAt]:lOK

	::marcaOLabId(::aDados[::oBrwTela:nAt]	, ::aDados[::oBrwTela:nAt]:lOK)
	::marcaAmostra(::aDados[::oBrwTela:nAt]	, ::aDados[::oBrwTela:nAt]:lOK)
return

/*/{Protheus.doc} marcaBrw
Marca os browse

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method marcaOLabId(oDadMark, lMark) class TlItensDisp
	local nI := 1

	for nI := 1 to Len(::aDados)
		if(!Empty(::aDados[nI]:cPedido) .AND. Alltrim(::aDados[nI]:cProduto) == Alltrim(oDadMark:cPedido))
			::aDados[nI]:lOK := lMark
		endIf
	next

	::oBrwTela:DrawSelect()
	::oBrwTela:Refresh()

return

/*/{Protheus.doc} marcaAmostra
Marca o browse com as mesmas amostras

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method marcaAmostra(oDadMark, lMark) class TlItensDisp
	local nI := 1
/*
	for nI := 1 to Len(::aDados)
		if(!Empty(::aDados[nI]:cNumAmostra) .AND. Alltrim(::aDados[nI]:cNumAmostra) == Alltrim(oDadMark:cNumAmostra))
			::aDados[nI]:lOK := lMark
		endIf	 
	next
	
	::oBrwTela:DrawSelect()
	::oBrwTela:Refresh()
*/
return

/*/{Protheus.doc} sohCarga
Realiza a carga dos movimentos

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method sohCarga() class TlItensDisp
	local oOk := LoadBitmap( GetResources(), "LBOK")
	local oNo := LoadBitmap( GetResources(), "LBNO")

	::oBrwTela:SetArray(::aDados)

	::oBrwTela:bLine := {|| {;
		iif(::aDados[::oBrwTela:nAt]:lOK,oOk,oNo),;
		::aDados[::oBrwTela:nAt]:cFil,;
		::aDados[::oBrwTela:nAt]:cCliente,;
		::aDados[::oBrwTela:nAt]:cLoja,;
		::aDados[::oBrwTela:nAt]:cNomCli,;
		::aDados[::oBrwTela:nAt]:cPedido,;
		::aDados[::oBrwTela:nAt]:cItem,;
		::aDados[::oBrwTela:nAt]:cProduto,;
		::aDados[::oBrwTela:nAt]:cDescProd,;
		Transform(::aDados[::oBrwTela:nAt]:nQtd , "@E 9,999,999.999"),;
		Transform(::aDados[::oBrwTela:nAt]:nQtdEnt , "@E 9,999,999.999"),;
		Transform(::aDados[::oBrwTela:nAt]:nQtdPrev , "@E 9,999,999.999")}}

return

/*/{Protheus.doc} vldManRegis
Validação da gravação dos dados

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method vldManRegis() class TlItensDisp
	local cRet := ""

return cRet


/*/{Protheus.doc} selTudo
Seleciona tudo no browse

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method selTudo(nOpc) class TlItensDisp
	local nI 		:= 1
	local cRet 		:= ""
	local aOLabId 	:= {}
	//local lErro		:= .F.
	//local cRetItem	:= ""

	ProcRegua(Len(::aDados))

	for nI := 1 to Len(::aDados)
		IncProc('Validando dados ' + CValToChar(nI) + "/" + CValToChar(Len(::aDados)))

		if(nOpc == ::OPC_TUDO)

			if(Empty(cRet))
				::aDados[nI]:lOK := .T.
			endIf

		elseif(nOpc == ::OPC_NADA)
			::aDados[nI]:lOK := .F.

		elseif(nOpc == ::OPC_INVERTE)

			if(AScan(aOLabId, { |x| Alltrim(x) ==  Alltrim(::aDados[nI]:cOLabId)}) <= 0)
				if(!::aDados[nI]:lOK)

					if(Empty(cRet) )
						::aDados[nI]:lOK := .T.
					endIf

				else
					::aDados[nI]:lOK := .F.
				endif

				AAdd(aOLabId, ::aDados[nI]:cOLabId)

				::marcaOLabId(::aDados[nI], ::aDados[nI]:lOK)
			endif
		endIf
	next

return

/*/{Protheus.doc} getInfo_TlItensDisp
Busca as informações

@author Geeker
@since 15/03/2023
@version 1.0
/*/
method getInfo_TlItensDisp() class TlItensDisp

	if(Empty(::cErro))
		::qrySC9_TlItensDisp()
	endIf

	if (Empty(::cErro))

		while !((::cAliasSC9))->(Eof())

			if(Empty(::cErro))
				::setDados_TlItensDisp()
			endIf
			(::cAliasSC9)->(DbSkip())
		endDo

		if(Select(::cAliasSC9) > 0)
			(::cAliasSC9)->(DbCloseArea())
		endIf

	endif

return ::cErro

/*/{Protheus.doc} setDados_TlItensDisp
Metodo para montar objeto que sera utilizado no browser

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method setDados_TlItensDisp() class TlItensDisp

	oTlItensDisp	:= NIL
	oTlItensDisp	:= TlItensDisp():new()

	oTlItensDisp:setByAlias_TlItensDisp(::cAliasSC9)

	AAdd(::aDados, oTlItensDisp)

return

/*/{Protheus.doc} qrySC9_TlItensDisp
Metodo para executar query ZAG

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method qrySC9_TlItensDisp() class TlItensDisp
	local cQuery 	:= ""
	local xLibEmb	:= GetMv("MV_XLIBEMB")

	cQuery += CRLF + "  SELECT * " + CRLF										    						
	cQuery += CRLF + "  FROM "+ RetSqlName("SC5") +" SC5 " + CRLF                   						

	cQuery += CRLF + "  INNER JOIN "+ RetSqlName("SC6") +" SC6 " + CRLF              						
	cQuery += CRLF + "  ON 1 = 1 " + CRLF                                          						
	cQuery += CRLF + "  	AND SC5.C5_FILIAL = SC6.C6_FILIAL " + CRLF                 						
	cQuery += CRLF + "  	AND SC5.C5_NUM = SC6.C6_NUM " + CRLF  
	
	cQuery += CRLF + "  INNER JOIN "+ RetSqlName("SC9") +" SC9 " + CRLF              						
	cQuery += CRLF + "  ON 1 = 1" + CRLF                       						
	cQuery += CRLF + "  	AND SC6.C6_FILIAL = SC9.C9_FILIAL " + CRLF                       						
	cQuery += CRLF + "  	AND SC6.C6_NUM = SC9.C9_PEDIDO " + CRLF                       						
	cQuery += CRLF + "  	AND SC6.C6_PRODUTO = SC9.C9_PRODUTO " + CRLF                      					
	cQuery += CRLF + "  	AND SC6.C6_ITEM = SC9.C9_ITEM " + CRLF                      					
                     								"
	cQuery += CRLF + "  WHERE 1 = 1 " + CRLF                                               						
	cQuery += CRLF + "  	AND SC9.C9_FILIAL  = '"+ xFilial("SC9")+"' " + CRLF      						
	cQuery += CRLF + "      AND SC9.C9_XEMBARQ = '' " + CRLF													
	cQuery += CRLF + "      AND SC9.C9_BLCRED  = '' " + CRLF													
	cQuery += CRLF + "      AND SC9.C9_CLIENTE BETWEEN '"+::ClienteDe+"' AND '"+::ClienteAte+"' " + CRLF		
	cQuery += CRLF + "      AND SC9.C9_LOJA    BETWEEN '"+::LojaDe+"'    AND '"+::LojaAte+"' " + CRLF		
	cQuery += CRLF + "      AND SC9.C9_PEDIDO  BETWEEN '"+::PedidoDe+"'  AND '"+::PedidoAte+"' " + CRLF		

	if xLibEmb

		cQuery += CRLF + "      AND SC5.C5_XLIBEMB = 'S' " + CRLF											

	endif

	cQuery += CRLF + "      AND SC9.D_E_L_E_T_ = '' " + CRLF       	                						
	cQuery += CRLF + "      AND SC5.D_E_L_E_T_ = '' " + CRLF       	                						
	cQuery += CRLF + "      AND SC6.D_E_L_E_T_ = '' " + CRLF      	                						
	cQuery += CRLF + "      ORDER BY  C9_PEDIDO, C9_ITEM " + CRLF   	                						

	::cAliasSC9 := GetNextAlias()

	TcQuery cQuery New Alias (::cAliasSC9)

	If empty((::cAliasSC9)->C9_PEDIDO)
		::cErro:="Não há itens liberados para agendamento"
	endif

return ::cErro

/*/
	@author Geeker setByAlias_TlItensDisp
	@since 07/07/2017
	@version 1.0

/*/
method setByAlias_TlItensDisp(cAliasSC9)  class TlItensDisp

	::cFil		:= (cAliasSC9)->C9_FILIAL
	::cPedido   := (cAliasSC9)->C9_PEDIDO
	::cCliente  := (cAliasSC9)->C9_CLIENTE
	::cNomCli	:= Posicione("SA1",1,xFilial("SA1") +(cAliasSC9)->C9_CLIENTE+(cAliasSC9)->C9_LOJA , "A1_NREDUZ" )
	::cDescProd := Posicione("SB1", 1, xFilial("SB1") +(cAliasSC9)->C9_PRODUTO, "B1_DESC")
	::cLoja     := (cAliasSC9)->C9_LOJA
	::cItem     := (cAliasSC9)->C9_ITEM
	::cProduto  := (cAliasSC9)->C9_PRODUTO
	::nQtd		:= (cAliasSC9)->C9_QTDLIB
	::nQtdEnt	:= (cAliasSC9)->C6_QTDENT
	::nQtdPrev  := 0

return

method comit_TlItensDisp() class TlItensDisp

	::oExecItensDisp 		:= ExecItensDisp():new_ExecItensDisp()

	::oExecItensDisp:aDados       := ::aDados

	::oExecItensDisp:manregis_ExecItensDisp()

	::oDlg:End()

	//::UpdateBrw()

return

/*/
	filtro_ExecItensDisp
	@author Geeker
	@since 22/03/2017
	@version 1.0
/*/
method filtro_TlItensDisp() class TlItensDisp

	if(::pergunte_filtro())
		::ClienteDe  := MV_PAR01
		::ClienteAte := MV_PAR02
		::LojaDe	 := MV_PAR03
		::LojaAte    := MV_PAR04
		::PedidoDe	 := MV_PAR05
		::PedidoAte  := MV_PAR06
	else
		::cErro := "Cancelado pelo usuário"
	endIf

return

/*/
	pergunte_filtro
	@author Geeker
	@since 22/03/2017
	@version 1.0
/*/
method pergunte_filtro() class TlItensDisp
	local aParamBox := {}

	AAdd(aParamBox,{1,"Cliente De "		,Space(TamSX3("A1_COD")		[1])	,,"","SA1"	,"",TamSX3("A1_COD")		[1]	,.F.})
	AAdd(aParamBox,{1,"Cliente Até "	,Space(TamSX3("A1_COD")		[1])	,,"","SA1"	,"",TamSX3("A1_COD")		[1]	,.F.})
	AAdd(aParamBox,{1,"Loja De "		,Space(TamSX3("A1_LOJA")	[1])	,,"","SA1"	,"",TamSX3("A1_COD")		[1]	,.F.})
	AAdd(aParamBox,{1,"Loja Até "	    ,Space(TamSX3("A1_LOJA")	[1])	,,"","SA1"	,"",TamSX3("A1_COD")		[1]	,.F.})
	AAdd(aParamBox,{1,"Pedido De "		,Space(TamSX3("C5_NUM")		[1])	,,"","SC5"	,"",TamSX3("C5_NUM")		[1]	,.F.})
	AAdd(aParamBox,{1,"Pedidoe Até "	,Space(TamSX3("C5_NUM")		[1])	,,"","SC5"	,"",TamSX3("C5_NUM")		[1]	,.F.})

return ParamBox(aParamBox, "Complemento Agendamento",,,,,,,,::cPerg,.T.,.T.)

/*/{Protheus.doc} vldMark
Valida a marcação do browse
@author Geeker Company - David de Oliveira
@since 22/03/2023
@version 1.0
/*/
method UpdateBrw() class TlItensDisp

	::aDados := {}

	::getInfo_TlItensPesagem()

	::sohCarga()

	::selTudo(::OPC_NADA)

	::oBrwTela:Refresh()


return


/*/{Protheus.doc} sohCarga
Realiza a carga dos movimentos

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method editaDados() class TlItensDisp
	local oOk := LoadBitmap( GetResources(), "LBOK")
	local oNo := LoadBitmap( GetResources(), "LBNO")

	::oBrwTela:SetArray(::aDados)

	::oBrwTela:bLine := {|| {;
		iif(::aDados[::oBrwTela:nAt]:lOK,oOk,oNo),;
		::aDados[::oBrwTela:nAt]:cFil,;
		::aDados[::oBrwTela:nAt]:cCliente,;
		::aDados[::oBrwTela:nAt]:cLoja,;
		::aDados[::oBrwTela:nAt]:cNomCli,;
		::aDados[::oBrwTela:nAt]:cPedido,;
		::aDados[::oBrwTela:nAt]:cItem,;
		::aDados[::oBrwTela:nAt]:cProduto,;
		::aDados[::oBrwTela:nAt]:cDescProd,;
		Transform(::aDados[::oBrwTela:nAt]:nQtd , "@E 9,999,999.999"),;
		Transform(::aDados[::oBrwTela:nAt]:nQtdEnt , "@E 9,999,999.999"),;
		Transform(::aDados[::oBrwTela:nAt]:nQtdPrev , "@E 9,999,999.999")}}

return

/*/{Protheus.doc} GetQtdePrevista
Funcao para informar a Quantidade Prevista Carregamento.
@type function
@author Cristiano Pedroni
@since 13/02/2025
@version 1.0
@return nQtdPrev,lRet
/*/
Static Function GetQtdePrevista(lRet,nQtdPrev,nSaldo)

	Local oFont, oDlg, oMGet, oBtn, oSay
	Local cTitulo     := "Carregamento"
	Local lQtdeValida := .F.

	While !(lQtdeValida)
		nQtdPrev := 0
		oFont := TFont():New( "Arial Narrow",0,-27,,.T.,0,,700,.F.,.F.,,,,,, )
		DEFINE MsDialog oDlg From 153,180 To 230,395 Title cTitulo Pixel Style DS_MODALFRAME // Cria Dialog sem o botão de Fechar.
		oMGet := TGet():New(007,040,bSetGet(nQtdPrev),oDlg,070,010,'@E 999,999.999',,CLR_BLACK,CLR_WHITE,advfont,,,.T.,"",,,.F.,.F.,,.F.,.F.,,"nQtdPrev",,)
		oSay  := TSay():New(007,005,{|| "Qtde. Prevista:"},oDlg,,advfont,,,,.T.)
		oBtn  := TButton():New(025, 035,"Confirma",oDlg,{||lRet := ValidaQtdeDigitada(oDlg,nQtdPrev,nSaldo),oDlg:End()},045,012,,advfont,,.T.)
		oDlg:lEscClose := .F.
		oDlg:lCentered := .T.
		oDlg:Activate(,,,.T.)

		If lRet
			lQtdeValida := .T.
		Else
			Loop
		Endif

	EndDo

Return(nQtdPrev,lRet)

/*/{Protheus.doc} ValidaQtdeDigitada
Funcao para validar a quantidade prevista de carregamento.
@type function
@author Cristiano Pedroni
@since 13/02/2025
@version 1.0
@return lRet
/*/
Static Function ValidaQtdeDigitada(oDlg,nQtdPrev,nSaldo)

	Local lRet    := .T.
	Local cMensagem := ""
	Local cTitulo := "Valida Quantidade"

	If (nQtdPrev > 0) .and. (nSaldo < nQtdPrev)
		cMensagem += "A quantidade digitada é menor que o saldo do item do pedido de venda! Saldo do Pedido: " + cValtoChar(nSaldo) + ENTER
		cMensagem += "Favor digitar uma quantidade válida ou zero para continuar."
		FWAlertWarning(cMensagem,cTitulo)
		lRet := .F.
	Else
		oDlg:End()
	Endif

Return(lRet)
