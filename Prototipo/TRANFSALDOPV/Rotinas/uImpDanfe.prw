#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"


/*/{Protheus.doc} uImpDanfe
Classe ppara imprimir danfe na tela do embarque.

@author David de Oliveira - Geeker Company
@since 23/03/2023
@version 1.0
/*/

user function uImpDanfe()
	local ouImpDanfe := uImpDanfe():new()
	local cFunName   := Upper(AllTrim(FunName()))

	if cFunName $ "MATA410|MATA460|MATA460A"
		ouImpDanfe:execImp_uImpDanfe()
	elseif Z99->Z99_STATUS != 'F'
		alert("Impressão só será realizada após faturamento")
	else
		ouImpDanfe:execImp_uImpDanfe()
	endif
return


class uImpDanfe


    data cErro

    data cNotaIni
    data cSerie

	method new() constructor

    method execImp_uImpDanfe()
    method getNf_uImpDanfe()
    method Imp_uImpDanfe()

endclass

method new() class uImpDanfe

    ::cErro    :=""

    ::cNotaIni :=""
    ::cSerie   :=""

return


method execImp_uImpDanfe() class uImpDanfe

        if empty(::cErro)

            ::getNf_uImpDanfe() 

        endif

        if empty(::cErro)

            ::Imp_uImpDanfe() 

        endif

      	if !empty(::cErro)
    
            Aviso(FunDesc(), ::cErro, {"OK"}, 3, "uImpDanfe ")

    	endif

return

method Imp_uImpDanfe() class uImpDanfe
local oGkFAtAut := nil

        oGkFAtAut   := GKFATAUT():New()

        oGkFAtAut:cNotaIni  := ::cNotaIni
        oGkFAtAut:cSerie    := ::cSerie
        oGkFAtAut:cIdEnt	:= RetIdEnti()

        oGkFAtAut:ImpDanfe()

return

method getNf_uImpDanfe() class uImpDanfe


        DbSelectArea("Z98")
        DbSetOrder(1)
    if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD))    

        ::cNotaIni := Z98->Z98_NUMNF
        ::cSerie   := Z98->Z98_SERNF
    else

        ::cErro += "Não existe NF para o Agendamento"

    endif



return
