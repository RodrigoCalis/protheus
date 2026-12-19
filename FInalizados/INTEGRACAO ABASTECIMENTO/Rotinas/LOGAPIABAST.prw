#INCLUDE "protheus.ch"
#INCLUDE "totvs.ch"
#INCLUDE "topconn.ch"
#INCLUDE "fwmvcdef.ch"

#DEFINE MODELO        "LOGAPIABAST"
#DEFINE ID_MODELO     "MLOGAPIABAST"
#DEFINE ALIAS_FORM    "ZZ2"
#DEFINE ID_MODEL_FORM "ID_MODEL_FORM" + ALIAS_FORM
#DEFINE ID_VIEW_FORM  "ID_VIEW_FORM"  + ALIAS_FORM

/*/{Protheus.doc} LOGAPIABAST
Rotina em MVC para visualizacao do Log Integracao API FON PRIME x EcoPrimos (tabela ZZ2).
@type function
@version 12.1.2410
@author Cristiano Pedroni
@since 10/06/2025
@return Nil
/*/

User Function LOGAPIABAST(aDadosZZ2,nOpc)

	Local oBrowse         := nil
	Local cAliasZZ2       := ALIAS_FORM
	Local cModelo         := MODELO
	Local cTitulo         := "Log API Fon Prime - Abastecimento Posto Interno"

	Private bIntegraApi   :={|| u_JobApiFonPrime()}
	Private bIntegraAbast :={|| u_JobFrotasAbastecimento()}
	Private bInativar     :={|| AtualizaStatusIntegracao()}

	If aDadosZZ2 == NIL
		oBrowse := FWMBrowse():New()
		oBrowse:SetAlias(cAliasZZ2)
		oBrowse:SetMenuDef(cModelo)
		oBrowse:SetDescription(cTitulo)
		oBrowse:AddLegend( "ZZ2->ZZ2_INTSTA == 'P' ", "BR_AMARELO" , "Pendente Integração" )
		oBrowse:AddLegend( "ZZ2->ZZ2_INTSTA == 'I' ", "BR_VERDE", "Integrado com Sucesso" )
		oBrowse:AddLegend( "ZZ2->ZZ2_INTSTA == 'E' ", "BR_VERMELHO" , "Integrado com Erro" )
		oBrowse:AddLegend( "ZZ2->ZZ2_INTSTA == 'C' ", "BR_CANCEL" , "Cancelado" )
		oBrowse:AddLegend( "ZZ2->ZZ2_INTSTA == 'R' ", "BR_PRETO" , "Reprocessar" )
		oBrowse:Activate()
	Else
		aRotina := FWLoadMenuDef("LOGAPIABAST")
		oModel  := FWLoadModel("LOGAPIABAST")
		FWMVCRotAuto(oModel, cAliasZZ2, nOpc, {{"ID_MODEL_FORMZZ2", aDadosZZ2}})
	EndIf

Return Nil

/*
Função MenuDef.
*/
Static Function MenuDef()

	Local aRotina := {}
	Local cModelo := MODELO

	ADD OPTION aRotina Title "Visualizar" ACTION "VIEWDEF." + cModelo OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title "Incluir" ACTION "VIEWDEF." + cModelo OPERATION 3 ACCESS 0
	//ADD OPTION aRotina Title "Alterar"    ACTION "VIEWDEF." + cModelo OPERATION 4 ACCESS 0
	//ADD OPTION aRotina Title "Excluir"    ACTION "VIEWDEF." + cModelo OPERATION 5 ACCESS 0
	ADD OPTION aRotina Title "Imprimir" ACTION "VIEWDEF." + cModelo OPERATION 8 ACCESS 0
	ADD OPTION aRotina Title "Job integração API" ACTION "Eval(bIntegraApi)" OPERATION 7 ACCESS 0
	ADD OPTION aRotina Title "Job integração Abastecimento" ACTION "Eval(bIntegraAbast)" OPERATION 7 ACCESS 0
	ADD OPTION aRotina Title "Ativar / Cancelar" ACTION "Eval(bInativar)" OPERATION 7 ACCESS 0
	//ADD OPTION aRotina Title "Copiar"     ACTION "VIEWDEF." + cModelo OPERATION 9 ACCESS 0

Return(aRotina)

/*
Função ModelDef.
*/
Static Function ModelDef()

	Local oModel       := nil
	Local cAliasZZ2    := ALIAS_FORM
	Local cIdModelForm := ID_MODEL_FORM
	Local cIdModelo    := ID_MODELO
	Local cTitulo      := "Log API Fon Prime - Abastecimento Posto Interno"
	Local oFormStru    := FWFormStruct(1,cAliasZZ2)

	oModel := MPFormModel():New(cIdModelo,/*bPre*/,/*bPos*/,/*bCommit*/,/*bCancel*/)
	oModel:AddFields(cIdModelForm,/*cOwner*/,oFormStru)
	oModel:GetModel(cIdModelForm):SetDescription(cTitulo)
	oModel:SetDescription(cTitulo)
	oModel:SetPrimaryKey({})

Return(oModel)

/*
Função ViewDef.
*/
Static Function ViewDef()

	Local oView        := nil
	Local cAliasZZ2    := ALIAS_FORM
	Local cModelo      := MODELO
	Local cIdModelForm := ID_MODEL_FORM
	Local cIdViewForm  := ID_VIEW_FORM
	Local oModel       := FWLoadModel(cModelo)
	Local oFormStru    := FWFormStruct(2,cAliasZZ2)

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField(cIdViewForm,oFormStru,cIdModelForm)
	oView:CreateHorizontalBox("TELA",100)
	oView:SetOwnerView(cIdViewForm,"TELA")

Return(oView)

/*
Funcao para Ativar ou Inativar o Status da Integracao.
*/
Static Function AtualizaStatusIntegracao()

	Local aArea        := lj7GetArea({"ZZ2"})
	Local cStatus      := ZZ2->ZZ2_INTSTA
	Local cTitulo      := "Atualiza Status Integração"
	Local cStatusNovo  := ""

	If cStatus == "I"
		FWAlertWarning("Registro com Status integrado!",cTitulo)
	ElseIf cStatus == "E" 
		If FWAlertYesNo("Registro com Status E (Erro). Deseja cancelar o registro de Abastecimento?",cTitulo)
			cStatusNovo := "C"
		EndIf
	ElseIf cStatus == "R" 
		If FWAlertYesNo("Registro com Status R (Reprocessar). Deseja cancelar o registro de Abastecimento?",cTitulo)
			cStatusNovo := "C"
		EndIf
	ElseIf cStatus == "C"
		If FWAlertYesNo("Registro encontra-se com Status cancelado. Deseja reprocessar novamente?",cTitulo)
			cStatusNovo := "R"
		EndIf
	ElseIf cStatus == "P"
		FWAlertWarning("Registro com Status P (Pendente Integração). Será processado na próxima execução do Job Abastecimento!",cTitulo)
	EndIf

	If !Empty(cStatusNovo)
		dbSelectArea("ZZ2")
		If Reclock("ZZ2",.F.)
			ZZ2->ZZ2_INTSTA := cStatusNovo
		EndIf
	EndIf

	lj7RestArea(aArea)

Return
