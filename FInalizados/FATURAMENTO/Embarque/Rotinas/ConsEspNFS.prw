#include "totvs.ch"

/*/{Protheus.doc} ConsEspNFS
    Classe da consulta específica de NF Saida do Cad.Ocorrencias / Nao Conformidades
    => Fonte origem: ...\braswell-advpl\Faturamento\Plano de cargas\Classes\ConsEspNFS.prw
    @type class
    @version 1.0
    @author Ademar Fernandes Jr.
    @since 09/03/2022
/*/
class ConsEspNFS

    data oList       as object
    data oOk         as object
    data oNo         as object
    data cCmbBox     as string
    data cNFSaida    as string
    data cNFSaidaSel as string
    data cNotSel     as string
    data cCodVend    as string
    data cNomeVend   as string
    data cCodSuper   as string
    data cNomeSuper  as string
    data cEmailSuper as string
    data cCodGeren   as string
    data cNomeGeren  as string
    data cEmailGeren as string
    data cMsg        as string
    data cSolucao    as string
    data lMarcado    as logical
    data lMarcaTodos as logical
    data aLista      as array
    data aPrincipal  as array
    data cAliasNFS   as string  //--

    method new() constructor
    method getCodVend(cCodVend)
    method getNomeVend(cNomeVend)
    method getCodSuper(cCodSuper)
    method getNomeSuper(cNomeSuper)
    method getEmailSuper(cEmailSuper)
    method getCodGeren(cCodGeren)
    method getNomeGeren(cNomeGeren)
    method getEmailGeren(cEmailGeren)
    method exec()
    method mostraTela()
    method incDadosLista()
    method getDadNFSaida()      //--
    method setListaNFSaida()
    method filtraNFSaida(lFiltra,oDlgNFS)
    method marcaTodos(oDlgNFS)
    method selecionaNFSaida(oDlgNFS)
    method seleciona()
    method setFiltrados()
    method showMessage()
endclass

/*/{Protheus.doc} new
Método construtor da classe.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method new() class ConsEspNFS
    ::oList       := nil
    ::oOk     	  := loadBitmap(getResources(),"LBOK")
	::oNo    	  := loadBitmap(getResources(),"LBNO")
    ::cNFSaidaSel := ""
    ::cNotSel     := ""
    ::cCodVend    := ""
    ::cNomeVend   := ""
    ::cCodSuper   := ""
    ::cNomeSuper  := ""
    ::cEmailSuper := ""
    ::cCodGeren   := ""
    ::cNomeGeren  := ""
    ::cEmailGeren := ""
    ::cAliasNFS   := ""     
    ::cNFSaida    := ""     
    ::cCmbBox     := ""     
    ::cMsg        := ""
    ::cSolucao    := ""
    ::lMarcado    := .f.
    ::lMarcaTodos := .f.
    ::aLista      := {}
    ::aPrincipal  := {}
return

/*/{Protheus.doc} getCodVend
Retorna o código do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getCodVend(cCodVend) class ConsEspNFS
return ::cCodVend 

/*/{Protheus.doc} getNomeVend
Retorna o nome do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getNomeVend(cNomeVend) class ConsEspNFS
return ::cNomeVend

/*/{Protheus.doc} getCodSuper
Retorna o código do supervisor 
do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getCodSuper(cCodSuper) class ConsEspNFS
return ::cCodSuper 

/*/{Protheus.doc} getNomeSuper
Retorna o nome do supervisor 
do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getNomeSuper(cNomeSuper) class ConsEspNFS
return ::cNomeSuper 

/*/{Protheus.doc} getEmailSuper
Retorna o email do supervisor 
do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getEmailSuper(cEmailSuper) class ConsEspNFS
return ::cEmailSuper

/*/{Protheus.doc} getCodGeren
Retorna o código do gerente 
do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getCodGeren(cCodGeren) class ConsEspNFS
return ::cCodGeren 

/*/{Protheus.doc} getNomeGeren
Retorna o nome do gerente 
do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getNomeGeren(cNomeGeren) class ConsEspNFS
return ::cNomeGeren

