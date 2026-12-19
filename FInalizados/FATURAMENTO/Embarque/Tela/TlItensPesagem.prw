#include 'protheus.ch'
#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} TlItensPesagem
Chama a tela de itens disponivel para embarque
@author Geeker Company - Johny Wendel 
@since 13/03/2023
@version 1.0
/*/
user function TlItensPesagem()
	local oTlItensPesagem 	:= TlItensPesagem():new()

	oTlItensPesagem:exec()
return

/*/{Protheus.doc} TlItensPesagem
Tela para selecionar itens ao embarque.
@author Geeker Company - Johny Wendel 
@since 13/03/2023
@version 1.0
/*/
class TlItensPesagem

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
    data cAliasZ97
	data cAliasZ96

    data oDados
    data oExecItensDisp
	data oExecPesagem

    data cFil
    data cCliente
    data cLoja
    data nQtd
    data cNomCli
    data cDescProd
    data cTpTransp
    data dDtAgenda
    data cEmbarque
	data cCodCac
	

    data cCodigo
    data cItem
    data cProduto
    data nPeso
    data cPedido
    data nBAG
    data nFardo
    data nTara
    data cNumnf
    data cSerieNF
    data nDescontoKG
    data ndescontope

    data cErro
    data lOk

    data cPerg
    data ClienteDe
    data ClienteAte
    data PedidoDe
    data PedidoAte

    method new() constructor

    method vldManRegis()
    method qryZ97_TlItensPesagem()
    method setDados_TlItensPesagem()
    method setByAlias_TlItensPesagem()
    method getInfo_TlItensPesagem()
	method vldEmbarque()
	method FinalizaP()
	method TPesagem()

    method marcaOLabId()
    method marcaAmostra()
    method selTudo()
    method sohCarga()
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
@author Geeker Company - Johny Wendel 
@since 13/03/2023
@version 1.0
/*/
method new() class TlItensPesagem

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
	::cAliasZ97		:= GetNextAlias()
	::cAliasZ96		:= GetNextAlias()

	::cFil			:= ""
	::cPedido   	:= ""
	::cCliente  	:= ""
	::cLoja     	:= ""

	::cProduto  	:= ""
	::nQtd			:= ""
	::cNomCli		:= ""
	::cDescProd 	:= ""
	::cTpTransp		:= ""
	::dDtAgenda		:= ctod("")
	::cEmbarque		:= ""

	::cCodigo       := ""
	::cItem         := ""
	::cProduto	    := ""
	::nPeso         := 0
	::cPedido       := ""
	::nBAG          := 0
	::nFardo        := 0
	::nTara         := 0
	::cNumnf        := 0
	::cSerieNF      := ""
	::nDescontoKG   := 0
	::ndescontope   := 0
	::cCodCac		:= ""
	::cErro			:= ""
	::lOk			:= .T.

	::cPerg			:= "TlItensPesagem"
	::ClienteDe     := ""
	::ClienteAte    := ""
	::PedidoDe	    := ""
	::PedidoAte	    := ""

return

/*/{Protheus.doc} exec
Metodo principal para execução das sequencia de métodos
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method exec() class TlItensPesagem

	if(Empty(::cErro))
		MsAguarde({|| ::cErro := ::vldEmbarque()}		, 'Aguarde...', 'Validando registros...')
	endIf

	if(Empty(::cErro))
		MsAguarde({|| ::cErro := ::getInfo_TlItensPesagem()}			, 'Aguarde...', 'Buscando informações...')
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
		Aviso("Eco Primos - Operação inválida", ::cErro, {"OK"}, 3, FunDesc())
	endIf

return ::cErro

/*/{Protheus.doc} vldEmbarque
Valida agendamento
@author Geeker Company - David de Olvieira
@since 22/03/2023
@version 1.0
/*/
method vldEmbarque() class TlItensPesagem

		if	Z99->Z99_STATUS = 'EA'
			::cErro += 'Agendamento sem aferição de entrada'
		endif

		if	Z99->Z99_STATUS = 'DC'
			::cErro += 'Agendamento sem carregamento'
		endif

		if	ALLTRIM(Z99->Z99_STATUS) = 'F'
			::cErro += 'Agendamento faturado'
		endif



return ::cErro

/*/{Protheus.doc} getTamTela
Busca o tamanho para dimensionamento de tela
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method getTamTela() class TlItensPesagem
	local aObjects 	:= {}

	::aSize := MsAdvSize(.F.)

	AAdd(aObjects, { 100, 94, .T., .T.})
	AAdd(aObjects, { 100, 06, .T., .T.})

	aInfo   	:= {::aSize[ 1 ], ::aSize[ 2 ], ::aSize[ 3 ], ::aSize[ 4 ], 3, 3, .T.}
	::aPosObj 	:= MsObjSize(aInfo, aObjects, .T.)

