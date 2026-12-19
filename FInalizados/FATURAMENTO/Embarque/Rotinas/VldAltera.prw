#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*/{Protheus.doc} VldAltera
Funcao para validar carregamento

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/


User Function VldAltera()
Local lRet:= .T.       

        lRet:= VldProdEmb()
        
                if lRet
                         
                         VldPesagem()

                endif

                if lRet

                        lRet:= VldCarreg()

                endif

                if lRet

                        lRet:= VldAfericao()

                endif


return lRet



/*/{Protheus.doc} VldAfericao
Funcao para validar alteraação da aferição

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/
Static Function VldAfericao()    
local oModel        := FwModelActive()
Local oModelZ97     := oModel:GetModel( 'Z97DETAIL' )
Local oModelZ98     := oModel:GetModel( 'Z98DETAIL' )
Local lRet          := .T.
Local nx,ny,nv
local lPeso         := .F.
local nTaraAfer     := 0

if !FWIsInCallStack("u_TlCarregamento")

	for nX = 1 to oModelZ97:Length()
       
                oModelZ97:GoLine(nX)
                
                if (oModelZ97:IsDeleted())

                        cCodCac := oModelZ97:GetValue("Z97_NUMCAC")

                        lPeso := temPeso(cCodCac)

                          if lPeso           

                                Help( , ,'Operação inválida',, "Aferição não pode ser deletada", 1, 0, , , , , , {"Existem pesagens efetuadas para caçamba."})

                                lRet:= .F.

                          endif

                endif

	next nX

        for ny = 1 to oModelZ97:Length()

                oModelZ97:GoLine(ny)

                        if !oModelZ97:IsDeleted()

                                nTaraAfer += oModelZ97:GetValue("Z97_TARA")
                        endif

	next ny

        if nTaraAfer = 0 .And. lRet

                for nv = 1 to oModelZ98:Length()

                        oModelZ98:GoLine(nv)

                                if oModelZ97:GetValue("Z97_NUMCAC") == oModelZ98:GetValue("Z98_NUMCAC")

                                        oModelZ98:loadValue('Z98_NUMCAC' , "") 
                                        oModelZ98:loadValue('Z98_FARDO' , 0) 
                                        oModelZ98:loadValue('Z98_BAG' , 0) 
                                        oModelZ98:loadValue('Z98_TARA' , 0) 
                                Endif

                next nv

                cStatus := 'EA'
                StatusCarrega(cStatus)

        endif

endif

return lRet

/*/{Protheus.doc} VldCabec
Funcao para validar alteração no cabeçalho

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/
User Function VldCabec()    
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local lRet          := .T.
Local dAgend 
Local cErro         := ""

    if FWIsInCallStack("u_uEmbarque")
        dAgend:= oModelZ99:GetValue("Z99_DTAGEN")        

                If dAgend  < DDATABASE
                   
                   cErro:= "Data do agendamento não pode ser menor que data atual."
                   alert(cErro)
                   lRet:= .F.

                endif

    endif

return lRet