/*/{Protheus.doc} getEmailGeren
Retorna o email do gerente 
do vendedor.
@type method
@author Raphael Koury Giusti
@since 30/03/2022
/*/
method getEmailGeren(cEmailGeren) class ConsEspNFS
return ::cEmailGeren

/*/{Protheus.doc} exec
Método executor da classe.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method exec() class ConsEspNFS
    ::getDadNFSaida()
    ::setListaNFSaida()
    ::mostraTela()
return

/*/{Protheus.doc} mostraTela
Método que apresenta a Tela.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method mostraTela() class ConsEspNFS
    local oDlgNFS, oBtnDesfazer, oBtnCancelar, oBtnConfirmar, oCmbBox, oNFSaida, oBtnFiltro
    // local oChkMkTd
	local aItensCmb := {"1=Coluna 1"}
				  
    DEFINE MSDIALOG oDlgNFS TITLE "Filtro do NF Saida" FROM 000, 000  TO 480, 700 PIXEL
        
        @ 015, 005 SAY "Filtrar:" 							SIZE 020, 007 OF oDlgNFS PIXEL
        @ 012, 025 MSGET  oNFSaida 		VAR ::cNFSaida 		SIZE 178, 010 OF oDlgNFS PIXEL
        @ 012, 208 MSCOMBOBOX oCmbBox   VAR ::cCmbBox ITEMS aItensCmb SIZE 047, 012 OF oDlgNFS PIXEL
        
        // oChkMkTd := TCheckBox():new(018,300,"Marca Todos",{||::lMarcaTodos},oDlgNFS,048,008,,{|| ::lMarcaTodos := !::lMarcaTodos, ::marcaTodos(oDlgNFS) },,,,,,.T.,,,)
                
        oBtnFiltro := TButton():New( 007, 255, "",oDlgNFS,{||::filtraNFSaida(.t.,oDlgNFS)}, 18,18,,,.F.,.T.,.F.,,.F.,,,.F. ) 
        oBtnFiltro:SetCss("QPushButton{ background-image:url(rpo:filtro_ocean.png); background-repeat: none; borderstyle: groove; border-color: LightSteelBlue ;margin: 3px ; background-position: center; width: 10px; height:10px    } ")
            
        oBtnDesfazer := TButton():New( 007, 275, "",oDlgNFS,{||::filtraNFSaida(.f.,oDlgNFS)}, 18,18,,,.F.,.T.,.F.,,.F.,,,.F. ) 
        oBtnDesfazer:SetCss("QPushButton{ background-image:url(rpo:fwskin_modal_close.png); background-repeat: none; borderstyle: groove; border-color: LightSteelBlue ;margin: 3px ; background-position: center; width: 10px; height:10px    } ")
                
        @ 034,005 LISTBOX ::oList FIELDS HEADER "","NF Saida","Cliente","Razão Social Cliente" SIZE 343,168 OF oDlgNFS PIXEL ; 
        ON dblClick ( ::seleciona() )
                
        ::incDadosLista()
        
        @ 215, 215 BUTTON oBtnConfirmar PROMPT "Confirmar" 	SIZE 037, 012 OF oDlgNFS PIXEL action(::selecionaNFSaida(oDlgNFS))
        @ 215, 272 BUTTON oBtnCancelar 	PROMPT "Cancelar" 	SIZE 037, 012 OF oDlgNFS PIXEL action(oDlgNFS:end())
        
    ACTIVATE MSDIALOG oDlgNFS CENTERED
return

