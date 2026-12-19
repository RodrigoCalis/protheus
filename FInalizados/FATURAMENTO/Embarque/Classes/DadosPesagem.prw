#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"


/*/{Protheus.doc} DadosPesagem
Classe dados da transferencia

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/


class DadosPesagem
	data cFil
 	data cPedido 
	data cItem   
	data cProduto
    data nPesoTot
    data nTara
    data nTaraBag
    data aPesagens
    data cEmbarque
    data cCliente      
    data cLoja        
    data cFatLib
    data cPesagemFim
    data nDesKG
    data nDescp
    data nPbruto
    data nPliq
    data nFardo
    data nBag
    data cCodCac

    data cAliasZ96 
    data cAliasZ98
	data cError
    data RECNO

    data oDadosPesagem
	
	method new_DadosPesagem() constructor
	method getByBd_DadosPesagem()
    method qryinfo_DadosPesagem()
    method setInfo_DadosPesagem()
    method GetUsr_DadosPesagem()
    method calcPesoTot_DadosPesagem()
    method qryItens_DadosPesagem()
    method qryPesagens_DadosPesagem()
    method getPesagens_DadosPesagem()
    method getVolumes_DadosPesagem()


endClass


/*/{Protheus.doc} new_DadosPesagem
Construtor

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method new_DadosPesagem() class DadosPesagem

    ::cAliasZ98 := GetNextAlias()
    ::cAliasZ96 := GetNextAlias()
    ::cError    := ""
    ::RECNO     := 0

    ::nPesoTot  := 0
    ::nDescp    := 0
    ::nDesKG    := 0
    ::nPbruto   := 0
    ::nPliq     := 0
    
return


/*/{Protheus.doc} getByBd_DadosPesagem
Metodo para buscar dados dO embarque

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method getByBd_DadosPesagem() class DadosPesagem
private aDados := {}
    
    if( Empty( ::cError ) )
        ::qryItens_DadosPesagem()
    endif

    while ( !(::cAliasZ98)->( Eof() ) )
   
        if( Empty( ::cError ) )

            ::getPesagens_DadosPesagem()

            ::getVolumes_DadosPesagem()

            ::setInfo_DadosPesagem()

        endif
        
        (::cAliasZ98)->(DbSkip())
    enddo 

	if( Select (::cAliasZ98) > 0 )
		(::cAliasZ98) ->( DbCloseArea() )
	endIf

return aDados

/*/{Protheus.doc} getPesagens_DadosPesagem()
Metodo para buscar dados dO embarque

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method getPesagens_DadosPesagem() class DadosPesagem
private aPesagens := {}

    
        if( Empty( ::cError ) )
            ::qryPesagens_DadosPesagem()
        endif

        if( Empty( ::cError ) )
            ::calcPesoTot_DadosPesagem()
        endIf

        if( Select (::cAliasZ96) > 0 )
		    (::cAliasZ96) ->( DbCloseArea() )
	    endIf

return

/*/{Protheus.doc} qryItens_DadosPesagem
Metodo para executar query Z99

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method qryItens_DadosPesagem() class DadosPesagem

    local cQuery := ""
       

    cQuery += CRLF + " SELECT *                                              "
    cQuery += CRLF + " FROM "         + RetSqlName("Z98") +" Z98             "
    cQuery += CRLF + " WHERE Z98_COD = '"+ ::cEmbarque+"'                    "
    cQuery += CRLF + " AND Z98_FILIAL = '"+xFilial("Z98")+"'                 "
    cQuery += CRLF + " AND Z98.D_E_L_E_T_=''                                 "

    TcQuery cQuery New Alias (::cAliasZ98)

return


/*/{Protheus.doc} qryPesagens_DadosPesagem
Metodo para executar query Z99

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method qryPesagens_DadosPesagem() class DadosPesagem

    local cQuery := ""
       

    cQuery += CRLF + " SELECT *                                                 "
    cQuery += CRLF + " FROM "         + RetSqlName("Z96") +" Z96                "
    cQuery += CRLF + " WHERE Z96_COD  = '"+ ::cEmbarque+"'                      "
    cQuery += CRLF + " AND Z96_PRODUT = '" + (::cAliasZ98)->Z98_PRODUT +"'      "
    cQuery += CRLF + " AND Z96_ITEM   = '" + (::cAliasZ98)->Z98_ITEM   +"'      "
    cQuery += CRLF + " AND Z96_FILIAL = '" + xFilial("Z96")+"'                  "
    cQuery += CRLF + " AND Z96.D_E_L_E_T_=''                                    "

    TcQuery cQuery New Alias (::cAliasZ96)
    
    if !empty((::cAliasZ96)->Z96_PRODUT)

            ::nDescp := 0
            ::nDesKG := 0

        while ( !(::cAliasZ96)->( Eof() ) )
        
                aadd(aPesagens,{(::cAliasZ96)->Z96_PRODUT,;
                                (::cAliasZ96)->Z96_ITEM,;
                                (::cAliasZ96)->Z96_PESOL,;
                                (::cAliasZ96)->Z96_NUMCAC,;
                                (::cAliasZ96)->Z96_SEQPES,;
                                (::cAliasZ96)->Z96_PESO})
                
                ::nDescp += (::cAliasZ96)->Z96_DESCP
                ::nDesKG += (::cAliasZ96)->Z96_DESKG
             
                (::cAliasZ96)->(DbSkip())
        enddo
    else
        ::cError := "Não há pesagens anteriores."
    endif

     ::nPesoTot := 0
     ::nPbruto  := 0
     

