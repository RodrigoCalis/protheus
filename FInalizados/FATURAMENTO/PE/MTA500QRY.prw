#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} MTA500QRY
Funcao para validar limpeza de residuos.

@author David de Oliveira - Geeker Company
@since 10/11/2023
@version 1.0

/*/


User Function MTA500QRY()
Local zFIltro :=  " C6_NUM NOT IN (SELECT Z99_PEDIDO FROM "+ RetSqlName("Z99") +" WHERE Z99_PEDIDO = C6_NUM AND Z99_STATUS !='F' AND D_E_L_E_T_='') "



return zFIltro