/*/{Protheus.doc} incDadosLista
Inclui os dados na lista.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method incDadosLista() class ConsEspNFS

	::oList:setArray(::aLista) 
	::oList:bLine := {|| { iif( ::aLista[::oList:nAt,1],::oOk,::oNo),;
                                ::aLista[::oList:nAt,2],;
                                ::aLista[::oList:nAt,3],;
                                ::aLista[::oList:nAt,4],;
                                ::aLista[::oList:nAt,5],;
                                ::aLista[::oList:nAt,6],;
                                ::aLista[::oList:nAt,7],;
                                ::aLista[::oList:nAt,8],;
                                ::aLista[::oList:nAt,9],;
                                ::aLista[::oList:nAt,10],;
                                ::aLista[::oList:nAt,11],;
                                ::aLista[::oList:nAt,12] } }

return

/*/{Protheus.doc} getDadNFSaida
Busca dados do NFSaida.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method getDadNFSaida() class ConsEspNFS
    local cSql      := ""
    local cTipo     := "N"  //--
    local cData     := GetMV("ZZ_NFSDATA", .F., "20210101")
    local cCliente  := iif(!Empty(M->QI2_CODCLI), M->QI2_CODCLI, "000254")
    local cLojaCli  := iif(!Empty(M->QI2_LOJCLI), M->QI2_LOJCLI, "01")

    ::cAliasNFS := getNextAlias()
    cSql += " SELECT " + CRLF
    cSql += "      F2_DOC     AS COLUNA1, " + CRLF
    cSql += "      F2_CLIENTE AS COLUNA2, " + CRLF
    cSql += "      F2_LOJA    AS COLUNA3, " + CRLF
    cSql += "      SA3.A3_COD AS COD_VENDEDOR, " + CRLF
    cSql += "      SA3.A3_NOME AS NOME_VENDEDOR, " + CRLF
    cSql += "      DADOS_SUPER.COD_SUPER, " + CRLF
    cSql += "      DADOS_SUPER.NOME_SUPER, " + CRLF  
    cSql += "      DADOS_SUPER.EMAIL_SUPER, " + CRLF 
    cSql += "      DADOS_GERENTE.COD_GERENTE, " + CRLF 
    cSql += "      DADOS_GERENTE.NOME_GERENTE, " + CRLF 
    cSql += "      DADOS_GERENTE.EMAIL_GERENTE " + CRLF 
    cSql += " FROM "+RetSQLName("SF2")+" SF2 (NOLOCK)  " + CRLF
    cSql += " INNER JOIN "+RetSQLName("SA3")+" SA3 (NOLOCK) ON (SA3.A3_FILIAL = '"+xFilial("SA3")+"' AND " + CRLF
    cSql += "                                                   SA3.A3_COD = SF2.F2_VEND1 AND " + CRLF
    cSql += "                                                   "+RetSQLDel("SA3")+") " + CRLF
    cSql += " OUTER APPLY( " + CRLF
    cSql += "     SELECT  " + CRLF
    cSql += "          SA3.A3_COD AS COD_SUPER " + CRLF
    cSql += "         ,SA3.A3_NOME AS NOME_SUPER " + CRLF
    cSql += "         ,SA3.A3_EMAIL AS EMAIL_SUPER " + CRLF
    cSql += "     FROM "+RetSQLName("SA3")+" SA3 (NOLOCK) " + CRLF
    cSql += "     WHERE 1 = 1 AND " + CRLF
    cSql += "         SA3.A3_FILIAL = '01  ' AND " + CRLF
    cSql += "         SA3.A3_COD = (  SELECT  " + CRLF
    cSql += "                             SA3.A3_SUPER  " + CRLF
    cSql += "                         FROM "+RetSQLName("SA3")+" SA3 (NOLOCK) " + CRLF
    cSql += "                         WHERE 1 = 1 AND	 " + CRLF
    cSql += "                             SA3.A3_FILIAL = '"+xFilial("SA3")+"' AND " + CRLF
    cSql += "                             SA3.A3_COD = SF2.F2_VEND1 AND " + CRLF
    cSql += "                             "+RetSQLDel("SA3")+") AND " + CRLF
    cSql += "         "+RetSQLDel("SA3")+" " + CRLF
    cSql += " ) DADOS_SUPER " + CRLF
    cSql += " OUTER APPLY( " + CRLF
    cSql += "     SELECT  " + CRLF
    cSql += "          SA3.A3_COD AS COD_GERENTE " + CRLF
    cSql += "         ,SA3.A3_NOME AS NOME_GERENTE " + CRLF
    cSql += "         ,SA3.A3_EMAIL AS EMAIL_GERENTE " + CRLF
    cSql += "     FROM "+RetSQLName("SA3")+" SA3 (NOLOCK) " + CRLF
    cSql += "     WHERE 1 = 1 AND " + CRLF
    cSql += "         SA3.A3_FILIAL = '"+xFilial("SA3")+"' AND " + CRLF
    cSql += "         SA3.A3_COD = (  SELECT  " + CRLF
    cSql += "                             SA3.A3_GEREN  " + CRLF
    cSql += "                         FROM "+RetSQLName("SA3")+" SA3 (NOLOCK) " + CRLF
    cSql += "                         WHERE 1 = 1 AND	 " + CRLF
    cSql += "                             SA3.A3_FILIAL = '"+xFilial("SA3")+"' AND " + CRLF
    cSql += "                             SA3.A3_COD = SF2.F2_VEND1 AND " + CRLF
    cSql += "                             "+RetSQLDel("SA3")+") AND " + CRLF
    cSql += "         "+RetSQLDel("SA3")+" " + CRLF
    cSql += " ) DADOS_GERENTE " + CRLF
    cSql += " WHERE " + CRLF
    cSql += "     "+RetSQLDel("SF2")+" " + CRLF
    cSql += "     AND F2_FILIAL  =  '"+xFilial("SF2")+"' " + CRLF
    cSql += "     AND F2_TIPO    =  '"+cTipo+"' " + CRLF
    cSql += "     AND F2_EMISSAO >= '"+cData+"' " + CRLF
    cSql += "     AND F2_CLIENTE =  '"+cCliente+"' " + CRLF
    cSql += "     AND F2_LOJA    =  '"+cLojaCli+"' " + CRLF
    if(!empty(::cNFSaida))
        if(::cCmbBox == "1")
            cSql += " AND F2_DOC = '"+alltrim(::cNFSaida)+"' " + CRLF
        elseif(::cCmbBox == "2")
            cSql += " AND F2_DOC LIKE '"+alltrim(::cNFSaida)+"%' " + CRLF
        endif
    endif
    cSql += "ORDER BY F2_FILIAL,F2_DOC,F2_SERIE " + CRLF

    dbUseArea(.T.,'TOPCONN',TCGENQRY(,,cSql),(::cAliasNFS),.F.,.T.)
    
    (::cAliasNFS)->(dbGoTop())