/*/{Protheus.doc} VldCarreg
Funcao para validar alteração do carregamento

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/
Static Function VldCarreg()    
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local oModelZ98     := oModel:GetModel( 'Z98DETAIL' )
Local oModelZ97     := oModel:GetModel( 'Z97DETAIL' )
Local cStatus       := oModelZ99:GetValue("Z99_STATUS")
Local cErro         := ""
Local lRet          := .T.
Local ny


if FWIsInCallStack("u_TlCarregamento")

        If cStatus $ 'DC/DP'

               for ny = 1 to oModelZ97:Length()
                
                        oModelZ97:GoLine(ny)

                        if empty(oModelZ97:GetValue("Z97_PRODUT")) .And. ( !empty(oModelZ97:GetValue("Z97_BAG")) .Or. !empty(oModelZ97:GetValue("Z97_FARDO")))

                                  Help( , ,'Operação inválida',, "Produto em branco", 1, 0, , , , , , {"Produto em branco, favor selecionar produto para carregamento."})
                                        
                                  lRet := .F.

                        elseif  !empty(oModelZ97:GetValue("Z97_PRODUT")) .And. ( empty(oModelZ97:GetValue("Z97_BAG")) .And. empty(oModelZ97:GetValue("Z97_FARDO")))
                                 
                                  Help( , ,'Operação inválida',, "Fardo/Bag zerado", 1, 0, , , , , , {"Para efetuar o carreagmento informe a quantidade de Fardo ou Bag."})
                                        
                                  lRet := .F.

                        else

                                if      !empty(oModelZ97:GetValue("Z97_TARA")) .And. !empty(oModelZ97:GetValue("Z97_PRODUT")) .And.;
                                        ( !empty(oModelZ97:GetValue("Z97_BAG")) .Or. !empty(oModelZ97:GetValue("Z97_FARDO")))

                                        cStatus:= 'DP'
                                                
                                        StatusCarrega(cStatus)
                                        exit
                                else
                                        cStatus:= 'DC'
                                                
                                        StatusCarrega(cStatus)
                                endif
                        endif

                next ny
        Endif
endif      

        /*
        if FWIsInCallStack("u_TlCarregamento")
                
                        //Checando se existe aferição
                        for ny = 1 to oModelZ97:Length()

                                oModelZ97:GoLine(ny)
                                nTaraAfer += oModelZ97:GetValue("Z97_TARA")
                        next ny

                        //Se existir aferição, continua o comit
                        if nTaraAfer > 0 

                        lRet := .T.

                                for nX = 1 to oModelZ98:Length()
                        
                                        oModelZ98:GoLine(nX)
                                        
                                        if oModelZ98:GetValue("Z98_FARDO") > 0 .Or. oModelZ98:GetValue("Z98_BAG") > 0

                                                nTotFardo += oModelZ98:GetValue("Z98_FARDO")
                                                nTotBag   += oModelZ98:GetValue("Z98_BAG")

                                                        If Z99->Z99_STATUS != 'PC'  
                                                        
                                                                cStatus := 'DP'
                                                                
                                                                StatusCarrega(cStatus)
                                                                
                                                        endif

                                        endif
                                                
                                next nX     


                                if nTotFardo =  0 .And. nTotBag = 0
                                        
                                        if (!empty(nTara) .Or. !empty(cPlaca) .Or. !empty(cTransp)  )

                                                cStatus:= 'DC'
                                                
                                                StatusCarrega(cStatus)
                                        endif

                                endif
                        else

                                cErro:= "Aferição pendente"
                        
                                Help( , ,'Operação inválida',, cErro, 1, 0, , , , , , {"Realize a aferição para continuar processo."})
                                lRet:= .F.

                                return

                        Endif
        endif
*/


return lRet
/*/{Protheus.doc} VldPesagem
Funcao para validar alteração no grid pesagem

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/
Static Function VldPesagem()    
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local oModPes       := oModel:GetModel( 'Z96DETAIL' )
Local oModelZ98     := oModel:GetModel( 'Z98DETAIL' )
Local lRet          := .T.
Local nx,ny
Local cPedido       := ""
Local cItem         := ""
Local cPfim         := ""

	for nX = 1 to oModPes:Length()
       
                oModPes:GoLine(nX)
                
                        if (oModPes:IsDeleted())
                                
                                DbSelectArea("Z98") 
                                DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM 

                                cPedido       := oModPes:GetValue("Z96_PEDIDO")
                                cItem         := oModPes:GetValue("Z96_ITEM")

                                if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD+;
                                        cPedido+;
                                        cItem))

                                        Reclock("Z98",.F.) 

                                                Z98->Z98_PFIM = ''

                                        Z98->(MsUnlock())

                                endif

                                for ny = 1 to oModelZ98:Length()

                                oModelZ98:GoLine(ny)

                                        if Z98->Z98_ITEM == oModelZ98:GetValue("Z98_ITEM")

                                                oModelZ98:loadValue('Z98_PFIM' , 'N')

                                        Endif

                                next ny
                                

                                cStatus := 'DP'
                                StatusCarrega(cStatus)
                                
                        endif

	next nX   
        
	for nX = 1 to oModelZ98:Length()
       
                oModelZ98:GoLine(nX)
                
                if oModelZ98:GetValue("Z98_PFIM") == 'N'

                        cPfim := "N"
                        exit
                endif
                
	next nX
        

        if cPfim == 'N' .And. !(Z99->Z99_STATUS $('EA/DC'))

                cStatus := 'DP'
                
                StatusCarrega(cStatus)     

                if Z99->Z99_TPTRANSP == '2'

                       estornaAfer()

                endif          

        endif

return 

/*/{Protheus.doc} estornaAfer
Funcao para atualizar status após carregar

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/

