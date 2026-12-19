#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"


/*/{Protheus.doc} AtuStatus
Classe ppara atualização de status do embarque

@author David de Oliveira - Geeker Company
@since 23/03/2023
@version 1.0
/*/


class AtuStatus


data cErro
	method new_AtuStatus() constructor

    method execStatus_AtuStatus()

endclass

/*/{Protheus.doc} new_AtuStatus
Metodo construtor
@author David de Oliveira - Geeker Company
@since 23/03/2023 
@version 1.0
/*/
method new_AtuStatus() class AtuStatus

    ::cErro     := ""

return

/*/{Protheus.doc} execStatus_AtuStatus
Metodo para atualização do status
@author David de Oliveira - Geeker Company
@since 23/03/2023 
@version 1.0
/*/
method execStatus_AtuStatus(cEmbarque,cStatus) class AtuStatus

            DbSelectArea("Z99")
            DbSetOrder(1) //Z99_FILIAL+Z99_COD
                
            if  Z99->(DbSeek(xFilial("Z99")+cEmbarque))

                    Reclock("Z99",.F.)

                        Z99->Z99_STATUS    := cStatus
                
                    Z99->(MsUnlock())
            endif
 
return
