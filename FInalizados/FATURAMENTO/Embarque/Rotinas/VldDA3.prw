#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} VldDA3
Funcao para validar placa do veiculo

@author David de Oliveira - Geeker Company
@since 10/11/2023
@version 1.0

/*/


User Function VldDA3()
Local lRet:= .T.

        DbSelectArea("DA3")
        DbSetOrder(3)//DA3_FILIAL+DA3_PLACA                                                                                                                                            
   
   If DA3->(DbSeek(xFilial("DA3")+M->DA3_PLACA))

            Alert("Placa: "+M->DA3_PLACA+"já cadastrada, código do veiculo: "+DA3->DA3_COD)
            lRet:= .F.
   endif




return lRet