Static Function estornaAfer()
Local cAliasZ97     := GetNextAlias()
Local cQuery        := " "


	    cQuery :=        "		 						        "
	    cQuery += CRLF + " SELECT R_E_C_N_O_  AS REC                                        "
	    cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 			        "
	    cQuery += CRLF + " WHERE							        "
            cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'				        "
            cQuery += CRLF + " AND Z97.Z97_TPPES = 'A'       	                                "
	    cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                                "

            TcQuery cQuery New Alias (cAliasZ97)     
        
            While (cAliasZ97)->(!Eof())

                DbSelectArea("Z97")     
                DbGoTo((cAliasZ97)->REC)

                        RecLock("Z97",.F.)

                                Z97->(DbDelete())
                                
                        Z97->(MsUnlock())

                (cAliasZ97)->(DbSkip())
            
            enddo


return
/*/{Protheus.doc} StatusCarrega
Funcao para atualizar status após carregar

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0

/*/

Static Function StatusCarrega(cStatus)
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local cEmbarque     := oModelZ99:GETVALUE("Z99_COD")
Local oAtuStatus    := nil


        oAtuStatus  := AtuStatus():new_AtuStatus()
        oAtuStatus:execStatus_AtuStatus(cEmbarque,cStatus)

return



/*/{Protheus.doc} temPeso
Funcao pra identificar se existe peso

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
static function temPeso(cCodCac)
local cQuery    := ""    
local cAliasQry := GetNextAlias()
local lTemPeso  := .F.


    cQuery += CRLF + "  SELECT COUNT( * ) CONTA
    cQuery += CRLF + "  FROM "+ RetSqlName("Z96") +" Z96
    cQuery += CRLF + "  WHERE   
    cQuery += CRLF + "          Z96.D_E_L_E_T_ = ''
    cQuery += CRLF + "      AND Z96.Z96_COD    = '"+ Z99->Z99_COD +"'

    If Z99->Z99_TPTRAN == '1'
         cQuery += CRLF + "      AND Z96.Z96_NUMCAC    = '"+ cCodCac +"'
    endif
    
	TcQuery cQuery New Alias (cAliasQry)

    if( Select( cAliasQry ) > 0 )

        if( ( cAliasQry )->CONTA > 0 )
            lTemPeso := .T.
        endIf

        ( cAliasQry )->( DbCloseArea() )
    endIf
    
return lTemPeso


/*/{Protheus.doc} VldProdEmb
Funcao para valida exclusao do produto no embarque.

@author David de Oliveira - Geeker Company
@since 20/09/2023
@version 1.0