return

/*/{Protheus.doc} seleciona
Seleciona o NFSaida no array.
@type method
@author Raphael Koury Giusti
@since 05/06/2020
/*/
method seleciona() class ConsEspNFS
    local nX := 0

    ::aLista[::oList:Nat,1] := !::aLista[::oList:Nat,1]
    for nX := 1 to len(::aPrincipal)
        if(::aPrincipal[nX][2] == ::aLista[::oList:Nat,2])
            ::aPrincipal[nX][1] := ::aLista[::oList:Nat,1]
            exit
        endif
    next nX

    ::oList:refresh()
return

/*/{Protheus.doc} setListaNFSaida
Carrega a lista.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method setListaNFSaida() class ConsEspNFS
    local aAux := {}

    ::aLista := {}
    while((::cAliasNFS)->(!eof()))
        aAux := {}
        aadd(aAux, .f.)
        aadd(aAux, (::cAliasNFS)->COLUNA1)
        aadd(aAux, (::cAliasNFS)->COLUNA2+"-"+(::cAliasNFS)->COLUNA3)
        aadd(aAux, Posicione("SA1", 1, xFilial("SA1")+(::cAliasNFS)->COLUNA2+(::cAliasNFS)->COLUNA3, "A1_NOME"))
        aadd(aAux, (::cAliasNFS)->COD_VENDEDOR)
        aadd(aAux, (::cAliasNFS)->NOME_VENDEDOR)
        aadd(aAux, (::cAliasNFS)->COD_SUPER)
        aadd(aAux, (::cAliasNFS)->NOME_SUPER)
        aadd(aAux, (::cAliasNFS)->EMAIL_SUPER)
        aadd(aAux, (::cAliasNFS)->COD_GERENTE)
        aadd(aAux, (::cAliasNFS)->NOME_GERENTE)
        aadd(aAux, (::cAliasNFS)->EMAIL_GERENTE)
        aadd(::aPrincipal, aAux)
        (::cAliasNFS)->(dbSkip())
    enddo
    (::cAliasNFS)->(dbCloseArea())
    
    ::aLista := ::aPrincipal
return

/*/{Protheus.doc} filtraNFSaida
Filtra o NFSaida.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method filtraNFSaida(lFiltra,oDlgNFS) class ConsEspNFS
    if(!lFiltra)
        ::cNFSaida := space(tamsx3("QI2_ZZNFOR")[1])
        ::aLista := ::aPrincipal
    else
        ::setFiltrados()
    endif
    
    ::incDadosLista()
    oDlgNFS:refresh()