return

/*/{Protheus.doc} montaTela
Monta a tela para escolher os itens dos dados apresentados
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method montaTela() class TlItensPesagem

	DEFINE MSDIALOG ::oDlg TITLE "Itens Pesagem" FROM ::aSize[7],0  TO ::aSize[6],::aSize[5] COLORS 0, 16777215 PIXEL

	::brwTela()

	::selTudo(::OPC_NADA)

	@ ::aPosObj[2,1] + 3, 070 BUTTON oButCan PROMPT "Sair"	 	   		SIZE 057, 014 OF ::oDlg ACTION (iif(MsgYesNo("Deseja Sair?"), (cRet := "Processo Finalizado", ::oDlg:End() ),))	PIXEL
	@ ::aPosObj[2,1] + 3, 130 BUTTON oButCan PROMPT "Finaliza Pesagem"    	SIZE 057, 014 OF ::oDlg ACTION (Processa( { || ::FinalizaP(::aDados) 	  }	, 'Finalizando Pesagem.','Aguarde...',.F.))		PIXEL
	@ ::aPosObj[2,1] + 3, 190 BUTTON oButCan PROMPT "Pesagem"   			SIZE 057, 014 OF ::oDlg ACTION (Processa( { || ::TPesagem(::aDados)  }	, 'Validando marcações.','Aguarde...',.F.))		PIXEL

	ACTIVATE MSDIALOG ::oDlg CENTERED

return

/*/{Protheus.doc} brwTela
Browse mostrando os itens de pedidos liberados
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method brwTela() class TlItensPesagem
	
	@ ::aPosObj[1][1], ::aPosObj[1][2] LISTBOX ::oBrwTela;
		Fields HEADER "","Filial","Codigo","Item","Cod Produto","Desc Produto","Caçamba","Peso","Pedido","Bag","Fardo","TaraEmb","Desconto KG","Desconto %";
		SIZE ::aPosObj[1][4], ::aPosObj[1][3]-30 OF ::oDlg PIXEL ColSizes 50,50

	::sohCarga()

	::oBrwTela:bLDblClick	:= {|| iif(::vldMark(),;
		(::marcaBrw(),);
		,)}

return

/*/{Protheus.doc} vldMark
Valida a marcação do browse
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method vldMark() class TlItensPesagem
	local lRet := .T.
	local cRet := ""
	local nx 

	for nx :=1 to len(::aDados)

		if ::aDados[nx]:lOK .And. !::aDados[::oBrwTela:nAt]:lOK
			lRet :=.F.
			exit
		endif
	next nx

return lRet

/*/{Protheus.doc} vldMark
Valida a marcação do browse
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method TPesagem(aDados) class TlItensPesagem
local nx	
local lRet :=.F.
	for nx :=1 to len(::aDados)

	if  ::aDados[nx]:lOK
			lRet :=.T.
			exit
		endif
	next nx

	if lRet

		U_TPesagem(::aDados)
		::UpdateBrw()

	else
		::cErro := "Selecione algum item"
		Aviso("Eco Primos - Operação inválida", ::cErro, {"OK"}, 3, FunDesc())
	endif

	

return 

/*/{Protheus.doc} vldMark
Valida a marcação do browse
@author Geeker Company - David de Oliveira
@since 22/03/2023
@version 1.0
/*/
method UpdateBrw() class TlItensPesagem

	::aDados := {}

	::getInfo_TlItensPesagem()

	::sohCarga()

	::selTudo(::OPC_NADA)

	::oBrwTela:Refresh()

return 


/*/{Protheus.doc} vldMark
Valida a marcação do browse
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method FinalizaP(aDados) class TlItensPesagem
local oExecPesagem := nil

local nx	
local lRet :=.F.

	for nx :=1 to len(::aDados)

	if  ::aDados[nx]:lOK
			lRet :=.T.
			exit
		endif
	next nx

	if lRet

        oExecPesagem   := ExecPesagem():new_ExecPesagem()

        oExecPesagem:finalizaPesagem_ExecPesagem(aDados)
		
		::cErro := oExecPesagem:cErro
		
		if !empty(::cErro)

			Aviso("Eco Primos - Operação inválida", ::cErro, {"OK"}, 3, FunDesc())

		else

			::UpdateBrw()

		endif

	else

		::cErro := "Selecione algum item"

		Aviso("Eco Primos - Operação inválida", ::cErro, {"OK"}, 3, FunDesc())

	endif

return 

/*/{Protheus.doc} marcaBrw
Marca os browse
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method marcaBrw() class TlItensPesagem

	::aDados[::oBrwTela:nAt]:lOK := !::aDados[::oBrwTela:nAt]:lOK

	::marcaOLabId(::aDados[::oBrwTela:nAt]	, ::aDados[::oBrwTela:nAt]:lOK)
	::marcaAmostra(::aDados[::oBrwTela:nAt]	, ::aDados[::oBrwTela:nAt]:lOK)

