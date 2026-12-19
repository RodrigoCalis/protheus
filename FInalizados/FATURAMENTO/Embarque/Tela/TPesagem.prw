#include "totvs.ch"
#include "topconn.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} TPesagem
Tela para realizar a Pesagem

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
User Function TPesagem(aDados)
    local nx
    local oTPesagem := TPesagem():new_TPesagem(aDados)

    oTPesagem:aDados := aDados

    for nx:=1 to len(aDados)

        if aDados[nx]:lOk
            oTPesagem:cProduto  := alltrim(aDados[nx]:cProduto)
            oTPesagem:cDescProd := alltrim(Posicione("SB1", 1, xFilial("SB1") +alltrim(aDados[nX]:cProduto), "B1_DESC"))
            oTPesagem:cItem     := aDados[nx]:cItem
            oTPesagem:cCodCac   := aDados[nx]:cCodCac

        endif

    next nx

    oTPesagem:create_TPesagem()
Return

/*/{Protheus.doc} Classe TPesagem
Classe

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Class TPesagem

    Data cEmbarque
    Data cPedido
    Data cProduto
    Data nDescKG
    Data nDescP
    Data nPeso
    data nPesoL
    data cCodCac
    data aDados
    data cItem
    data nTara
    data nTotCarregado
    data nPesoProduto
    data cDescProd
    data nDescontos
    data nTaraBag
    data nBag

    Data lConfirma
    Data oDlg
    data oExecPesagem
    data oDadosPesagem
    Data cError

	Method new_TPesagem() Constructor      
    Method build_TPesagem()
    Method store_TPesagem()
    Method create_TPesagem()  
    Method validate_TPesagem()
    method getTara_TPesagem()
    method getQtdCarregada_TPesagem()
    method gatPeso_TPesagem()
    method gatDescP_TPesagem()
    method gatDesKg_TPesagem()
    method getTaraBag_TPesagem()
    method qryZ96()
    method qryZ97()

EndClass


/*/{Protheus.doc} new_TPesagem
Constructor

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method new_TPesagem() Class TPesagem
    ::lConfirma := .F.

    ::cEmbarque    := Z99->Z99_COD
    ::cPedido      := Z99->Z99_PEDIDO

    ::nDescKG      := Space(TamSX3("Z96_DESKG")[1])
    ::nDescP       := Space(TamSX3("Z96_DESCP")[1])
    ::nPeso        := Strzero(0,9)//space((TamSX3("Z96_PESO")[1]-3))
    ::cCodCac      := Space(TamSX3("Z96_NUMCAC")[1])
    ::nTara        := 0           
    ::nPesoProduto := 0
    ::nDescontos   := 0
    ::nBag         := 0
    ::nTaraBag     := 0

    ::cError := ""
Return

/*/{Protheus.doc} create_TPesagem
Metodo principal da tela

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method create_TPesagem() Class TPesagem

    if( Empty(::cError) )
        ::validate_TPesagem()
    endIf

    if( Empty(::cError) )
        ::getQtdCarregada_TPesagem()
    endIf
    
    if( Empty(::cError) )
        ::getTaraBag_TPesagem()
    endIf

    if( Empty(::cError) )
            ::getTara_TPesagem()
    endIf

    
    if( Empty(::cError) )
        ::build_TPesagem()
    endIf

Return

/*/{Protheus.doc} validate_TPesagem
Metodo para validacao da abertura

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method validate_TPesagem() Class TPesagem
Return

/*/{Protheus.doc} getTara_TPesagem
Metodo para buscar tara

@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method getTara_TPesagem() Class TPesagem

    
        ::nTara := ::qryZ96()

        if ::nTara = 0

            ::nTara := ::qryZ97()

        endif

        /*
        if ::nTara = 0 

                DbSelectArea("Z97")
                DbSetOrder(1)
                Z97->(DbSeek(xFilial("Z97")+::cEmbarque))

                    ::nTara := Z97->Z97_TARA
        endif
        */

