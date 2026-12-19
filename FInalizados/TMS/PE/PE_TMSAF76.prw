#Include "Protheus.ch"
#Include "FWMVCDef.ch"
//-------------------------------------------------------------------
/*/{Protheus.doc} PE_TMSAF76
Descricao:  PE do Agendamento TMS

@author Hermiro Júnior
@since 27/07/2025
@version 1.0
/*/
//-------------------------------------------------------------------
User Function TMSAF60()

	Local aParam	:= PARAMIXB
	Local lRet		:= .T.
	Local oModel
	//Local oModelGrid

	If aParam <> NIL
		oObj     := aParam[1]
		cIdPonto := aParam[2]
		cIdModel := aParam[3]
		If cIdPonto == "MODELVLDACTIVE"
		
		ElseIf (cIdPonto == "MODELPOS")

		ElseIf (cIdPonto == "FORMPRE")//Pré configurações do Formulário de Dados

		ElseIf (cIdPonto == "FORMPOS")

		ElseIf( cIdPonto == "FORMCOMMITTTSPOS")

		ElseIf (cIdPonto == "MODELCANCEL")

		EndIf
	EndIf

Return lRet