return

/*/{Protheus.doc} setFiltrados
Seta os filtrados.
@type method
@author Raphael Koury Giusti
@since 05/06/2020
/*/
method setFiltrados() class ConsEspNFS
    local nX := {}

    if(!empty(::cNFSaida))
        ::aLista := {}
        for nX := 1 to len(::aPrincipal)    
            if(alltrim(::cNFSaida) == alltrim(::aPrincipal[nX][2]))
                aadd(::aLista,::aPrincipal[nX])
            endif
        next nX
    else
        ::cMsg      := "Filtro vazio."
        ::cSolucao  := "Favor digitar um NF Saida para realizar o filtro."
        ::showMessage()
    endif
return

/*/{Protheus.doc} marcaTodos
Método que marca todos.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method marcaTodos(oDlgNFS) class ConsEspNFS
    local nX := 0

    for nX := 1 to len(::aPrincipal)
        ::aPrincipal[nX][1] := ::lMarcaTodos
    next nX
    ::aLista := ::aPrincipal
    ::oList:refresh()
    oDlgNFS:refresh()
return

/*/{Protheus.doc} selecionaNFSaida
Seleciona o NFSaida.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method selecionaNFSaida(oDlgNFS) class ConsEspNFS
    local nX  := 0
    local nNf := 0
    
        for nX := 1 to len(::aPrincipal)

            if(::aPrincipal[nX][1])
                nNf++
                
                if(nNf == 1)
                    ::cCodVend    := ::aPrincipal[nX][5]
                    ::cNomeVend   := ::aPrincipal[nX][6]
                    ::cCodSuper   := ::aPrincipal[nX][7]
                    ::cNomeSuper  := ::aPrincipal[nX][8]
                    ::cEmailSuper := ::aPrincipal[nX][9]
                    ::cCodGeren   := ::aPrincipal[nX][10]
                    ::cNomeGeren  := ::aPrincipal[nX][11]
                    ::cEmailGeren := ::aPrincipal[nX][12]
                endif

                if(empty(::cNFSaidaSel))
                    ::cNFSaidaSel := alltrim(::aPrincipal[nX][2])
                else
                    ::cNFSaidaSel += "/"+alltrim(::aPrincipal[nX][2])
                endif
            endif
        next nX
    //-- endif
    oDlgNFS:end()
return

/*/{Protheus.doc} showMessage
Mosta a mensagem de erro e solução.
@type method
@author Raphael Koury Giusti
@since 10/07/2019
/*/
method showMessage() class ConsEspNFS 	
	help(nil, nil, "Braswell", nil, ::cMsg, 1, 0, nil, nil, nil, nil, nil, {::cSolucao})
    ::cMsg      := ""
    ::cSolucao  := ""
return
