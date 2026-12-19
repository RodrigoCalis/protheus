#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} TAfericao
Tela para realizar a Aferição

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
User Function TAfericao()
    Local oTAfericao := TAfericao():new_TAfericao()

    oTAfericao:create_TAfericao()
Return

/*/{Protheus.doc} Classe TAfericao
Classe

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Class TAfericao
    data cMotorista 
    data cTransp   
    data nTara      
    data cPlaca     
    data cCodCac
    Data lConfirma
    Data oDlg
    data oExecAfericao
    Data cError

	Method new_TAfericao() Constructor      
    Method build_TAfericao()
    Method store_TAfericao()
    Method create_TAfericao()  
    Method validate_TAfericao()
    method exec_TAfericao()
    method loadAfericao_TAfericao()
    method qryZ96_TAfericao()
    method validaAfericao_TAfericao()
    method validaQtdAfericao_TAfericao()
    method ValidCampos_TAfericao()
    method vldComboBal_TAfericao()

EndClass

/*/{Protheus.doc} new_TAfericao
Constructor

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method new_TAfericao() Class TAfericao
    ::lConfirma := .F.

    ::cMotorista := Space(TamSX3("Z99_MOTORI")[1])
    ::cTransp    := Space(TamSX3("Z99_TRANSP")[1])
    ::nTara      := Strzero(0,9)
    ::cPlaca     := Space(TamSX3("Z99_PLACA") [1])
    ::cCodCac    := Space(TamSx3('Z97_NUMCAC')[1])

    ::cError := ""

Return

/*/{Protheus.doc} create_TAfericao
Metodo principal da tela

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method create_TAfericao() Class TAfericao
Private cMotorista := Space(TamSx3('Z97_CODMOT')[1])

    if( Empty(::cError) )
        ::validate_TAfericao()
    endIf

    if( Empty(::cError) )
        ::loadAfericao_TAfericao()
    endIf

    if(Empty(::cError))

        if( Empty(::cError) )
            ::build_TAfericao()
        endIf
		
	else
        
        Aviso("Eco Primos - Operação inválida", ::cError, {"OK"}, 3, FunDesc())

    endif

Return

/*/{Protheus.doc} validate_TAfericao
Metodo para validacao da abertura

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method validate_TAfericao() Class TAfericao

    /*
       if(Empty(::cError))

            ::validaAfericao_TAfericao()

       endif
    */
    
       if(Empty(::cError)) .And. Z99->Z99_TPTRANSP = '2'

         ::validaQtdAfericao_TAfericao()

       endif
    
Return ::cError

/*/{Protheus.doc} validate_TAfericao
Metodo para validacao da abertura

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method validaAfericao_TAfericao() Class TAfericao

local cQuery := ""
local cAliasZ97 := GetNextAlias()
       

    cQuery += CRLF + " SELECT Z97_NUMCAC                                     "
    cQuery += CRLF + " FROM "         + RetSqlName("Z97") +" Z97             "
    cQuery += CRLF + " WHERE Z97_COD  = '"+ Z99->Z99_COD +"'                 "
    cQuery += CRLF + " AND Z97_FILIAL = '"+xFilial("Z97")+"'                 "
    cQuery += CRLF + " AND Z97_PFIM   != 'S'                                 "
    cQuery += CRLF + " AND Z97.D_E_L_E_T_=''                                 "

    TcQuery cQuery New Alias (cAliasZ97)


    If !empty((cAliasZ97)->Z97_NUMCAC)

            ::cError :=" Há pesagem em aberto, finalize para realizar uma nova aferição."
            
    endif

    if( Select (cAliasZ97) > 0 )
		    (cAliasZ97) ->( DbCloseArea() )
	endIf
    
Return ::cError

/*/{Protheus.doc} validate_TAfericao
Metodo para validacao da abertura

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method validaQtdAfericao_TAfericao() Class TAfericao