return

/*/{Protheus.doc} marcaBrw
Marca os browse
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method marcaOLabId(oDadMark, lMark) class TlItensPesagem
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
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method marcaAmostra(oDadMark, lMark) class TlItensPesagem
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
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method sohCarga() class TlItensPesagem
	local oOk := LoadBitmap( GetResources(), "LBOK")
	local oNo := LoadBitmap( GetResources(), "LBNO")

	::oBrwTela:SetArray(::aDados)

	::oBrwTela:bLine := {|| {;
		iif(::aDados[::oBrwTela:nAt]:lOK,oOk,oNo),;
		::aDados[::oBrwTela:nAt]:cFil        ,;
		::aDados[::oBrwTela:nAt]:cCodigo     ,;
		::aDados[::oBrwTela:nAt]:cItem       ,;
		::aDados[::oBrwTela:nAt]:cProduto	 ,;
		::aDados[::oBrwTela:nAt]:cDescProd	 ,;
		::aDados[::oBrwTela:nAt]:cCodCac	 ,;
		Transform(::aDados[::oBrwTela:nAt]:nPeso  , "@E 9,999,999.999"),;
		::aDados[::oBrwTela:nAt]:cPedido     ,;
		::aDados[::oBrwTela:nAt]:nBAG        ,;
		::aDados[::oBrwTela:nAt]:nFardo      ,;
		::aDados[::oBrwTela:nAt]:nTara		 ,;
		Transform(::aDados[::oBrwTela:nAt]:nDescontoKG  , "@E 9,999,999.999"),;
		::aDados[::oBrwTela:nAt]:ndescontope }}
return

/*/{Protheus.doc} vldManRegis
Validação da gravação dos dados
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method vldManRegis() class TlItensPesagem
return cRet := ""

/*/{Protheus.doc} selTudo
Seleciona tudo no browse
@author Geeker Company - Johny Wendel 
@since 22/03/2023
@version 1.0
/*/
method selTudo(nOpc) class TlItensPesagem
	local nI 		:= 1
	local cRet 		:= ""
	local aOLabId 	:= {}
	local lErro		:= .F.
	local cRetItem	:= ""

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

/*/{Protheus.doc} getInfo_TlItensPesagem
Busca as informações
@author Geeker
@since 22/03/2023
@version 1.0
/*/
method getInfo_TlItensPesagem() class TlItensPesagem
private aPesagens := {}
private nx := 1

		if(Empty(::cErro))
			::qryZ97_TlItensPesagem()
		endIf

		if(Empty(::cErro))
			::setDados_TlItensPesagem()
		endIf

		if(Select(::cAliasZ97) > 0)
			(::cAliasZ97)->(DbCloseArea())
		endIf


return ::cErro

