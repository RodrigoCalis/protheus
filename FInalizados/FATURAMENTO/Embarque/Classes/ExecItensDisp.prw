#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} ExecItensDisp
gravar afericao
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
class ExecItensDisp

    data aDados

	data cFil
 	data cPedido 
 	data cCliente
 	data cLoja   
	data cItem   
	data cProduto
 	data nQtd
 	data nQtdPrev
	data cNomCli	
	data cDescProd 
	data cTpTransp
	data dDtAgenda
	data cEmbarque
	data nQtdCac
	data seqSC9
	

    data oProgBar
	data oAtuStatus
	data oDlg

    data cErro
    data cPerg
	data lConfirma
    
	data S_AGEND
	data S_CARREG
	data S_PESAGEM
	data S_PCONCLUI
	data S_VDIRETA
	data S_FAT

	method new_ExecItensDisp() constructor

    method manRegis_ExecItensDisp()
 
	method pergunte_filtro()
    method SeqId_ExecItensDisp()
	method comit_ExecItensDisp()
	method atuSC9_ExecItensDisp()
	method compEmbarque_ExecItensDisp()
	method execStatus_AtuStatus()
	method valid_ExecItensDisp()
	method compEmb_ExecItensDisp()
	method exec_ExecItensDisp()
	method validComp_ExecItensDisp()
	
    method pergunte()

endclass

/*/{Protheus.doc} new_ExecItensDisp
Metodo construtor
@author David de Oliveira - Geeker Company
@since 01/02/2023 
@version 1.0
/*/
method new_ExecItensDisp() class ExecItensDisp

    ::cErro     := ""
    ::cPerg		:= "EXECITENSDISP"

	::dDtAgenda:= stod("")
	::cTpTransp:= ""
	::nQtdCac  := 0

	::S_AGEND	:= 'EA' //Embarque Agendado

return

/*/{Protheus.doc} getTamTela
Metodo para manipulação de registros

@author Geeker Company - David de Oliveira	
@since 15/03/2023
@version 1.0
/*/

method manRegis_ExecItensDisp() class ExecItensDisp

	if empty(::cErro)
		::valid_ExecItensDisp()
	endif

	if empty(::cErro)
		::SeqId_ExecItensDisp()
	endif

	if empty(::cErro)
		::compEmbarque_ExecItensDisp()
	endif



return ::cErro


/*/{Protheus.doc} SeqId_ExecItensDisp
Sequencial Embarque

@author 	David de Oliveira - Geeker Company
@since 		08/03/2023
@version	1.0
/*/
method SeqId_ExecItensDisp() class ExecItensDisp
Local cSeqid        := GetSxeNum("Z99", "Z99_COD")

		::cEmbarque := cSeqid
   		ConfirmSX8()

Return 


/*/
compEmbarque_ExecItensDisp
@author Geeker
@since 22/03/2017 
@version 1.0
/*/
method compEmbarque_ExecItensDisp() class ExecItensDisp
		 	
	if(::compEmb_ExecItensDisp())		
	
	/*
		::dDtAgenda:= MV_PAR01
		::cTpTransp:= MV_PAR02
		::nQtdCac  := MV_PAR03
	*/
	else
		::cErro := "Cancelado pelo usuário"
	endIf
	
return 

/*/
@author Geeker
@since 22/03/2017 
@version 1.0
/*/
method pergunte() class ExecItensDisp
local aTpTransp	:= {"1=Própria","2=Terceiros"}
local aParamBox := {}
	
	AAdd(aParamBox,{1,"Data Agendamento",STod(""),,"iif(MV_PAR01<DDATABASE,.F.,.T.)",,"",50,.T.})	
	AAdd(aParamBox,{2,"Tipo Transportadora"    ,"1" , aTpTransp , 50, "", .T.})
	AAdd(aParamBox,{1,"Quantidade de Caçambas?","0",,"","","iif(MV_PAR02='2',.F.,.T.)",10,.F.})	

return ParamBox(aParamBox, "Complemento Agendamento",,,,,,,,::cPerg,.T.,.T.)	