Return

/*/{Protheus.doc} getTaraBag_TPesagem
Metodo para buscar tara da bag 

@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method getTaraBag_TPesagem() Class TPesagem
local nx
local nTotBag := 0
local nDifBag := 0
Local cAliasZ97 := GetNextAlias()
Local cQuery    := " "


			cQuery :=        "													 						        "
			cQuery += CRLF + " SELECT Z97_FARDO, Z97_BAG, Z97_TRBAG                                             "
			cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 				 						        "
			cQuery += CRLF + " WHERE											 						        "
			cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'							 				        "

            if Z99->Z99_TPTRAN == '1'

                cQuery += CRLF + " AND Z97.Z97_NUMCAC='"+::cCodCac+"'							 				"

            else

                cQuery += CRLF + " AND Z97.Z97_PRODUT='"+::cProduto+"'							 				"

            endif

            cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                 						        "

			TcQuery cQuery New Alias (cAliasZ97)

            If !empty((cAliasZ97)->Z97_BAG)

                ::nBag     := (cAliasZ97)->Z97_BAG

                ::nTaraBag := (::nBag * (cAliasZ97)->Z97_TRBAG)

            endif

            if( Select (cAliasZ97) > 0 )
                (cAliasZ97) ->( DbCloseArea() )
            endIf
    /*
    DbSelectArea("Z98")
    DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM                                                                                                                          
    Z98->(DbSeek(xFilial("Z98")+::cEmbarque+::cPedido+::cItem))

    ::nBag     := Z98->Z98_BAG


        for nx:=1 to len(::aDados)

           if ::aDados[nx]:cProduto = ::cProduto .And. ::aDados[nx]:nBag > 0

                nTotBag += ::aDados[nx]:nBag

           endif

        next nx

      nDifBag  := ::nBag  - nTotBag 
    
    ::nTaraBag := (nDifBag * Z98->Z98_TARA )
    */

                


Return


/*/{Protheus.doc} getQtdCarregada_TPesagem
Metodo para buscar quantidade ja carregada

@author David de Olveira- Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method getQtdCarregada_TPesagem() Class TPesagem
 local nx

    ::oDadosPesagem   := DadosPesagem():new_DadosPesagem()

    ::oDadosPesagem:cEmbarque := Z99->Z99_COD

    ::aDados := ::oDadosPesagem:getByBd_DadosPesagem()

    ::nTotCarregado := 0

         for nx:=1 to len(::aDados)

            If  ::aDados[nx]:nPbruto > 0   

                ::nTotCarregado := ::aDados[nx]:nPbruto

            endif

         next nx
         

Return

/*/{Protheus.doc} gatPeso_TPesagem
Metodo calcular o peso liquido 

@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method gatPeso_TPesagem() Class TPesagem


        if !empty(::nDescKG)
        
            if  valtype(::nDescKG) = 'C'

                ::nPesoProduto := val(::nPeso) - (::nTara  + val(::nDescKG) + ::nTaraBag)

                ::nPesoProduto := (Transform( ::nPesoProduto , "@E 9,999,999.999"))

                ::nDescontos   :=val(::nDescKG)
                
            else

                ::nPesoProduto := val(::nPeso) - (::nTara  + ::nDescKG + ::nTaraBag)

                ::nPesoProduto := (Transform( ::nPesoProduto , "@E 9,999,999.999"))

                ::nDescontos   := ::nDescKG

            endif

        endif

        
        if !empty(::nDescP) 
               
               
               ::nPesoProduto  := val(::nPeso) - (::nTara  + ::nTaraBag)

               ::nDescontos    :=  (::nPesoProduto*val(::nDescP))/100  

               ::nPesoProduto  := ::nPesoProduto - ::nDescontos

               ::nPesoProduto := (Transform( ::nPesoProduto , "@E 9,999,999.999"))
       endif


       if empty(::nDescP) .And. empty(::nDescKG)
        
               ::nPesoProduto := val(::nPeso) - (::nTaraBag +  ::nTara)

               ::nPesoProduto := (Transform( ::nPesoProduto , "@E 9,999,999.999"))

               ::nDescontos   := 0
       endif