/*/{Protheus.doc} setDados_TlItensPesagem
Metodo para montar objeto que sera utilizado no browser
@author Johny Wendel  - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method setDados_TlItensPesagem() class TlItensPesagem
local nx

	for nx := 1 to len(aPesagens)

		oTlItensPesagem	:= NIL
		oTlItensPesagem	:= TlItensPesagem():new()

		oTlItensPesagem:cFil		    := aPesagens[nx][1]
		oTlItensPesagem:cCodigo       	:= aPesagens[nx][2]
		oTlItensPesagem:cItem         	:= aPesagens[nx][3]
		oTlItensPesagem:cProduto	    := aPesagens[nx][4]
		oTlItensPesagem:cDescProd     	:= Posicione("SB1", 1, xFilial("SB1") +aPesagens[nx][4], "B1_DESC")
		oTlItensPesagem:nPeso         	:= aPesagens[nx][5]
		oTlItensPesagem:cPedido       	:= aPesagens[nx][6]
		oTlItensPesagem:nBAG          	:= aPesagens[nx][7]
		oTlItensPesagem:nFardo        	:= aPesagens[nx][8]
		oTlItensPesagem:nTara		    := aPesagens[nx][9]
		oTlItensPesagem:nDescontoKG		:= aPesagens[nx][10]
		oTlItensPesagem:ndescontope		:= aPesagens[nx][11]
		oTlItensPesagem:cCodCac        	:= aPesagens[nx][12]
		AAdd(::aDados, oTlItensPesagem)
			
	next nx	


return

/*/{Protheus.doc} qryZ97_TlItensPesagem
Metodo para executar query Z97
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method qryZ97_TlItensPesagem() class TlItensPesagem
local cQuery 	:= ""
local cCod 		:= Z99->Z99_COD
local cPedido 	:= Z99->Z99_PEDIDO
Local nPeso		:= 0

		cQuery := 		 "														"
		cQuery += CRLF + "  SELECT *										    "
		cQuery += CRLF + "  FROM "+ RetSqlName("Z98") +" Z98                    "
		cQuery += CRLF + "  INNER JOIN "+ RetSqlName("Z97") +" Z97              "
		cQuery += CRLF + "  ON Z98.Z98_COD = Z97.Z97_COD AND                    "
		cQuery += CRLF + "  Z98.Z98_PRODUT = Z97.Z97_PRODUT AND                 "
		cQuery += CRLF + "  Z98.Z98_ITEM   = Z97_ITEM                           "
		cQuery += CRLF + "  WHERE                                               "
		cQuery += CRLF + "  Z97.Z97_FILIAL  = '"+ xFilial("Z97")+"'     	    "
		cQuery += CRLF + "  AND Z97.Z97_COD  = '"+cCod+"'                       "
		cQuery += CRLF + "  AND (Z97.Z97_FARDO > 0 OR Z97.Z97_BAG > 0)	        "
		cQuery += CRLF + "  AND Z98.Z98_PFIM !='S'      	                    "
		cQuery += CRLF + "  AND Z98.D_E_L_E_T_ = ''       	                    "
		cQuery += CRLF + "  AND Z97.D_E_L_E_T_ = ''       	                    "

		::cAliasZ97 := GetNextAlias()

		TcQuery cQuery New Alias (::cAliasZ97)


		If !(::cAliasZ97)->(Eof())
		
			while !((::cAliasZ97))->(Eof())

			cQuery :=        "													 						"
			cQuery += CRLF + " SELECT SUM(Z96_PESOL) PESOL,SUM(Z96_DESKG) DESKG, SUM(Z96_DESCP) DESCP	"
			cQuery += CRLF + " FROM "+ RetSqlName("Z96") +"	Z96 				 						"
			cQuery += CRLF + " WHERE											 						"
			cQuery += CRLF + " Z96.Z96_COD='"+cCod+"'							 						"
			cQuery += CRLF + " AND Z96.Z96_PEDIDO='"+cPedido+"'					 						"
			cQuery += CRLF + " AND Z96.Z96_PRODUT='"+(::cAliasZ97)->Z97_PRODUT+"'						"
			cQuery += CRLF + " AND Z96.Z96_ITEM='"+(::cAliasZ97)->Z97_ITEM+"'	 						"
			cQuery += CRLF + " AND Z96.Z96_NUMCAC='"+(::cAliasZ97)->Z97_NUMCAC+"'	 					"
			cQuery += CRLF + " AND Z96.D_E_L_E_T_ = ''       	                 						"

		
			::cAliasZ96:= GetNextAlias()

			TcQuery cQuery New Alias (::cAliasZ96)

				If empty((::cAliasZ96)->PESOL)
					nPeso   := 0
					nDescKG := 0
					nDescP  := 0
				else
					nPeso 	:= (::cAliasZ96)->PESOL
					nDescKG := (::cAliasZ96)->DESKG
					nDescP  := (::cAliasZ96)->DESCP
				endif
			
				aadd(aPesagens,{(::cAliasZ97)->Z97_FILIAL,;
								(::cAliasZ97)->Z97_COD,;
								(::cAliasZ97)->Z97_ITEM,;
								(::cAliasZ97)->Z97_PRODUT,;
								nPeso,;
								cPedido,;
								(::cAliasZ97)->Z97_BAG,;
								(::cAliasZ97)->Z97_FARDO,;
								(::cAliasZ97)->Z97_TRBAG,;
								nDescKG,;
								nDescP,;
								(::cAliasZ97)->Z97_NUMCAC})

			(::cAliasZ97)->(DbSkip())

			enddo
		else

			::cErro:="Não há itens carregados para pesagem"
		endif

return ::cErro
