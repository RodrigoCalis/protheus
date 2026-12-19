#include 'protheus.ch'
#include 'topconn.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} TlCacamba
Cadastro de cacambas.

@author 	David de Oliveira - Geeker Company
@since 		30/01/2023
@version	1.0
/*/
user function TlCacamba()
	local oBrowse
	
	private aRotina	:= MenuDef()
	
	oBrowse := FWmBrowse():New()
	oBrowse:SetAlias( 'Z95' )	
	oBrowse:SetDescription('Cacambas')
		
	oBrowse:Activate()
return nil

static function MenuDef() 
	local aRotina := {} 
	 
	AAdd( aRotina, { 'Visualizar'			, 'VIEWDEF.TlCacamba'			, 0, 2, 0, NIL } )	
	AAdd( aRotina, { 'Incluir'				, 'VIEWDEF.TlCacamba'			, 0, 3, 0, NIL } )
	AAdd( aRotina, { 'Alterar'				, 'VIEWDEF.TlCacamba'			, 0, 4, 0, NIL } )
	AAdd( aRotina, { 'Excluir'    			, 'VIEWDEF.TlCacamba' 			, 0, 5, 0, NIL } )	
	AAdd( aRotina, { 'Imprimir'				, 'VIEWDEF.TlCacamba'			, 0, 8, 0, NIL } )
return aRotina 

static function ModelDef()
	local oStruZ95 	:= FWFormStruct( 1, 'Z95' )	
	local oModel		:= nil
	
	oModel := MPFormModel():New( 'Z95MODEL' )
	
	oModel:AddFields( 'Z95MASTER',,oStruZ95)
																						
	oModel:setPrimaryKey( {} )	
return oModel

static function ViewDef()
	local oModel	:= FWLoadModel( 'TlCacamba' )	
	local oStruZ95	:= FWFormStruct( 2, 'Z95' )	
	local oView		:= nil
	
	oView := FWFormView():New()
	
	oView:SetModel( oModel )
	
	oView:AddField( 'VIEW_Z95', oStruZ95, 'Z95MASTER' )		
	oView:CreateHorizontalBox( 'CABEC', 100 )
		
	oView:SetOwnerView( 'VIEW_Z95', 'CABEC' 	)	
return oView
