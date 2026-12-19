#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} TlBalancas
Tela para realizar a seleção das balanças

@author David de Oliveira - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
User Function TlBalancas()
    Local oTlBalancas := TlBalancas():new_TlBalancas()

    oTlBalancas:build_TlBalancas()

Return

/*/{Protheus.doc} Classe TlBalancas
Classe

@author David de Oliveira - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Class TlBalancas
    Data lConfirma
    Data oDlg
    data oExecAfericao
    Data cError
    data cConfigBalanca

	Method new_TlBalancas() Constructor      
    Method build_TlBalancas()
    method setBalanca_TlBalancas()
    method qrySX6_TlBalancas()

EndClass

/*/{Protheus.doc} new_TlBalancas
Constructor

@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method new_TlBalancas() Class TlBalancas


    ::cConfigBalanca := ""

return

/*/{Protheus.doc} build_TlBalancas
Metodo para montar a tela

@author David de Oliveira - Geeker Company
@since 14/03/2023
@version 1.0
@type function
/*/
Method build_TlBalancas() Class TlBalancas
    Local oCancel
    Private oRadMenu1
    Private nRadMenu1 := 1
    Private cDecTransp
    Private cNomMot
        

        nQuant:= ::qrySX6_TlBalancas()



    DEFINE MSDIALOG ::oDlg TITLE "TOTVS" FROM 000, 000  TO 120, 430 COLORS 0, 16777215 PIXEL

        @ 001, 001 GROUP oGroup TO 55, 215 PROMPT "Seleção de Balanças" OF ::oDlg COLOR 0, 16777215 PIXEL

        @ 007, 160 BUTTON oCancel       PROMPT "Salvar"   ACTION ( ::lConfirma := .T.,::setBalanca_TAfericao() )SIZE 037, 012 OF ::oDlg PIXEL
                                                            
        @ 007, 120 BUTTON oSubmit       PROMPT "Sair" ACTION ( ::lConfirma := .F., ::oDlg:End() )SIZE 037, 012 OF ::oDlg PIXEL

        if nQuant = 1

             @ 007, 005 RADIO oRadMenu1 VAR nRadMenu1 ITEMS "Balança 1" SIZE 050, 050 OF ::oDlg COLOR 0 ,   16777215 PIXEL

        elseif nQuant =2

            @ 007, 005 RADIO oRadMenu1 VAR nRadMenu1 ITEMS "Balança 1","Balança 2" SIZE 050, 050 OF ::oDlg COLOR 0 ,   16777215 PIXEL

        elseif nQuant =3

            @ 007, 005 RADIO oRadMenu1 VAR nRadMenu1 ITEMS "Balança 1","Balança 2" ,"Balança 3" SIZE 050, 050 OF ::oDlg COLOR 0 ,   16777215 PIXEL

        else  

            @ 007, 005 RADIO oRadMenu1 VAR nRadMenu1 ITEMS "Balança 1","Balança 2" ,"Balança 3","Balança 4" SIZE 050, 050 OF ::oDlg COLOR 0 ,   16777215 PIXEL

        endif
        
        
        
    ACTIVATE MSDIALOG ::oDlg CENTERED

Return

/*/{Protheus.doc} setBalanca_TlBalancas
seta configurações da balança
@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method setBalanca_TlBalancas() Class TlBalancas

    if nRadMenu1 = 1

     ::cConfigBalanca:= GetMv("MV_XBAL01")//COM4:|4800|N|8|1                                                                                                                                                                                                                                          

    elseif nRadMenu1 = 2

     ::cConfigBalanca:= GetMv("MV_XBAL02")//COM9:|4800|N|8|1             
    
    elseif nRadMenu1 = 3

     ::cConfigBalanca:= GetMv("MV_XBAL03")//COM9:|4800|N|8|1       

    else
     
     ::cConfigBalanca:= GetMv("MV_XBAL04")//COM9:|4800|N|8|1   

    endif

    ::oDlg:End()

return 

/*/{Protheus.doc} qrySX6_TlBalancas
seta configurações da balança
@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method qrySX6_TlBalancas() Class TlBalancas
Local cAliasSX6 := GetNextAlias()
Local cQuery    := " "
Local nCont     := 0


			cQuery :=        "													 						"
			cQuery += CRLF + " SELECT COUNT(*)  AS CONT                                                	"
			cQuery += CRLF + " FROM SX6010 SX6                    				 						"
			cQuery += CRLF + " WHERE X6_VAR LIKE 'MV_XBAL%'	    			 						    "
            cQuery += CRLF + " AND SX6.X6_FIL  = '"+cFilAnt+"'       	       						    "
            cQuery += CRLF + " AND SX6.D_E_L_E_T_  = ''       	                 						"

			TcQuery cQuery New Alias (cAliasSX6)

        ncont:= (cAliasSX6)->CONT


return ncont
    