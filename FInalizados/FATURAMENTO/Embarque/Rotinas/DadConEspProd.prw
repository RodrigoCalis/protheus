#include "totvs.ch"

#define TIPO_PRODUTO    "01"

/*/{Protheus.doc} DadConEspProd
Classe de dados da consulta específica de produtos 
do plano de cargas.
@type class
@author Raphael Koury Giusti
@since 04/05/2020
/*/
class DadConEspProd

    data cAliasProd  as string
    data cProduto    as string
    data cCmbBox     as string

    method new() constructor
    method getDadProduto()
endclass

/*/{Protheus.doc} new
Método construtor.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method new() class DadConEspProd
    ::cAliasProd := ""
    ::cProduto   := space(tamsx3("B1_DESC")[1])
    ::cCmbBox    := ""
return

/*/{Protheus.doc} getDadProduto
Busca dados do produto.
@type method
@author Raphael Koury Giusti
@since 04/05/2020
/*/
method getDadProduto() class DadConEspProd
    local cTipo := TIPO_PRODUTO
    local cSql  := ""

        ::cAliasProd := getNextAlias()
        cSql += " SELECT " + CRLF
        cSql += "       Z97_NUMCAC " + CRLF
        cSql += " FROM "+RetSQLName("Z97")+" SB1 (NOLOCK)  " + CRLF
        cSql += " WHERE Z97_COD = '"+Z99->Z99_COD+"'       " + CRLF
        cSql += " AND   Z97_TARA> 0                        " + CRLF
        cSql += " AND D_E_L_E_T_= ''                       " + CRLF


        dbUseArea(.T.,'TOPCONN',TCGENQRY(,,cSql),(::cAliasProd),.F.,.T.)
        
        (::cAliasProd)->(dbGoTop())
return
