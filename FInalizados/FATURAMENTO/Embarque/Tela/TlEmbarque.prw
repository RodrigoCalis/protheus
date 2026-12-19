#include 'protheus.ch'
#include 'topconn.ch'
#include 'fwmvcdef.ch'

/*/{Protheus.doc} TlEmbarque
Tela embarque
@type function
@version 1.0
@author David de Oliveira - Geeker Company
@since 08/03/2023
@link https://gkcmp.com.br (Geeker Company)
@history 03/04/2023, Ademar Fernandes Jr, Implementado chamada do Relatorio Ticket Venda
@history 20/04/2023, Ademar Fernandes Jr, Implementado chamada do Monitor NF-e Sefaz
@return variant, Nil
/*/

User Function uEmbarque()
	local aButtons := {{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil},;
					{.F.,Nil},{.T.,'Confirmar'},{.T.,'Cancelar'},{.F.,Nil},;
					{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil},{.F.,Nil}}

	if alltrim(Z99->Z99_STATUS) $ ('NP/F')

		alert( "Agendamento faturado, alteração não permitida.")
		
	else

		FWExecView('Agendamento','TlEmbarque', 4 /*Altera*/,, {|| .T.},,,aButtons)
		
	Endif

return


user function TlEmbarque()
	local oBrowse
	private lAltCab := .T.
	private lAltZ98	:= .T.
	private lAltZ96	:= .T.
	private lAltZ97	:= .T.
	
	oBrowse := FWmBrowse():New()
	oBrowse:SetAlias('Z99' )
	oBrowse:SetDescription('Agendamento')

    oBrowse:AddLegend(" Z99->Z99_STATUS = 'EA'"	, "BR_CINZA"	, "Agendado")
	oBrowse:AddLegend(" Z99->Z99_STATUS = 'DC'"	, "BR_AMARELO"	, "Disp.Carregamento")
	oBrowse:AddLegend(" Z99->Z99_STATUS = 'DP'"	, "BR_VERDE"	, "Disp.Pesagem"	 )
	oBrowse:AddLegend(" Z99->Z99_STATUS = 'PC'"	, "BR_AZUL" 	, "Pesagem Concluída")
	oBrowse:AddLegend(" Z99->Z99_STATUS = 'VD'"	, "BR_VIOLETA"	, "Venda Direta" 	 )
	oBrowse:AddLegend(" Z99->Z99_STATUS = 'F' "	, "BR_VERMELHO"	, "Faturado"	 	 )
	oBrowse:AddLegend(" Z99->Z99_STATUS = 'NP' ", "BR_PINK"	    , "NF não autorizada")

	oBrowse:Activate()

return (.T.)

