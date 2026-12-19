#include "totvs.ch"

#define TIPO_PRODUTO    "01"

/*/{Protheus.doc} DadosPrdAgend
Classe de dados da consulta específica de produtos 
do plano de cargas.
@type class
@author Raphael Koury Giusti
@since 04/05/2020
/*/
class DadosPrdAgend

    data cAliasProd  as string
    data cProduto    as string
    data cCmbBox     as string

    method new() constructor
    method getDadPrdAgend()
endclass

/*/{Protheus.doc} new
Método construtor.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method new() class DadosPrdAgend
    ::cAliasProd := ""
    ::cProduto   := space(tamsx3("B1_DESC")[1])
    ::cCmbBox    := ""
return

/*/{Protheus.doc} getDadPrdAgend
Busca dados do produto.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method getDadPrdAgend() class DadosPrdAgend
    local cTipo := TIPO_PRODUTO
    local cSql  := ""

        ::cAliasProd := getNextAlias()
        cSql += " SELECT " + CRLF
        cSql += "       Z98_ITEM,Z98_PRODUT,Z98_NOMPRD " + CRLF
        cSql += " FROM "+RetSQLName("Z98")+" Z98 (NOLOCK)  " + CRLF
        cSql += " WHERE Z98_COD = '"+Z99->Z99_COD+"'       " + CRLF
        cSql += " AND   Z98_PFIM !='S'                     " + CRLF
        cSql += " AND D_E_L_E_T_= ''                       " + CRLF


        dbUseArea(.T.,'TOPCONN',TCGENQRY(,,cSql),(::cAliasProd),.F.,.T.)
        
        (::cAliasProd)->(dbGoTop())
return