local cQuery := ""
local cAliasZ98 := GetNextAlias()
local cAliasZ97 := GetNextAlias()
local nQtdAfer  := 0
local nQtdItens := 0
       

    cQuery += CRLF + " SELECT COUNT(*) as ITENS                              "
    cQuery += CRLF + " FROM "         + RetSqlName("Z98") +" Z98             "
    cQuery += CRLF + " WHERE Z98_COD = '"+Z99->Z99_COD+"'                    "
    cQuery += CRLF + " AND Z98_FILIAL = '"+xFilial("Z98")+"'                 "
    cQuery += CRLF + " AND Z98.D_E_L_E_T_=''                                 "

    TcQuery cQuery New Alias (cAliasZ98)

    
    nQtdItens := (cAliasZ98)->ITENS

    if( Select (cAliasZ98) > 0 )
		    (cAliasZ98) ->( DbCloseArea() )
	endIf
    
    cQuery := ""
    cQuery += CRLF + " SELECT COUNT(*) as AFERIC                             "
    cQuery += CRLF + " FROM "         + RetSqlName("Z97") +" Z97             "
    cQuery += CRLF + " WHERE Z97_COD  = '"+ Z99->Z99_COD +"'                 "
    cQuery += CRLF + " AND Z97_FILIAL = '"+xFilial("Z97")+"'                 "
    cQuery += CRLF + " AND Z97.D_E_L_E_T_=''                                 "

    TcQuery cQuery New Alias (cAliasZ97)

    nQtdAfer := (cAliasZ97)->AFERIC

    if( Select (cAliasZ97) > 0 )
		    (cAliasZ97) ->( DbCloseArea() )
	endIf
    

                if nQtdAfer = nQtdItens .And. Z99->Z99_TPTRANSP = '1'

                    ::cError := "Não há aferições pendentes." 

                endif
Return ::cError

/*/{Protheus.doc} loadAfericao_TAfericao
Metodo para gravar carregar dados na tela

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
method loadAfericao_TAfericao() class TAfericao
Local nTara :=  ::qryZ96_TAfericao()

        DbSelectArea("Z97")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

            if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

                    cMotorista   := Z97->Z97_CODMOT
                    ::cTransp    := Z97->Z97_TRANSP
                    ::cPlaca     := Z97->Z97_PLACA

                    if nTara  > 0

                        ::nTara := nTara

                    endif
                    
            Endif


return

/*/{Protheus.doc} store_TAfericao
Metodo para gravar os registros na tela

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method store_TAfericao() Class TAfericao

    
        if( Empty(::cError) .AND. ::lConfirma  )

            ::exec_TAfericao()

        endif

        if Empty(::cError)  

            ::oDlg:End()
        else 

            ::cError := ""

        endif

Return




/*/{Protheus.doc} exec_TAfericao
Metodo para gravar os registros na tela

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
method exec_TAfericao() class TAfericao

        ::oExecAfericao 		:= ExecAfericao():new_ExecAfericao()

            ::oExecAfericao:cTransp       := ::cTransp
            ::oExecAfericao:cPlaca        := ::cPlaca
            ::oExecAfericao:cMotorista    := cMotorista
            ::oExecAfericao:nTara         := ::nTara
            ::oExecAfericao:cCodCac       := ::cCodCac
            ::oExecAfericao:cEmbarque     := Z99->Z99_COD
            ::oExecAfericao:cTipoPesagem  := iif(nOpcBal="Balança","B","M")

        ::oExecAfericao:manregis_ExecAfericao()

        ::cError:= ::oExecAfericao:cError

return

/*/{Protheus.doc} build_TAfericao
Metodo para montar a tela