/*/{Protheus.doc} exec_ExecItensDisp
gravação dos dados

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method exec_ExecItensDisp() class ExecItensDisp
	
		if empty(::cErro)

			::validComp_ExecItensDisp()

		endif

		if empty(::cErro)

			::oProgBar := MsNewProcess():New({|| ::cErro := ::comit_ExecItensDisp()},"","",.T.)
			::oProgBar:Activate()

		endif
		
		if empty(::cErro)

			::atuSC9_ExecItensDisp()

		endif

		if empty(::cErro)

			::oAtuStatus  := AtuStatus():new_AtuStatus()

			::oAtuStatus:execStatus_AtuStatus(::cEmbarque,::S_AGEND)

		endif

		if empty(::cErro)

				MSGINFO(" incluído com sucesso!" , "Agendamento: "+ ::cEmbarque,"Agendamento Incluído")
				::oDlg:End()

		else
				Aviso("Eco Primos - Operação inválida", ::cErro, {"OK"}, 3, FunDesc())
				::cErro :=""
		endif

	
return

/*/{Protheus.doc} validComp_ExecItensDisp
gravação dos dados

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method validComp_ExecItensDisp() class ExecItensDisp

	if empty(::cErro)

		if empty(::dDtAgenda)

			::cErro:= "Data agendamento em branco"

		endif

	endif
	
	if empty(::cErro)

		if ::cTpTransp != "Terceiros" .And.  ::nQtdCac = 0

			::cErro:= "informe o numero de caçambas"

		endif

	endif
		

return

/*/{Protheus.doc} comit_ExecItensDisp
gravação dos dados

@author Geeker Company - David de Oliveira
@since 15/03/2023
@version 1.0
/*/
method comit_ExecItensDisp() class ExecItensDisp
local nX   	 := 1
local lCabec := .F.



	For nX := 1 to len(::aDados) 

	
		if ::aDados[nX]:lok 

				//Cabeçalho
				if !lCabec
					DbSelectArea("Z99")
					
					Reclock("Z99",.T.)

						
						Z99->Z99_FILIAL		:= ::aDados[nX]:cFil
						Z99->Z99_COD		:= ::cEmbarque
						Z99->Z99_PEDIDO		:= ::aDados[nX]:cPedido
						Z99->Z99_CLIENT		:= ::aDados[nX]:cCliente
						Z99->Z99_NOMCLI		:= alltrim(::aDados[nX]:cNomCli)
						Z99->Z99_LOJA		:= ::aDados[nX]:cLoja
						Z99->Z99_TPTRAN		:= iif(::cTpTransp = 'Terceiros','2','1')
						Z99->Z99_DTAGEN		:= ::dDtAgenda
						Z99->Z99_QTDCAC		:= ::nQtdCac 
						Z99->Z99_DATA		:= Date()
						Z99->Z99_HORA		:= Time()
						Z99->Z99_USREMB		:= alltrim(UsrRetName(RetCodUsr()))

					Z99->(MsUnlock())

					lCabec:=.T.
				endif
				
				//Itens
				if  ::aDados[nX]:lok
				
					DbSelectArea("Z98")		
					Reclock("Z98",.T.)

							Z98->Z98_FILIAL		:= ::aDados[nX]:cFil
							Z98->Z98_COD		:= ::cEmbarque
							Z98->Z98_PEDIDO		:= ::aDados[nX]:cPedido
							Z98->Z98_ITEM		:= ::aDados[nX]:cItem
							Z98->Z98_PRODUTO	:= ::aDados[nX]:cProduto
							Z98->Z98_NOMPRD		:= alltrim(Posicione("SB1", 1, xFilial("SB1") +alltrim(::aDados[nX]:cProduto), "B1_DESC"))
							Z98->Z98_PESPRE   	:= ::aDados[nX]:nQtdPrev

					Z98->(MsUnlock())

				endif
		endif
		
	next nX
return 


/*/{Protheus.doc} atuSC9_ExecItensDisp
Atualiza SC9 com numero do embarque

@author 	David de Oliveira - Geeker Company
@since 		08/03/2023
@version	1.0
/*/
method atuSC9_ExecItensDisp() class ExecItensDisp
Local nY     := 1
Local seqSC9 :=''
local cAliasTmp := GetNextAlias() 

	For nY := 1 to len(::aDados) 

		if ::aDados[nY]:lok

            iif(Select(cAliasTmp)>0,(cAliasTmp)->(DbCloseArea()),Nil)

            cQuery :=		 "				   										   "
            cQuery += CRLF + " SELECT R_E_C_N_O_ as RECNO                              "
            cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
            cQuery += CRLF + " WHERE C9_PEDIDO   = '"+ ::aDados[nY]:cPedido +"'        "
			cQuery += CRLF + " AND   C9_PRODUTO  = '"+ ::aDados[nY]:cProduto+"'        "
			cQuery += CRLF + " AND   C9_ITEM	 = '"+ ::aDados[nY]:cItem+"'           "
            cQuery += CRLF + " AND   C9_FILIAL   = '" + xFilial("SC9")+"'              "
            cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
            cQuery += CRLF + " AND   C9_XEMBARQ  = ''   			       			   "
            cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
            cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

            TcQuery cQuery New Alias (cAliasTmp)

			If !empty((cAliasTmp)->RECNO)

					dbSelectArea("SC9")
					SC9->(DbGoTo((cAliasTmp)->RECNO))

					Reclock("SC9",.F.)

							SC9->C9_XEMBARQ	:= ::cEmbarque

					SC9->(MsUnlock())
			endif
			
		endif

	next nY
		/*
			DbSelectArea("SC9")
			DbSetOrder(2) //C9_FILIAL+C9_CLIENTE+C9_LOJA+C9_PEDIDO+C9_ITEM

			If(SC9->(DbSeek(xFilial("SC9")+;
							::aDados[nY]:cCliente+;
							::aDados[nY]:cLoja+;
							::aDados[nY]:cPedido+;
							::aDados[nY]:cItem)))

				While SC9->(!Eof()) .And. SC9->C9_PEDIDO=::aDados[nY]:cPedido

				
					if empty(SC9->C9_XEMBARQ)

						seqSC9 := SC9->C9_SEQUEN

					endif

					SC9->(DbSkip())

				EndDo

			endif

			DbSelectArea("SC9")
			DbSetOrder(1) //C9_FILIAL+C9_PEDIDO+C9_ITEM+C9_SEQUEN+C9_PRODUTO+C9_BLEST+C9_BLCRED                                                                                             
			
			If(SC9->(DbSeek(xFilial("SC9")+;
							::aDados[nY]:cPedido+;
							::aDados[nY]:cItem+;
							seqSC9+;
							::aDados[nY]:cProduto)))
				
				Reclock("SC9",.F.)

					SC9->C9_XEMBARQ	:= ::cEmbarque

				SC9->(MsUnlock())

			endif

		endif
*/
	
	

