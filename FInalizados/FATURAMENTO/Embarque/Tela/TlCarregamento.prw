#include 'protheus.ch'
#include 'topconn.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} TlCarregamento
Tela Carregamento

@author 	David de Oliveira - Geeker Company
@since 		08/03/2023
@version	1.0
/*/

user function TlCarregamento()
Local lRet:= .T.
local aButtons := {{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil},;
					{.F.,Nil},{.T.,'Confirmar'},{.T.,'Cancelar'},{.F.,Nil},;
					{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil}}

        DbSelectArea("Z97")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   
        if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

            FWExecView('Carregamento','TlEmbarque', 4 /*Altera*/,, {|| .T.},,,aButtons)
        
        else

            lRet := .F.

            Aviso("Eco Primos - Operação inválida", "Agendamento sem aferição, não será possível o carregamento", {"OK"}, 3, FunDesc())

        endif

return (lRet)