Return


/*/{Protheus.doc} store_TPesagem
Metodo para gravar os registros na tela

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method store_TPesagem() Class TPesagem


    if !empty(::nPesoProduto)

        ::oExecPesagem		:= ExecPesagem():new_ExecPesagem()
        
        ::nPesoProduto:= strtran(::nPesoProduto,'.','')

        ::oExecPesagem:nPeso         := val(::nPeso)
        ::oExecPesagem:nPesoL        := val(::nPesoProduto)
        ::oExecPesagem:nDescontos    := ::nDescontos + ::nTaraBag //+ ::nTara +::nTotCarregado
        ::oExecPesagem:nDescP        := val(::nDescP)
        ::oExecPesagem:cEmbarque     := ::cEmbarque
        ::oExecPesagem:cPedido       := ::cPedido
        ::oExecPesagem:cProduto      := ::cProduto
        ::oExecPesagem:cItem         := ::cItem
        ::oExecPesagem:cCodCac       := ::cCodCac
        ::oExecPesagem:nBag          := ::nBag
        ::oExecPesagem:nTara         := ::nTara
        ::oExecPesagem:cTipoPesagem  := iif(nOpcBal="Balança","B","M")

        ::oExecPesagem:manregis_ExecPesagem()

        ::cError := ::oExecPesagem:cErro

            if Empty(::cError)  

                ::oDlg:End()
            else 

                ::cError := ""

            endif
    else

        ::cError := "Peso não informado."

        Aviso(FunDesc(), ::cError, {"OK"}, 3, " TPesagem ")

    endif

Return

/*/{Protheus.doc} build_TPesagem
Metodo para montar a tela

