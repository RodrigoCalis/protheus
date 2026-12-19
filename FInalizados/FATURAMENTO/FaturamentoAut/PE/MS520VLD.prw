#Include 'Protheus.ch'

//---------------------------------------------------------------------------------------------
/*/{Protheus.doc} MS520VLD
Ponto de entrada para validar ou não a exclusão da NF
https://tdn.totvs.com/display/public/PROT/MS520VLD
@type		User Function
@author  	David de Oliveira
@version 	P12
@since   	29/01/2023
@return  	Nil
/*/
//----------------------------------------------------------------------------------------------

User Function MS520VLD()

Local lRet       :=.T.
Local aArea := (GetArea())

        DbSelectArea('ZB6')
        DbSetOrder(1)//ZB6_FILIAL+ZB6_PREFIX+ZB6_NUM+ZB6_PARC+ZB6_TIPO                                                                                                                 

        If  ZB6->(DbSeek(xFilial("ZB6")+SF2->F2_SERIE+SF2->F2_DOC))

            if !empty(ZB6->ZB6_NUMBOR)

                    Alert("Não será permitido a exclusão, pois existe borderô atrelado a NF-e. ")
                    lRet:= .F.
            endif
            
        endif


Restarea(aArea)  
return lRet