static function MenuDef() 
	local aRotina := {} 
	 
	AAdd( aRotina, { 'Visualizar'			, 'VIEWDEF.TlEmbarque'						, 0, 2, 0, NIL } )	 	
	AAdd( aRotina, { 'Incluir'				, 'u_TlItensDisp'									, 0, 3, 0, NIL } ) 
	AAdd( aRotina, { '1-Aferic. Entrada'	, 'u_TAfericao'										, 0, 7, 0, NIL } ) 
	AAdd( aRotina, { '2-Carregamento' 		, 'u_TlCarregamento'			    				, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { '3-Pesagem'			, 'u_TlItensPesagem'			    				, 0, 1, 0, NIL } ) 
	AAdd( aRotina, { '4-Faturar Agendamento', 'u_uExecFatAut'			        				, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { '# Relat Ticket Venda'	, 'u_EcoRelVend({Z99->Z99_FILIAL,Z99->Z99_COD})'	, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { '# Monitor NF-e Sefaz'	, 'SPEDNFE'											, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { '# DANFE'				, 'u_uImpDanfe'										, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { '# BOLETO'				, 'u_ImpBolEmb'										, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { '# Anexar Foto'		, 'u_ANEXDOC'										, 0, 8, 0, NIL } ) 
	AAdd( aRotina, { 'Alterar'				, 'u_uEmbarque'								        , 0, 4, 0, NIL } ) 
	AAdd( aRotina, { 'Excluir'				, 'VIEWDEF.TlEmbarque'								, 0, 5, 0, NIL } ) 
	AAdd( aRotina, { 'Legenda'				, 'u_Z99Legend'										, 0, 6, 0, NIL } ) 
 
return aRotina 

static function ModelDef()
	local oStruZ99 	 := FWFormStruct(1, 'Z99')
	local oStruZ98	 := FWFormStruct(1, "Z98")
	local oStruZ97	 := FWFormStruct(1, "Z97")
	local oStruZ96	 := FWFormStruct(1, "Z96")

	local oModel		:= nil

	oModel := MPFormModel():New( 'Z99MODEL',,{ |oModel| u_VldEmbarque(oModel)}, { |oModel| cusCommit(oModel) })	

	oModel:AddFields( 	'Z99MASTER',				, oStruZ99 )	
	oModel:AddGrid	( 	'Z98DETAIL', 'Z99MASTER'	, oStruZ98 )
	oModel:AddGrid	( 	'Z97DETAIL', 'Z99MASTER'	, oStruZ97 )
	oModel:AddGrid	( 	'Z96DETAIL', 'Z97DETAIL'	, oStruZ96 )

	oModel:SetRelation(	'Z98DETAIL',{	{'Z98_FILIAL'	, 'xFilial( "Z98" )'	}, {'Z98_COD'		, 'Z99_COD'	}}, Z98->(IndexKey( 1 )))

	oModel:SetRelation("Z97DETAIL", {{'Z97_FILIAL', 'xFilial( "Z97" )'	}, {"Z97_COD", "Z99_COD"}}, Z97->(IndexKey(1)))

    oModel:SetRelation("Z96DETAIL", {{'Z96_FILIAL', 'xFilial( "Z96" )'	}, {"Z96_COD", "Z99_COD"}, {"Z96_NUMCAC", "Z97_NUMCAC"}}, Z96->(IndexKey(1)))
	
	oModel:SetDescription('Agendamento')	

	oModel:GetModel("Z99MASTER"):SetDescription("Agendamento")
	oModel:GetModel("Z98DETAIL"):SetDescription("Pedidos")
    oModel:GetModel("Z97DETAIL"):SetDescription("Aferição de Entrada")
    oModel:GetModel("Z96DETAIL"):SetDescription("Pesagem")

	oModel:setPrimaryKey({'Z98_FILIAL', 'Z98_COD'})

	aAux := FwStruTrigger( "Z97_TRANSP" , "Z97_DESCTR" , "U_GATZ97(1)" )
	oStruZ97:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )

	aAux := FwStruTrigger( "Z97_CODMOT" , "Z97_NOMMOT" , "u_GATZ97(2)" )
	oStruZ97:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )

	aAux := FwStruTrigger( "Z97_PLACA" , "Z97_PLACA" , "u_GATZ97(3)" )
	oStruZ97:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )

	aAux := FwStruTrigger( "Z97_NUMCAC" , "Z97_NUMCAC" , "u_GATZ97(3)" )
	oStruZ97:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )

	aAux := FwStruTrigger( "Z97_PRODUT" , "Z97_PRODUT" , "u_GATZ97(4)" )
	oStruZ97:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )
	
	aAux := FwStruTrigger( "Z98_FARDO" , "Z98_FARDO" , "u_VLDZ98(1)" )
	oStruZ98:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )

	aAux := FwStruTrigger( "Z98_NUMCAC" , "Z98_NUMCAC" , "u_VLDZ98(2)" )
	oStruZ98:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )


	aAux := FwStruTrigger( "Z98_BAG" , "Z98_BAG" , "u_VLDZ98()" )
	oStruZ98:AddTrigger(   aAux[1] , aAux[2] , aAux[3] , aAux[4] )


	IF !INCLUI

		oStruZ99:SetProperty( 'Z99_COD',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_PEDIDO',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_NOMCLI',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_CLIENT',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_LOJA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_VENDIR',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_STATUS',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_DATA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_HORA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_USREMB',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_PLACA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_CAPMAX',MODEL_FIELD_WHEN,{||.F.})
		oStruZ99:SetProperty( 'Z99_FATLIB',MODEL_FIELD_WHEN,{||.F.})
		
			If Z99->Z99_TPTRAN = '2'
			
				oStruZ99:SetProperty( 'Z99_QTDCAC',MODEL_FIELD_WHEN,{||.F.})
				oStruZ97:SetProperty( 'Z97_NUMCAC',MODEL_FIELD_WHEN,{||.F.})

			endif
		
		oStruZ98:SetProperty( 'Z98_COD',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_ITEM',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_PRODUT',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_PESO',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_PEDIDO',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_DESKG',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_DESCP',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_NUMNF',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_SERNF',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_ITENF',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_FATLIB',MODEL_FIELD_WHEN,{||.F.})
		oStruZ98:SetProperty( 'Z98_NOMPRD',MODEL_FIELD_WHEN,{||.F.})

		oStruZ97:SetProperty( 'Z97_DECPLA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_COD',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_ITEM',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_NOMPRD',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_NOMMOT',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_DESCTR',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_TARA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_DATA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_TARA',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_USRAFE',MODEL_FIELD_WHEN,{||.F.})
		oStruZ97:SetProperty( 'Z97_HORA',MODEL_FIELD_WHEN,{||.F.})
		

	Endif

	oModel:SetOptional("Z96DETAIL", .T.)
	oModel:SetOptional("Z97DETAIL", .T.)

return oModel

static function ViewDef()
	local oModel	:= FWLoadModel( 'TlEmbarque' )
	local oStruZ99	:= FWFormStruct( 2, 'Z99' )	
	local oStruZ98	:= FWFormStruct( 2, 'Z98' )
	local oStruZ97	:= FWFormStruct( 2, 'Z97' )
	local oStruZ96	:= FWFormStruct( 2, 'Z96' ) 
	local oView		:= nil


	oView := FWFormView():New()
	
	oView:SetModel( oModel )

	oView:AddField('VIEW_CAB', oStruZ99, 'Z99MASTER')
	oView:AddGrid('VIEW_Z98', oStruZ98, 'Z98DETAIL')
	oView:AddGrid('VIEW_Z97', oStruZ97, 'Z97DETAIL')
	oView:AddGrid('VIEW_Z96', oStruZ96, 'Z96DETAIL')

	oView:CreateHorizontalBox("EMBARQUE", 20)
	oView:CreateHorizontalBox("PEDIDOS", 25)
	oView:CreateHorizontalBox("AFERICAO", 25)
	oView:CreateHorizontalBox("PESAGEM", 30)

	oView:SetOwnerView("VIEW_CAB", "EMBARQUE")
	oView:SetOwnerView("VIEW_Z98", "PEDIDOS")
	oView:SetOwnerView("VIEW_Z97", "AFERICAO")
	oView:SetOwnerView("VIEW_Z96", "PESAGEM")

	oView:EnableTitleView("VIEW_CAB")
    oView:EnableTitleView("VIEW_Z98", "Pedidos", 0)
    oView:EnableTitleView("VIEW_Z97", "Aferição de Entrada", 0)
	oView:EnableTitleView("VIEW_Z96", "Pesagem", 0)

	oStruZ97:RemoveField("Z97_NVLIN")

	oView:bAfterViewActivate := {|| u_GatInfos() }

return oView


User Function Z99Legend()

BrwLegenda("Status Processo", "Legenda", {{"BR_CINZA"		, "Agendado"},;
										  {"BR_AMARELO"		, "Disp.Carregamento"},;
                                    	  {"BR_VERDE"		, "Disp.Pesagem"},;
                                    	  {"BR_AZUL"		, "Pesagem Concluída"},;
                                    	  {"BR_VIOLETA"		, "Venda Direta"},;
										  {"BR_VERMELHO"	, "Faturado"},;
                                    	  {"BR_PINK"	    , "NF não autorizada"}})
Return

static function cusCommit( oModel )
	local lRet			:= .T.	
	local nOperation	:= oModel:GetOperation()        
    local oModCab   	:= oModel:getModel('Z99MASTER')
    local oModPrd   	:= oModel:getModel('Z98DETAIL')
    local oModAfer  	:= oModel:getModel('Z97DETAIL')
    local oModPeso  	:= oModel:getModel('Z96DETAIL')

	FWFormCommit(oModel)

	if( nOperation == MODEL_OPERATION_UPDATE )
		u_AjCpNvZ97( oModel )
	endIf

return lRet
