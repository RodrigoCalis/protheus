#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} ExecPesagem
gravar pesagem
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
class ExecPesagem

    Data cEmbarque
    Data cPedido
    Data cProduto
    Data nDescKG
    data nDescontos
    Data nDescP
    Data nPeso
    data nPesoL
    data S_PCONCLUI
    data cCodCac
    data cItem
    data aDados
    data nPesoTot
    data nBag
    data nTara
    data nCapaciMax
    data lCapacidade
    data cTipoPesagem
    data nUltPes
    data lAferAut

    data oDadosPesagem 
    data oAtuStatus
    data oExecAfericao
	
    data cErro
    data lFatAut


	method new_ExecPesagem() constructor

    method grvDados_ExecPesagem()
    method vldPesagem_ExecPesagem()
    method manregis_ExecPesagem()
    method atuStatus_ExecPesagem()
    method getByBd_DadosEmbarque()
    method finalizaPesagem_ExecPesagem()
    method seqPesagem_ExecPesagem()
    method consultaPeso_ExecPesagem()
    method getInfo_ExecPesagem()
    method ValidCac_ExecPesagem()
    method ValidNumCac_ExecPesagem()
    method vldPeso_ExecPesagem()
    method ValidQtdCac_TAfericao()
    method ExecFinalizacao_ExecPesagem()
    method validCapacidade()

endclass

/*/{Protheus.doc} new_ExecPesagem
Metodo construtor
@author David de Oliveira - Geeker Company
@since 01/02/2023 
@version 1.0
/*/
method new_ExecPesagem() class ExecPesagem

    ::cErro        := ""
    ::lAferAut     := .T.

	::S_PCONCLUI   := 'PC' //Pesagem Concluída

    ::lFatAut      := GetMv("MV_XFATAUT")

    ::lCapacidade  := .F.
    ::nUltPes      := 0

return

/*/{Protheus.doc} manregis_ExecPesagem
executa metodos para gravar registros da pesagem

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method manregis_ExecPesagem() class ExecPesagem
	

    if( Empty( ::cErro ) )
		::getInfo_ExecPesagem()
	endIf

    if( Empty( ::cErro ) )
		::vldPesagem_ExecPesagem()
	endIf

	if( Empty( ::cErro ) )
		::grvDados_ExecPesagem()
	endIf
   	
        
	if empty(::cErro)

		MSGINFO(" Pesagem efetuada " , "Pesagem efetuada")

    else
        Aviso(FunDesc(), ::cErro, {"OK"}, 3, "ExecPesagem  ")
	endif

return

/*/{Protheus.doc} vldAfericao_ExecPesagem
Metodo para validar afericao

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method vldPesagem_ExecPesagem() class ExecPesagem

    if Z99->Z99_STATUS $ 'DP/PC'
        ::cErro:= ""
    else
        ::cErro:= "Carregamento pendente"

    endif

    if Z99->Z99_TPTRANSP = '1'

        if( Empty(::cErro) )

            ::ValidCac_ExecPesagem()

        endif

        if( Empty(::cErro) )

            ::ValidNumCac_ExecPesagem()

        endif

    endif
    /*
    if( Empty(::cErro) )

            ::vldPeso_ExecPesagem()

    endif
    */
return ::cErro


/*/{Protheus.doc} ValidCac_TAfericao
metodo valida quantidade de cacamba x afericoes

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ValidCac_ExecPesagem() class ExecPesagem

    If Z99->Z99_QTDCAC > 0 .And. empty(::cCodCac)

        ::cErro += "Favor informar o número da caçamba"

    endif

return ::cErro

/*/{Protheus.doc} ValidNumCac_ExecPesagem
metodo valida quantidade de cacamba x afericoes

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ValidNumCac_ExecPesagem() class ExecPesagem

 
        DbSelectArea("Z97")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

        if !Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD+::cCodCac)) 
                
            ::cErro += "Número da caçamba inválido"

        endif

return ::cErro

/*/{Protheus.doc} vldPeso_ExecPesagem
metodo valida pesagens

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method vldPeso_ExecPesagem() class ExecPesagem

    if len(::aDados)  > 0

            if Z99->Z99_TPTRAN ='1'

                if ::nPeso <= ::aDados[1]:nPesoTot .And. ::aDados[1]:nCodCac == ::cCodCac

                    ::cErro += "Peso anterior é maior ou igual ao peso atual."

                endif

            else

                if ::nPeso <= ::aDados[1]:nPesoTot 

                    ::cErro += "Peso anterior é maior ou igual ao peso atual."

                endif

            endif
            
    endif
return ::cErro


/*/{Protheus.doc} getInfo_ExecPesagem
metodo para consultar informações das pesagens anteriores

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method getInfo_ExecPesagem() class ExecPesagem

        ::oDadosPesagem   := DadosPesagem():new_DadosPesagem()

        ::oDadosPesagem:cEmbarque       := Z99->Z99_COD

        ::aDados := ::oDadosPesagem:getByBd_DadosPesagem()