@author Victor S Henrique - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method build_TAfericao() Class TAfericao
    Local oCancel
    Local oTransp
    Local oGetWeight
    Local oGroup
    Local oPlaca
    Local oSayTransp
    Local oSayPlaca
    Local oSayWeightUnit
    Local oSubmit
    Local oMotorista
    Local oTara
    Local oCodCac
    Local oSayCodCac
    
    Private oRadMenu1
    Private aItens:={"Balança","Manual"}
    Private nOpcBal:="Balança"


    Private cDecTransp
    Private cNomMot
    Private cDescPla

    DEFINE MSDIALOG ::oDlg TITLE "TOTVS" FROM 000, 000  TO 200, 436 COLORS 0, 16777215 PIXEL

        iif(!empty(::cTransp),::ValidCampos_TAfericao(::cTransp,1),"")
        iif(!empty(::cPlaca),::ValidCampos_TAfericao(::cPlaca,2),"")
        iif(!empty(cMotorista),::ValidCampos_TAfericao(cMotorista,3),"")


        @ 001, 001 GROUP oGroup TO 96, 210 PROMPT "Aferição Entrada" OF ::oDlg COLOR 0, 16777215 PIXEL

        @ 007, 160 BUTTON oCancel       PROMPT "Salvar"   ACTION ( ::lConfirma := .T.,::store_TAfericao() )SIZE 037, 012 OF ::oDlg PIXEL
                                                            
        @ 007, 120 BUTTON oSubmit       PROMPT "Sair" ACTION ( ::lConfirma := .F., ::oDlg:End() )SIZE 037, 012 OF ::oDlg PIXEL
        
        @ 024, 005 SAY oSayTransp       PROMPT "Transportadora" SIZE 040, 007 OF ::oDlg COLORS 0, 16777215          PIXEL
        @ 022, 050 MSGET oTransp        VAR ::cTransp          SIZE 40, 010 OF ::oDlg Valid iif(empty(::cTransp),cDecTransp:="",::ValidCampos_TAfericao(::cTransp,1)) COLORS 0, 16777215 F3 "SA4"  PIXEL
        @ 024, 100 SAY oSayTransp       PROMPT cDecTransp SIZE 030, 007 OF ::oDlg COLORS 0, 16777215          PIXEL
        
        @ 039, 005 SAY oSayPlaca        PROMPT "Placa"          SIZE 030, 007 OF ::oDlg COLORS 0, 16777215          PIXEL
        @ 037, 050 MSGET oPlaca         VAR ::cPlaca     SIZE 040, 010 OF ::oDlg Valid iif(empty(::cPlaca),"",::ValidCampos_TAfericao(::cPlaca,2)) COLORS 0, 16777215   F3 "DA3"      PIXEL
        @ 040, 100 SAY oSayTara         PROMPT cDescPla      SIZE 050, 007 OF ::oDlg COLORS 0, 16777215          PIXEL

        @ 054, 005 SAY oSayTara         PROMPT "Motorista"      SIZE 030, 007 OF ::oDlg COLORS 0, 16777215          PIXEL
        @ 052, 050 MSGET oMotorista     VAR cMotorista      SIZE 040, 010 OF ::oDlg Valid iif(empty(cMotorista),cNomMot:="",::ValidCampos_TAfericao(cMotorista,3)) COLORS 0, 16777215    F3 "DA4"           PIXEL
        @ 054, 100 SAY oSayTara         PROMPT cNomMot      SIZE 050, 007 OF ::oDlg COLORS 0, 16777215          PIXEL

        @ 069, 005 SAY oSayCodCac         PROMPT "Cacamba"      SIZE 030, 007 OF ::oDlg COLORS 0, 16777215            PIXEL
        @ 067, 050 MSGET oCodCac          VAR ::cCodCac     When iif(Z99->Z99_TPTRANSP='1',.T.,.F.) SIZE 040, 010 OF ::oDlg Valid (empty(::cCodCac ),::ValidCampos_TAfericao(::cCodCac ,4),::ValidCampos_TAfericao(::cCodCac ,4)) COLORS 0, 16777215     F3 "Z95"     PIXEL

        @ 063, 100 COMBOBOX oEdit1 VAR nOpcBal ITEMS aItens When ::vldComboBal_TAfericao() SIZE 040, 030 OF ::oDlg Valid iif( nOpcBal="Balança" ,oTara:Disable(), oTara:Enable()) PIXEL COLORS 0, 16777215
           
        @ 085, 005 SAY oSayMotorista    PROMPT "Peso Tara"      SIZE 030, 007 OF ::oDlg COLORS 0, 16777215          PIXEL
        @ 082, 050 MSGET oTara          VAR ::nTara  When iif(nOpcBal="Balança",.F.,::vldComboBal_TAfericao())  SIZE 040, 010 OF ::oDlg  COLORS 0, 16777215             PIXEL
     
        @ 085, 112 SAY oSayWeightUnit   PROMPT "Kg"             SIZE 025, 007 OF ::oDlg COLORS 0, 16777215          PIXEL

        if Z99->Z99_TPTRANSP='2'

            @ 082, 125 BUTTON oGetWeight    PROMPT "Buscar Peso"  ACTION ( ::nTara:=PegaPeso(), oTara:Refresh() ) when  iif(nOpcBal="Balança",.T.,.F.)   SIZE 037, 012 OF ::oDlg PIXEL

        else

            @ 082, 125 BUTTON oGetWeight    PROMPT "Buscar Peso"  ACTION ( ::nTara:=PegaPeso(), oTara:Refresh() ) when  iif(nOpcBal="Balança" .And.!empty(::cCodCac) ,.T.,.F.)   SIZE 037, 012 OF ::oDlg PIXEL
            
        endif

        iif( nOpcBal="Balança" ,oTara:Disable(), oTara:Enable())
        
    ACTIVATE MSDIALOG ::oDlg CENTERED

Return

//Modificado por Dias 28.03.2023
//Inclusa da Rotina para Chamada de Integracao com a Balanca
//Modificado por David de Oliveira - Geeker Company - Adicionado balanças Genova - TCP/IP
Static Function PegaPeso()
Local nPeso            := 0
Local oTlBalancas      := nil
Local oTlBalGenova := nil
Local cBalanca         := ""
Local cPlataforma      := ""
Local cBalIP           := .T.
local cClientIP        := GetClientIP()
local cNomePC          := GetComputerName()
//Local cCompBalIP       := GetMv("MV_XIPPCB",.F.,'192.168.7.150')
Local cCompBalSerial   := UPPER(GetMv("MV_XNOMPCB",.F.,'192.168.7.150'))