return


/*/{Protheus.doc} calcPesoTot_DadosPesagem
metodo para consultar pesagem total

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method calcPesoTot_DadosPesagem() class DadosPesagem
Local nX

    for nX := 1 to len(aPesagens)
        
        
        ::nPesoTot += aPesagens[nX][3]
        ::nPbruto  := aPesagens[nX][6]
        ::cCodCac  := aPesagens[nX][4]

    next nX

return

/*/{Protheus.doc} setInfo_DadosPesagem
Metodo para setar dados do embarque

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method setInfo_DadosPesagem() class DadosPesagem

    local oDadosPesagem := nil

        oDadosPesagem   := DadosPesagem():new_DadosPesagem()

        oDadosPesagem:cFil          := Z99->Z99_FILIAL
        oDadosPesagem:cCliente      := Z99->Z99_CLIENT
        oDadosPesagem:cLoja         := Z99->Z99_LOJA
        oDadosPesagem:cPedido       := Z99->Z99_PEDIDO
        oDadosPesagem:cEmbarque     := Z99->Z99_COD
        oDadosPesagem:cFatLib       := (::cAliasZ98)->Z98_FATLIB
        oDadosPesagem:cProduto      := (::cAliasZ98)->Z98_PRODUTO
        oDadosPesagem:cItem         := (::cAliasZ98)->Z98_ITEM
        oDadosPesagem:cPesagemFim   := (::cAliasZ98)->Z98_PFIM
        oDadosPesagem:nFardo        := ::nFardo
        oDadosPesagem:nBag          := ::nBag 
        oDadosPesagem:nTaraBag      := ::nTaraBag
        oDadosPesagem:nPesoTot      := ::nPesoTot
        oDadosPesagem:nPbruto       := ::nPbruto
        oDadosPesagem:nDescp        := ::nDescp
        oDadosPesagem:nDesKG        := ::nDesKG
        oDadosPesagem:cCodCac       := ::cCodCac

        aadd(aDados,oDadosPesagem)

return 


/*/{Protheus.doc} getVolumes_DadosPesagem
Funcao totaliza fardos e bags
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method getVolumes_DadosPesagem()  class DadosPesagem
Local cAliasZ97 := GetNextAlias()
Local cQuery    := " "

			cQuery :=        "													 						        "
			cQuery += CRLF + " SELECT SUM(Z97_FARDO) AS FARDO, SUM(Z97_BAG) AS BAG, SUM(Z97_TRBAG) AS TRBAG     "
			cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 				 						        "
			cQuery += CRLF + " WHERE											 						        "
			cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'							 				        "
			cQuery += CRLF + " AND Z97.Z97_PRODUT='"+(::cAliasZ98)->Z98_PRODUT+"'						        "
			cQuery += CRLF + " AND Z97.Z97_ITEM='"+(::cAliasZ98)->Z98_ITEM+"'	 						        "
			cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                 						        "

			TcQuery cQuery New Alias (cAliasZ97)

				If !empty((cAliasZ97)->FARDO) .Or. !empty((cAliasZ97)->BAG) .Or. !empty((cAliasZ97)->TRBAG)


                        ::nFardo    := (cAliasZ97)->FARDO
                        ::nBag      := (cAliasZ97)->BAG
                        ::nTaraBag  := (cAliasZ97)->TRBAG

				endif

            
            if( Select (cAliasZ97) > 0 )
                (cAliasZ97) ->( DbCloseArea() )
            endIf

return 