return ::cErro

/*/{Protheus.doc} valid_ExecItensDisp
metodo para validar itens

@author 	David de Oliveira - Geeker Company
@since 		08/03/2023
@version	1.0
/*/
method valid_ExecItensDisp() class ExecItensDisp
local nY
local lRet :=.F.


		For nY := 1 to len(::aDados) 

			if ::aDados[nY]:lok

				lRet := .T.
				exit

			endif

		next nY


		if !lRet

			::cErro += "Selecione algum item para agendamento"

		endif


return ::cErro





Method compEmb_ExecItensDisp() Class ExecItensDisp
    Local oCancel
    Local oDataAgen
    Local oGroup
    Local oCac
    Local oSayData
    Local oQtdCac
	Local aItens:={"Própria","Terceiros"}
    
    Local oSubmit
    
    Private oRadMenu1

    DEFINE MSDIALOG ::oDlg TITLE "TOTVS" FROM 000, 000  TO 240, 400 COLORS 0, 16777215 PIXEL

        @ 001, 001 GROUP oGroup TO 110,190 PROMPT "Complemento Agendamento" OF ::oDlg COLOR 0, 16777215 PIXEL

        @ 007, 140 BUTTON oCancel       PROMPT "Salvar"   ACTION ( ::lConfirma := .T.,::exec_ExecItensDisp())SIZE 037, 012 OF ::oDlg PIXEL
                                                            
        @ 007, 100 BUTTON oSubmit       PROMPT "Sair" ACTION ( ::lConfirma := .F., ::oDlg:End() )SIZE 037, 012 OF ::oDlg PIXEL
        
        @ 025, 005 SAY oSayData         PROMPT "Data Agendamento" SIZE 040, 030 OF ::oDlg COLORS 0, 16777215          PIXEL
        @ 025, 050 MSGET oDataAgen      VAR ::dDtAgenda         SIZE 40, 010 OF ::oDlg Valid iif(::dDtAgenda<DDATABASE,.F.,.T.) COLORS 0, 16777215  PIXEL

		@ 045, 005 SAY oSayData         PROMPT "Tipo Transportadora" SIZE 040, 030 OF ::oDlg COLORS 0, 16777215          PIXEL                
		//@ 045, 050 RADIO oRadMenu1      VAR ::cTpTransp ITEMS "Própria","Terceiros" SIZE 092, 052 OF ::oDlg when iif(oRadMenu1:NOPTION=2,::nQtdCac:=0,::nQtdCac:=::nQtdCac)  COLOR 0, 16777215 PIXEL

        @ 045, 050 COMBOBOX oEdit1 VAR ::cTpTransp ITEMS aItens SIZE 040, 030 OF ::oDlg Valid iif( ::cTpTransp="Terceiros" , oCac:Disable(), oCac:Enable()) PIXEL COLORS 0, 16777215

		@ 070, 005 SAY oQtdCac          PROMPT "Quantidade de Caçambas"          SIZE 030, 030 OF ::oDlg COLORS 0, 16777215          PIXEL
        @ 075, 050 MSGET oCac           VAR ::nQtdCac     SIZE 010, 010 OF ::oDlg when iif(::cTpTransp="Terceiros" , ::nQtdCac:=0 ,::nQtdCac := ::nQtdCac )  COLORS 0, 16777215        PIXEL



    ACTIVATE MSDIALOG ::oDlg CENTERED

Return