/*/

Static Function VldProdEmb()
local oModel        := FwModelActive()
Local oModelZ99     := oModel:GetModel( 'Z99MASTER' )
Local oModelZ98     := oModel:GetModel( 'Z98DETAIL' )
Local cEmbarque     := oModelZ99:GETVALUE("Z99_COD")
local oView     := FWViewActive()           
Local nx,ny
Local lPeso         := .F.
Local cProd         := ""
Local cItem         := ""
Local lRet          := .T.
Local cPfim         := "N"
Local cStatus       := "PC"


        for nX = 1 to oModelZ98:Length()
       
                oModelZ98:GoLine(nX)
                
                if (oModelZ98:IsDeleted())      

                        cNumNF:= oModelZ98:GETVALUE("Z98_NUMNF")

                        if empty(cNumNF)

                                cProd := oModelZ98:GETVALUE("Z98_PRODUT")
                                cItem := oModelZ98:GETVALUE("Z98_ITEM")

                                lPeso := temPesoProd(cProd,cItem)

                                If lPeso
                                        
                                        Help( , ,'Operação inválida',, "Produto não pode ser deletado", 1, 0, , , , , , {"Existem pesagens para o produto."})
                                        lRet:= .F.
                                        return
                                else

                                        DispSC9(cProd,cItem)

                                        lRet          := .T.

                                endif
                        else

                                Help( , ,'Operação inválida',, "Produto não pode ser deletado", 1, 0, , , , , , {"Produto já faturado.."})
                                lRet:= .F.

                        endif

                endif

	next nX


        for ny = 1 to oModelZ98:Length()

                oModelZ98:GoLine(ny)
                
                        if !(oModelZ98:IsDeleted())   

                                if  oModelZ98:GetValue("Z98_PFIM") == 'S'

                                        cPfim := 'S'
                                else
                                        cPfim := 'N'
                                        exit
                                endif

                        Endif

        next ny

                        
        if cPfim == 'S'

                cStatus := 'PC'
                
                StatusCarrega(cStatus)               

        endif
                

return lRet


/*/{Protheus.doc} temPeso
Funcao pra identificar se existe peso

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
static function temPesoProd(cProd,cItem)
local cQuery    := ""    
local cAliasQry := GetNextAlias()
local lTemPeso  := .F.


    cQuery += CRLF + "  SELECT COUNT( * ) CONTA
    cQuery += CRLF + "  FROM "+ RetSqlName("Z96") +" Z96
    cQuery += CRLF + "  WHERE   
    cQuery += CRLF + "      Z96.D_E_L_E_T_ = ''
    cQuery += CRLF + "      AND Z96.Z96_COD     = '"+ Z99->Z99_COD +"'
    cQuery += CRLF + "      AND Z96.Z96_PRODUT  = '"+ cProd +"'
    cQuery += CRLF + "      AND Z96.Z96_ITEM    = '"+ cItem +"'
    
    
    TcQuery cQuery New Alias (cAliasQry)

    if( Select( cAliasQry ) > 0 )

        if( ( cAliasQry )->CONTA > 0 )
            lTemPeso := .T.
        endIf

        ( cAliasQry )->( DbCloseArea() )
    endIf
    
return lTemPeso

/*/{Protheus.doc} DispSC9
Funcao pra identificar se existe peso

@author David de Oliveira - Geeker Company
@since 20/09/2023
@version 1.0
/*/
static function DispSC9(cProd,cItem)
local cAliasTmp := GetNextAlias() 
         

        iif(Select(cAliasTmp)>0,(cAliasTmp)->(DbCloseArea()),Nil)

                cQuery := "     							   "
                cQuery += CRLF + " SELECT R_E_C_N_O_ as RECNO                              "
                cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
                cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ Z99->Z99_PEDIDO +"'              "
                cQuery += CRLF + " AND   C9_ITEM    = '" +cItem+"'                         "
                cQuery += CRLF + " AND   C9_CLIENTE    = '" +Z99->Z99_CLIENT+"'            "
                cQuery += CRLF + " AND   C9_LOJA       = '" +Z99->Z99_LOJA+"'              "
                cQuery += CRLF + " AND   C9_FILIAL   = '" + xFilial("SC9")+"'              "
                cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
                cQuery += CRLF + " AND   C9_XEMBARQ  = '"+Z99->Z99_COD+"'	           "
                cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "

                TcQuery cQuery New Alias (cAliasTmp)

                If !empty((cAliasTmp)->RECNO)

                        dbSelectArea("SC9")
                        SC9->(DbGoTo((cAliasTmp)->RECNO))

                                RecLock("SC9",.F.)

                                        SC9->C9_XEMBARQ := ''

                                SC9->(MsUnlock())
                                
                endif
return 