//Supinf12!@@
 //   if cClientIP $ cCompBalIP
    if cNomePC $ cCompBalSerial

        cBalIP := .F.

    endif

    if cBalIP
        
        oTlBalGenova := TlBalGenova():new_TlBalGenova()

        oTlBalGenova:build_TlBalGenova()

        if empty(oTlBalGenova:cBalanca) .Or. empty(oTlBalGenova:cPlataforma)

             Alert("Operação cancelada, nenhuma balança/plataforma foi selecionada")
            
        else

            cBalanca    := oTlBalGenova:cBalanca
            cPlataforma := oTlBalGenova:cPlataforma

            If ExistBlock("TlPesagemIP")
                nPeso := u_TlPesagemIP(cBalanca,cPlataforma,alltrim(Z99->Z99_PLACA),padl(Z99->Z99_COD,10,'0'))//U_BalancaGenova(cBalanca,cPlataforma,alltrim(Z99->Z99_PLACA),padl(Z99->Z99_COD,10,'0'))
            Else
                nPeso := 0
            Endif
    
        endif


    else 

        oTlBalancas := TlBalancas():new_TlBalancas()

        oTlBalancas:build_TlBalancas()

        cBalanca := oTlBalancas:cConfigBalanca

        If ExistBlock("TelaBalanca")
            nPeso := U_TelaBalanca(1,cBalanca)
        Else
            nPeso := 0
        Endif

    endif

Return(nPeso)

//Modificado por Dias 28.03.2023
//Inclusa da Rotina para Chamada de Integracao com a Balanca
method vldComboBal_TAfericao() class TAfericao 
Local lRet  := .T.

        if empty(::nTara)

            lRet:=.T.

        else

                if valtype(::nTara ) = 'N'

                    if ::nTara > 0

                        lRet:= .F.

                    endif                    

                endif

        endif


Return lRet

method ValidCampos_TAfericao(cVar,nOpc) class TAfericao 

    if nOpc = 1

            DbSelectArea("SA4")
            DbSetOrder(1)

            If !SA4->(DbSeek(xFilial("SA4")+cVar))

                alert( "Transportadora inválida ")

            else

                cDecTransp := SA4->A4_NREDUZ 

            endif

    elseif nOpc = 2

            DbSelectArea("DA4")
            DbSetOrder(1)
            
            If !DA3->(DbSeek(xFilial("DA3")+cVar))

                alert( "Veículo inválido " )


            else

                if !empty(DA3->DA3_MOTORI)
                
                    cMotorista := DA3->DA3_MOTORI
                    cNomMot:= ALLTRIM(POSICIONE("DA4",1,xFilial("DA4")+DA3->DA3_MOTORI,'DA4_NREDUZ'))

                endif

                cDescPla := Alltrim(Posicione("DA3",1,xFilial("DA3")+cVar,"DA3_PLACA"))

            endif
       
    elseif nOpc = 3
                       
            DbSelectArea("DA3")
            DbSetOrder(1)

            If !DA4->(DbSeek(xFilial("DA4")+cVar))

                alert( "Código do motorista inválido " )

            else
            
                 cNomMot:= ALLTRIM(POSICIONE("DA4",1,xFilial("DA4")+cMotorista,'DA4_NREDUZ'))

            endif
    else    
            DbSelectArea("Z95")
            DbSetOrder(1)

            If !Z95->(DbSeek(xFilial("Z95")+cVar))

                alert( "Número da caçamba inválido " )
            else

                ::nTara  := ::qryZ96_TAfericao()
            
                 if  ::nTara = 0    

                        ::nTara      := Strzero(0,9)

                 endif

            endif

            
    endif

return

/*/{Protheus.doc} qryZ96_TAfericao
Funcao calcula peso total
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method qryZ96_TAfericao() class TAfericao 
Local cAliasZ96 := GetNextAlias()
Local cQuery    := " "
Local nPeso     := 0

			cQuery :=        "													 						"
			cQuery += CRLF + " SELECT TOP 1 Z96_PESO                                        	        "
			cQuery += CRLF + " FROM "+ RetSqlName("Z96") +"	Z96 				 						"
			cQuery += CRLF + " WHERE											 						"
			cQuery += CRLF + "         Z96.Z96_COD ='"+Z99->Z99_COD+"'							 		"
            
            if Z99->Z99_TPTRAN = '1'    
                 cQuery += CRLF + " AND Z96.Z96_NUMCAC  = '"+::cCodCac+"'       	                 	"
			endif
            
            cQuery += CRLF + " AND Z96.D_E_L_E_T_  = ''       	                 						"
            cQuery += CRLF + " ORDER BY Z96_SEQPES DESC         	                 					"

			TcQuery cQuery New Alias (cAliasZ96)

            nPeso:= (cAliasZ96)->Z96_PESO

return nPeso
