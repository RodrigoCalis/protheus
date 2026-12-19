#INCLUDE "protheus.ch"
#INCLUDE "totvs.ch"
#INCLUDE "topconn.ch"
#INCLUDE "fwmvcdef.ch"

#DEFINE MODELO        "LOGAPIREST"
#DEFINE ID_MODELO     "MLOGAPIREST"

#DEFINE ALIAS_FORM    "ZZ1"

#DEFINE ID_MODEL_FORM "ID_MODEL_FORM" + ALIAS_FORM
#DEFINE ID_VIEW_FORM  "ID_VIEW_FORM"  + ALIAS_FORM

Static 	cTitulo := "Integracao Portal Eco Primos x Protheus"

/*/{Protheus.doc} LOGAPIREST
Rotina em MVC para visualizacao do Log WebService REST - Integração Portal ECOPRIMOS x Protheus (tabela ZZ1).
@type function
@author Cristiano Pedroni
@since 28/01/2025
@version 1.0
@return Nil
/*/

User Function LOGAPIREST(aDadosZZ1,nOpc)

	Local oBrowse     := nil
	Local cAlias      := ALIAS_FORM
	Local cModelo     := MODELO
	Local lCadDadAuto := .T.

	Default aDadosZZ1 := {}
	Default nOpc      := 0

	lCadDadAuto := Len(aDadosZZ1) > 0 .and. nOpc > 0

	If lCadDadAuto
		aRotina := FWLoadMenuDef(cModelo)
		oModel  := FWLoadModel(cModelo)
		FWMVCRotAuto(oModel, cAlias, nOpc, {{"ID_MODEL_FORMZZ1", aDadosZZ1}})
		//aRotina := fwLoadMenuDef(cModelo)
		//FwMvcRotAuto(fwLoadModel(cModelo) ,cAlias ,nOpc ,aDadosZZ1 ,/*lSeek*/.f. ,/*,lPosaRot*/)
	Else
		oBrowse := FWMBrowse():New()
		oBrowse:SetAlias(cAlias)
		oBrowse:SetMenuDef(cModelo)
		oBrowse:SetDescription(cTitulo)
		oBrowse:AddLegend( "ZZ1->ZZ1_INTCOD == '0' ", "GREEN", "Integrado com Sucesso" )
		oBrowse:AddLegend( "ZZ1->ZZ1_INTCOD == '1' ", "RED" , "Integrado com Erro" )
		oBrowse:Activate()
	EndIf

Return Nil

/*
Função MenuDef.
*/
Static Function MenuDef()

	Local aRotina := {}
	Local cModelo := MODELO

	ADD OPTION aRotina Title "Visualizar" ACTION "VIEWDEF." + cModelo OPERATION 2 ACCESS 0
	ADD OPTION aRotina Title "Incluir"    ACTION "VIEWDEF." + cModelo OPERATION 3 ACCESS 0
	//ADD OPTION aRotina Title "Alterar"    ACTION "VIEWDEF." + cModelo OPERATION 4 ACCESS 0
	//ADD OPTION aRotina Title "Excluir"    ACTION "VIEWDEF." + cModelo OPERATION 5 ACCESS 0
	ADD OPTION aRotina Title "Imprimir"   ACTION "VIEWDEF." + cModelo OPERATION 8 ACCESS 0
	//ADD OPTION aRotina Title "Copiar"     ACTION "VIEWDEF." + cModelo OPERATION 9 ACCESS 0

Return(aRotina)

/*
Função ModelDef.
*/
Static Function ModelDef()

	Local oModel       := nil
	Local cAlias       := ALIAS_FORM
	Local cIdModelForm := ID_MODEL_FORM
	Local cIdModelo    := ID_MODELO
	Local oFormStru    := FWFormStruct(1,cAlias)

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
	Local cAlias       := ALIAS_FORM
	Local cModelo      := MODELO
	Local cIdModelForm := ID_MODEL_FORM
	Local cIdViewForm  := ID_VIEW_FORM
	Local oModel       := FWLoadModel(cModelo)
	Local oFormStru    := FWFormStruct(2,cAlias)

	oView := FWFormView():New()
	oView:SetModel(oModel)
	oView:AddField(cIdViewForm,oFormStru,cIdModelForm)
	oView:CreateHorizontalBox("TELA",100)
	oView:SetOwnerView(cIdViewForm,"TELA")

Return(oView)



