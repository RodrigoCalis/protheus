#include "totvs.ch"

/*/{Protheus.doc} ConsEspProd
Classe da consulta específica de produtos 
do plano de cargas.
@type class
@author Raphael Koury Giusti
@since 04/05/2020
/*/
class ConsEspProd from DadConEspProd

    data oList       as object
    data oOk         as object
    data oNo         as object
    data cProdSel    as string
    data cNotSel     as string
    data cMsg        as string
    data cSolucao    as string
    data lMarcado    as logical
    data lMarcaTodos as logical
    data aLista      as array
    data aPrincipal  as array

    method new() constructor
    method exec()
    method tela()
    method incDadosLista()
    method setListaProduto()
    method filtraProduto(lFiltra,oDlgProd)
    method marcaTodos(oDlgProd)
    method selecionaProduto(oDlgProd)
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
method new() class ConsEspProd
    _Super:new()

    ::oList       := nil
    ::oOk     	  := loadBitmap(getResources(),"LBOK")
	::oNo    	  := loadBitmap(getResources(),"LBNO")
    ::cProdSel    := ""
    ::cNotSel     := ""
    ::cMsg        := ""
    ::cSolucao    := ""
    ::lMarcado    := .f.
    ::lMarcaTodos := .f.
    ::aLista      := {}
    ::aPrincipal  := {}

return

/*/{Protheus.doc} exec
Método executor da classe.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method exec() class ConsEspProd
    ::getDadProduto()
    ::setListaProduto()
    ::tela()
return

/*/{Protheus.doc} tela
Método que apresenta a tela.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method tela() class ConsEspProd
    local oDlgProd, oBtnDesfazer, oBtnCancelar, oBtnConfirmar, oCmbBox, oProduto, oBtnFiltro, oChkMkTd
	
				  
        DEFINE MSDIALOG oDlgProd TITLE "Caçambas" FROM 000, 000  TO 300, 300 PIXEL
            
            @ 015,005 LISTBOX ::oList FIELDS HEADER "","Codigo","Descrição" SIZE 300,168 OF oDlgProd PIXEL ; 
            ON dblClick ( ::seleciona() )
                    
            ::incDadosLista()
            
            @ 130, 005 BUTTON oBtnConfirmar PROMPT "Confirmar" 	SIZE 037, 012 OF oDlgProd PIXEL action(::selecionaProduto(oDlgProd))
            @ 130, 050 BUTTON oBtnCancelar 	PROMPT "Cancelar" 	SIZE 037, 012 OF oDlgProd PIXEL action(oDlgProd:end())
            
        ACTIVATE MSDIALOG oDlgProd CENTERED
return

/*/{Protheus.doc} incDadosLista
Inclui os dados na lista.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method incDadosLista() class ConsEspProd

	::oList:setArray(::aLista) 
	::oList:bLine := {|| { if(::aLista[::oList:nAt,1],::oOk,::oNo) ,::aLista[::oList:nAt,2]  } }

return

/*/{Protheus.doc} seleciona
Seleciona o produto no array.
@type method
@author Raphael Koury Giusti
@since 05/06/2020
/*/
method seleciona() class ConsEspProd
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

/*/{Protheus.doc} setListaProduto
Carrega a lista.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method setListaProduto() class ConsEspProd
    local aAux := {}

        ::aLista := {}
        while((::cAliasProd)->(!eof()))
            aAux := {}
            aadd(aAux,.f.)
            aadd(aAux,(::cAliasProd)->Z97_NUMCAC)
            aadd(::aPrincipal,aAux)
            (::cAliasProd)->(dbSkip())
        enddo
        (::cAliasProd)->(dbCloseArea())
        
        ::aLista := ::aPrincipal

return

/*/{Protheus.doc} filtraProduto
Filtra o produto.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method filtraProduto(lFiltra,oDlgProd) class ConsEspProd
    if(!lFiltra)
        ::cProduto := space(tamsx3("B1_DESC")[1])
        ::aLista := ::aPrincipal
    else
        ::setFiltrados()
    endif
    
    ::incDadosLista()
    oDlgProd:refresh()
return

/*/{Protheus.doc} setFiltrados
Seta os filtrados.
@type method
@author Raphael Koury Giusti
@since 05/06/2020
/*/
method setFiltrados() class ConsEspProd
    local nX := {}

        if(!empty(::cProduto))
            ::aLista := {}
            for nX := 1 to len(::aPrincipal)    
                if(alltrim(::cProduto) == alltrim(::aPrincipal[nX][2]))
                    aadd(::aLista,::aPrincipal[nX])
                endif
            next nX
        else
            ::cMsg      := "Filtro vazio."
            ::cSolucao  := "Favor digitar um produto para realizar o filtro."
            ::showMessage()
        endif
        
return

/*/{Protheus.doc} marcaTodos
Método que marca todos.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method marcaTodos(oDlgProd) class ConsEspProd
    local nX := 0

        for nX := 1 to len(::aPrincipal)
            ::aPrincipal[nX][1] := ::lMarcaTodos
        next nX
        ::aLista := ::aPrincipal
        ::oList:refresh()
        oDlgProd:refresh()
return

/*/{Protheus.doc} selecionaProduto
Seleciona o produto.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method selecionaProduto(oDlgProd) class ConsEspProd
    local nX := 0

        if(::lMarcaTodos)
            ::cProdSel := "*.*"
            for nX := 1 to len(::aPrincipal)
                if(!::aPrincipal[nX][1])
                    if(empty(::cNotSel))
                        ::cNotSel := "'"+alltrim(::aPrincipal[nX][2])+"'"
                    else
                        ::cNotSel += ",'"+alltrim(::aPrincipal[nX][2])+"'"
                    endif
                endif
            next nX
        else
            for nX := 1 to len(::aPrincipal)
                if(::aPrincipal[nX][1])
                    if(empty(::cProdSel))
                        ::cProdSel := alltrim(::aPrincipal[nX][2])
                    else
                        ::cProdSel += ";"+alltrim(::aPrincipal[nX][2])
                    endif
                endif
            next nX
        endif
        oDlgProd:end()
return

/*/{Protheus.doc} showMessage
Mosta a mensagem de erro e solução.
@type method
@author Raphael Koury Giusti
@since 10/07/2019
/*/
method showMessage() class ConsEspProd 	
	help(nil, nil, "Braswell", nil, ::cMsg, 1, 0, nil, nil, nil, nil, nil, {::cSolucao})
    ::cMsg      := ""
    ::cSolucao  := ""
return