return
/*/{Protheus.doc} grvDados_ExecPesagem
metodo para alterar o registro no banco

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method grvDados_ExecPesagem() class ExecPesagem

local cSeqPes := ::seqPesagem_ExecPesagem()

    if empty(cSeqPes)

        cSeqPes := '000000'

    endif

    DbSelectArea("Z96")

        Reclock("Z96",.T.)
        
            Z96->Z96_FILIAL  := Z99->Z99_FILIAL
            Z96->Z96_COD     := Z99->Z99_COD
            Z96->Z96_PEDIDO  := Z99->Z99_PEDIDO
            Z96->Z96_NUMCAC  := ::cCodCac
            Z96->Z96_PRODUT  := ::cProduto
            Z96->Z96_NOMPRD  := alltrim(Posicione("SB1", 1, xFilial("SB1") +alltrim(::cProduto), "B1_DESC"))
            Z96->Z96_ITEM    := ::cItem
            Z96->Z96_DATA    := Date()
            Z96->Z96_HORA    := Time()
            Z96->Z96_USRPES  := alltrim(UsrRetName(RetCodUsr()))
            Z96->Z96_PESO    := ::nPeso
            Z96->Z96_PESOL   := ::nPesoL
            Z96->Z96_DESKG   := ::nDescontos
            Z96->Z96_DESCP   := ::nDescP
            Z96->Z96_BAG     := ::nBag
            Z96->Z96_TARA    := ::nTara
            Z96->Z96_SEQPES  := soma1(cSeqPes)
            Z96->Z96_TPPES   := ::cTipoPesagem
           
        Z96->(MsUnlock())

return

/*/{Protheus.doc} finalizaPesagem_ExecPesagem
metodo para finalizar pesagem

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method finalizaPesagem_ExecPesagem(aDados) class ExecPesagem


         if  empty(::cErro)

                ::ExecFinalizacao_ExecPesagem(aDados)

        endif
        
return

/*/{Protheus.doc} atuStatus_ExecPesagem
Metodo atualizar status do embarque

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method atuStatus_ExecPesagem() class ExecPesagem
Local lConcluiP      := .T.
Local nx
Local oExecAfericao  := nil
        
        ::getInfo_ExecPesagem()

        for nx:=1 to len(::aDados)

            if ::aDados[nx]:cPesagemFim != 'S'

                lConcluiP := .F.
                exit

            endif

        next 

        if lConcluiP

            ::oAtuStatus  := AtuStatus():new_AtuStatus()

	        ::oAtuStatus:execStatus_AtuStatus(  Z99->Z99_COD,::S_PCONCLUI)

            If ::lFatAut

                u_uExecFatAut()

            endif
        else

                
            If Z99->Z99_TPTRAN = '2' 

                ::ValidQtdCac_TAfericao() 

                if  ::lAferAut

                    oExecAfericao  := ExecAfericao():new_ExecAfericao()
                    oExecAfericao:AfericaoAutomatica_ExecAfericao()
                    
                endif

            Endif

        endiF

return
/*/{Protheus.doc} vldAfericao_ExecPesagem
Metodo consulta a sequencia da pesagem do item

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method seqPesagem_ExecPesagem() class ExecPesagem
local cQuery    := ""
local cAliasSeq := GetNextAlias()
Local cSeq:=""

    cQuery += CRLF + "  SELECT 	TOP 1 Z96_SEQPES,Z96_PESO					    "
    cQuery += CRLF + "  FROM "+ RetSqlName("Z96") +" Z96                        "
    cQuery += CRLF + "  WHERE Z96_COD    = '"+Z99->Z99_COD+"'                   "
    cQuery += CRLF + "  AND   Z96_PEDIDO = '"+Z99->Z99_PEDIDO+"'                "
    cQuery += CRLF + "  AND   Z96.D_E_L_E_T_=''                                 "
    cQuery += CRLF + "  ORDER BY Z96_SEQPES DESC                                "

    TcQuery cQuery New Alias (cAliasSeq)

    cSeq   := (cAliasSeq)->Z96_SEQPES

    ::nUltPes := (cAliasSeq)->Z96_PESO	

return cSeq

/*/{Protheus.doc} ValidQtdCac_TAfericao
Metodo consulta a sequencia da pesagem do item

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method ValidQtdCac_TAfericao() class ExecPesagem
local nTotal  := 0
local nTotPrd := 0



        DbSelectArea("Z97")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

        if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

                While Z97->(!Eof()) .And. Z97->Z97_COD=Z99->Z99_COD


                        nTotal++

                    Z97->(DbSkip())

                enddo
        endif

        
        DbSelectArea("Z98")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

        if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD))

                While Z98->(!Eof()) .And. Z98->Z98_COD=Z99->Z99_COD


                        nTotPrd++

                    Z98->(DbSkip())

                enddo
        endif

        if nTotal >= nTotPrd

            ::lAferAut := .F.

        endif

return
/*/{Protheus.doc} ExecFinalizacao_ExecPesagem
metodo para finalizar a pesagem

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ExecFinalizacao_ExecPesagem(aDados) class ExecPesagem
local nx

        for nx:=1 to len(aDados)

            if aDados[nx]:lOk 

                if aDados[nx]:nPeso > 0
                    
                        DbSelectArea("Z98") 
                        DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM 

                        if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD+;
                                                        aDados[nx]:cPedido+;
                                                        aDados[nx]:cItem))

                            Reclock("Z98",.F.) 

                                Z98->Z98_PFIM = 'S'

                            Z98->(MsUnlock())
                            
                            ::cErro := ""
                            exit
                                
                        endif

                else
                        ::cErro := "Itens pendente de pesagem"
                endif

            endif

         next nx

        
        if empty(::cErro)

            ::atuStatus_ExecPesagem()

            MSGINFO(" Pesagem Finalizada " , "Pesagem Finalizada")

        else

            Aviso(FunDesc(), ::cErro, {"OK"}, 3, "ExecPesagem  ")

        endif
        
        
return        

/*/{Protheus.doc} validCapacidade
metodo para validar capacidade maxima

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method validCapacidade(aDados) class ExecPesagem


    ::seqPesagem_ExecPesagem()

        DbSelectArea("DA3")
        DbSetOrder(1)
        DA3->(DbSeek(xFilial("DA3")+Z99->Z99_PLACA))

        ::nCapaciMax := DA3->DA3_CAPACM
 

        if ::nUltPes > ::nCapaciMax

                ::lCapacidade := .T.

        endif


return