@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method build_TPesagem() Class TPesagem
    Local oCancel
    Local oEmbarque
    Local oGetDescKG
    Local oGetDescP
    Local oPeso
    Local oPedido
    Local oProduto
    Local oSayEmbarque
    Local oSayDiscount
    Local oSayOrder
    Local oSayProduct
    Local oSayWeight
    Local oSayWeightUnit
    Local oSearchWeight
    Local oSubmit
    Local oWeighing
    Local oGetCacamba
    Local oSayCacamba
    local oFont14n := TFont():New("Arial",,14,,.t.,,,,,.f.)
    Private oRadMenu1
    Private aItens:={"Balança","Manual"}
    Private nOpcBal:="Balança"

    DEFINE MSDIALOG ::oDlg TITLE "TOTVS" FROM 000, 000  TO 370, 410 COLORS 0, 16777215 PIXEL

        @ 003, 003 GROUP oWeighing TO 180, 203 PROMPT "Pesagem" OF ::oDlg COLOR 0, 16777215  PIXEL

        @ 010, 122 BUTTON oCancel        PROMPT "Sair"           SIZE 037, 012 OF ::oDlg ACTION ( ::lConfirma := .F., ::oDlg:End() ) PIXEL
        @ 010, 162 BUTTON oSubmit        PROMPT "Salvar"         SIZE 037, 012 OF ::oDlg ACTION ( ::lConfirma := .T.,::store_TPesagem() ) PIXEL
  
        @ 022, 010 SAY    oSayEmbarque   PROMPT "Agendamento"    SIZE 040, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 022, 050 SAY    oEmbarque      PROMPT ::cEmbarque      SIZE 050, 007 OF ::oDlg PICTURE "@E" COLORS 0, 16777215 PIXEL
  
        @ 035, 010 SAY    oSayOrder      PROMPT "Pedido"         SIZE 025, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 035, 040 SAY    oPedido        PROMPT ::cPedido        SIZE 050, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
  
        @ 048, 010 SAY    oSayProduct    PROMPT "Produto"        SIZE 025, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 048, 040 SAY    oProduto       PROMPT ::cProduto       SIZE 037, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 048, 078 SAY    oProduto       PROMPT ::cDescProd      SIZE 060, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL

        @ 065, 010 SAY    oSayCacamba    PROMPT "Caçamba"        SIZE 030, 014 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 065, 040 MSGET  oGetCacamba    VAR    ::cCodCac        When iif(Z99->Z99_TPTRAN='2' .Or. !empty(::cCodCac)  ,.F.,.T.) SIZE 030, 010 OF ::oDlg  ;
        Valid iif(empty(::cCodCac),"",::getTara_TPesagem())              COLORS 0, 16777215 PIXEL
        
        //@ 065, 100 RADIO oRadMenu1 VAR nRadMenu1 ITEMS "Balança","Manual" SIZE 092, 052 OF ::oDlg COLOR 0, 16777215 PIXEL
        @ 060, 100 COMBOBOX oEdit1 VAR nOpcBal ITEMS aItens SIZE 040, 030 OF ::oDlg Valid iif( nOpcBal="Balança" ,oPeso:Disable(), oPeso:Enable()) PIXEL COLORS 0, 16777215
  
        @ 086, 010 SAY    oSayWeight     PROMPT "Peso"           SIZE 025, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 086, 040 MSGET  oPeso          VAR    ::nPeso          When iif(nOpcBal="Balança" ,.F.,.T.) SIZE 040, 010 OF ::oDlg  ;
        Valid iif(empty(::nPeso).or. val(::nPeso)=0, ::nPesoProduto := 0,::gatPeso_TPesagem())        COLORS 0, 16777215 PIXEL

        @ 086, 100 BUTTON oSearchWeight  PROMPT "Busca Peso"     when iif(nOpcBal="Balança",.T.,.F.) SIZE 046, 012 OF ::oDlg  ACTION ( ::nPeso:=PegaPeso(SELF), oPeso:Refresh() )     PIXEL
        @ 087, 080 SAY    oSayWeightUnit PROMPT "Kg"             SIZE 025, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL

        @ 107, 010 SAY    oSayDiscount   PROMPT "Desconto Kg"    SIZE 030, 014 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 107, 040 MSGET  oGetDescKG     VAR    ::nDescKG        When iif((!empty(::nDescP)),.F.,.T.) SIZE 030, 010 OF ::oDlg;
        Valid iif(empty(::nPeso).or. val(::nPeso)=0,::nPesoProduto := 0,::gatPeso_TPesagem())        COLORS 0, 16777215 PIXEL
  
        @ 107, 078 SAY    oSayDiscount   PROMPT "Desconto %"     SIZE 030, 012 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 107, 109 MSGET  oGetDescP      VAR    ::nDescP        When iif(!empty(::nDescKG) ,.F.,.T.)  SIZE 030, 010 OF ::oDlg;   
        Valid iif(empty(::nPeso).or. val(::nPeso)=0, ::nPesoProduto := 0,::gatPeso_TPesagem())       COLORS 0, 16777215 PIXEL

        @ 125, 010 SAY    oSayWeight     PROMPT "Tara"           SIZE 025, 007 OF ::oDlg              COLORS 0, 16777215 PIXEL
        @ 125, 035   SAY    oSayWeight    PROMPT ::nTara          SIZE 045, 007 OF ::oDlg PICTURE "@E 9,999,999.999"              COLORS 0, 16777215 PIXEL
                  
        @ 138, 010 SAY    oSayWeight     PROMPT "Descontos " SIZE 046, 007 OF   ::oDlg              COLORS 0, 16777215 PIXEL
        @ 138, 035 SAY    oSayWeight     PROMPT (::nDescontos + ::nTaraBag)   SIZE 045, 007 OF    ::oDlg  PICTURE "@E 9,999,999.999" COLORS 0, 16777215 PIXEL

        @ 151, 010 SAY    oSayWeight     PROMPT "Peso Liq. " SIZE 046, 007 OF ::oDlg              COLORS RGB( 0, 0, 128 ) FONT oFont14n PIXEL
        @ 151, 035 SAY    oSayWeight     PROMPT ::nPesoProduto   SIZE 045, 007 OF ::oDlg   COLORS RGB( 0, 0, 128 )  FONT oFont14n PIXEL

        iif( nOpcBal="Balança" ,oPeso:Disable(), oPeso:Enable())

    ACTIVATE MSDIALOG ::oDlg CENTERED

Return

//Modificado por Dias 28.03.2023
//Inclusa da Rotina para Chamada de Integracao com a Balanca
Static Function PegaPeso(SELF)
Local oTlBalancas      := nil
Local cBalanca         := ""
Local cBalIP           := .T.
local cClientIP        := GetClientIP()
//Local cCompBalIP       := GetMv("MV_XIPPCB",.F.,'192.168.7.150')
local cNomePC          := GetComputerName()
Local cCompBalSerial   := UPPER(GetMv("MV_XNOMPCB",.F.,'192.168.7.150'))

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
               
                ::nPeso := u_TlPesagemIP(cBalanca,cPlataforma,alltrim(Z99->Z99_PLACA),padl(Z99->Z99_COD,10,'0'))//U_BalancaGenova(cBalanca,cPlataforma,alltrim(Z99->Z99_PLACA),padl(Z99->Z99_COD,10,'0'))
                ::nPeso := str(::nPeso)
            Else

               ::nPeso:= '0'

            Endif

        endif


    else 


        oTlBalancas := TlBalancas():new_TlBalancas()

        oTlBalancas:build_TlBalancas()

        cBalanca := oTlBalancas:cConfigBalanca

        If ExistBlock("TelaBalanca")

            ::nPeso := U_TelaBalanca(2,cBalanca)
            ::nPeso := str(::nPeso )
            
        Else

            ::nPeso:= '0'

        Endif

    endif

    ::gatPeso_TPesagem()

Return(::nPeso)

/*/{Protheus.doc} qryZ96
Funcao calcula peso total
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method qryZ96() class Tpesagem
Local cAliasZ96 := GetNextAlias()
Local cQuery    := " "
Local nPeso     := 0

			cQuery :=        "													 						"
			cQuery += CRLF + " SELECT TOP 1 Z96_PESO                                        	        "
			cQuery += CRLF + " FROM "+ RetSqlName("Z96") +"	Z96 				 						"
			cQuery += CRLF + " WHERE											 						"
			cQuery += CRLF + "         Z96.Z96_COD ='"+Z99->Z99_COD+"'							 		"
			cQuery += CRLF + " AND Z96.Z96_PEDIDO  ='"+::cPedido+"'					 				    "

            if Z99->Z99_TPTRAN = '1'    
                 cQuery += CRLF + " AND Z96.Z96_NUMCAC  = '"+::cCodCac+"'       	                 	"
			endif
            
            cQuery += CRLF + " AND Z96.D_E_L_E_T_  = ''       	                 						"
            cQuery += CRLF + " ORDER BY Z96_SEQPES DESC         	                 					"

			TcQuery cQuery New Alias (cAliasZ96)

            nPeso:= (cAliasZ96)->Z96_PESO

return nPeso


Method qryZ97() Class TPesagem
Local cAliasZ97 := GetNextAlias()
Local cQuery    := " "
Local nPeso     := 0

			cQuery :=        "													 						        "
			cQuery += CRLF + " SELECT Z97_TARA                                                                  "
			cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 				 						        "
			cQuery += CRLF + " WHERE											 						        "
			cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'							 				        "
            cQuery += CRLF + " AND Z97.Z97_PRODUT='"+ ::cProduto+"'					 				            "
            cQuery += CRLF + " AND Z97.Z97_NUMCAC='"+ ::cCodCac+"'					 				            "
			cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                 						        "

			TcQuery cQuery New Alias (cAliasZ97)

            nPeso:= (cAliasZ97)->Z97_TARA

return nPeso

