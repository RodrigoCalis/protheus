#include 'protheus.ch'
#include "topconn.ch"
#include "tbiconn.ch"

/*
{Protheus.doc} EcoResiduo
Job de Eliminção de Residuos a partir de Uma Data Vecto - Cab PV (C5_ZZDVENC)
@type function
@version 1.0
@author Adriana Borotloti - Geeker
@since 29/03/2023
*/
//+================================+
//| Exemplo do appserver.ini       |
//+================================+
//| [OnStart]                      |
//| Jobs=EcoResiduo                |
//|                                |
//| [EcoResiduo]                   |
//| Main=U_EcoResiduo              |
//| Environment=<cAmbiente>        |
//| nParms=3                       |
//| Parm1=<cEmpresa>               |
//| Parm2=<cFilial>                |
//| Parm3=<nSeconds>               |
//+================================+
//Obs: Parm3 numero em segundos
// Parm3 = 3 - Executa a cada 3 Segundos
// Parm3 = 360 - Executa a cada 6 Minustos

user function EcoResiduo(aParam)
    local cRotina := "EcoResiduo"
    local nOpcA   := 1
    local lJob    := ""

    private lMenu   := .F.
    private cNetDir := "\LogPV\"
    private cAlias  := "TMPSC6"
    private lSched  := GetRemoteType() == -1

    default aParam := {"99","01"}

    // public cProdP := ""
    
    
        // If !IsBlind()
        if !isInJob()
            lMenu := .T.
        Endif

        If !lMenu
            RpcClearEnv() 
            RPCSetType(3)
            PREPARE ENVIRONMENT EMPRESA (aParam[1]) FILIAL (aParam[2]) MODULO "FAT" TABLES "SA1","SB1","SC5","SC6","SC9","SD2","SF2"
        else
            FormBatch(OemToAnsi("Eliminação de Resíduos") ,;
                    {OemToAnsi("  Este programa tem como objetivo eliminar automaticamente os resíduos de   ") ,;
                    OemToAnsi("  pedidos de venda, baseado na data de vencimento do PV (C5_ZZDVENC).       ")},;
                    {	{5,.F.,{|o| o:oWnd:End()}           },;
                        {1,.T.,{|o| nOpcA:=1,o:oWnd:End()}  },;
                        {2,.T.,{|o| nOpcA:=2,o:oWnd:End()}} })
        Endif
    
        lJob    := GetMv("MV_XJOBRES")

        ConOut("["+cRotina+"] : "+"Empresa logada "+cEmpAnt)  //INFORMA CÓDIGO DO GRUPO POSICIONADO
        ConOut("["+cRotina+"] : "+"Filial logada " +cFilAnt)  //INFORMA CÓDIGO DA FILIAL

        //Nao Mudar de Posicao para nao dar erro no JOB
        // cProdP := FwGetPar()
  
    If lJob
        //Abertura da Tabela Temporaria
        ConOut("["+DTOC(MSDATE())+"]["+Time()+"] u_EcoResiduo --> Verificando Pedidos a Serem Elimiados Residuos.")        
        If lMenu
            If ( nOpcA == 1 )
                Processa({|| PriElimRes(cRotina)}, OemToAnsi("Eliminação de Resíduos"))
            else
                Return
            endiF
        else
            PriElimRes(cRotina)
        EndIf
    endif
    
Return

Static Function isInJob()
return (type("oMainWnd")<>"O")

/*
    Rotina principal de processamento
*/
Static Function PriElimRes(cRotina)
	Local lBloqueado := .T. //Estorna Itens Bloqueados.        
	Local lPV	     := .T. //Avalia o Cabecalho do Pedido 
	Local nVlrRes    := 0   //Valor que será eliminado por resíduo
    Local aArea      := {}
    Local aAreaTmp   := {}

    if( FwDbSelc(1) ) //Realiza a Seleçãõ dos registros Vencimentos com Residuos a Eliminar
        If lMenu 
            ProcRegua(TMPSC6->(LastRec()))
        ENdIf

        DbSelectArea(cAlias)
        (cAlias)->(DbGoTop())
    
        //Zera o Controle de Log
        cRet := ""
        cMsg := ""

        while( !(cAlias)->( Eof() ) )
            If lMenu 
               IncProc()
            EndIf

            //Inicialziacao das Varievies e Posiconamento nas Tabelas
            cNumSC6 := (cAlias)->(C6_NUM)
            
            //Chamada da Função de elimina Residuo
           	DbSelectArea("SC6")
        	DbSetOrder(1)
	        DbSeek(xFilial("SC6")+(cAlias)->(C6_NUM+C6_ITEM),.F.)

            // Em alguns casos este campo vinha negativo e bloqueava o sistema, se este campo estiver negativo, zera ele
            IF SC6->C6_QTDENT < 0  
    			RecLock("SC6",.F.)
	        		SC6->C6_QTDENT	:= 0 // Altera para zero a quantidade entregue
			        SC6->C6_QTDEMP	:= 0 // Altera para zero a quantidade empenhada
			    MsUnLock() //Debloqueia 
		    EndIF
		    aArea := GetArea() // Pega a última area posicionada neste caso SC6
            aAreaTmp := (cAlias)->(GetArea())

		    // Função padrão que elimina resíduo, o parâmetro @nVlrRes é passado usa o @ para passar por referência
		    lRet := MaResDoFat(SC6->(Recno()),lBloqueado, lPV, @nVlrRes)  
            If !lRet 
                ConOut("["+DTOC(MSDATE())+"]["+Time()+"] u_EcoResiduo --> Erro na Funcao MaResDoFat() - Elimiacao Residuo ["+cNetDir+"] ")
            EndIf
            
            //-Atualiza o Cabec do PV
            MaLiberOk({ cNumSC6 }, .T.)
		    
            RestArea(aArea) // Restaura a área
            RestArea(aAreaTmp)
            (cAlias)->(DbSkip())
        endDo

        if( !Empty(cMsg) )
            cFile := FwSavLog(cMsg,"EcoResiduo")
            
            if( !Empty(cFile) .AND. !lJob )
                Makedir("C:\TEMP")
                CpyS2T( cNetDir+cFile , "C:\TEMP" )
            endIf

            ConOut("["+DTOC(MSDATE())+"]["+Time()+"] u_EcoResiduo --> Log de processamento gerado na Pasta ["+cNetDir+"] ")
        endIf
    else
        ConOut("["+DTOC(MSDATE())+"]["+Time()+"] u_EcoResiduo --> Nao existe pedidos a serem gerados.")
    endIf

    //Fecha a Tabela Temporaria
    FwDbSelc()
   
    ConOut("["+cRotina+"] : Finalizando verificacao de PV´s Vencido - Elimnando Residuos.")

    If !lMenu
        FreeUsedCodes() 
        Reset ENVIRONMENT
    Endif

return

/*
    Rotina para filtrar os registros que precisa ser eliminados residuos
*/
static function FwDbSelc(nOpc)
    local lRet      := .T.
    local cQuery    := ""
    local cDtBase   := DtoS(dDataBase)
    default nOpc    := 2 //Padrao Fecha a Temporaria

    iif( Select(cAlias)>0,(cAlias)->(DbCloseArea()),Nil)

    If( nOpc = 1 )

        cQuery := " SELECT C6_FILIAL,C6_NUM, C6_ITEM "
        cQuery += " FROM "+RetSqlName("SC6")+" SC6, "+RetSqlName("SC5")+" SC5 "
        cQuery += " WHERE "
        cQuery += " SC6.C6_FILIAL='"+xFilial("SC6")+"' AND "
        cQuery += " SC5.C5_FILIAL='"+xFilial("SC5")+"' AND "
        cQuery += " SC5.C5_NUM = SC6.C6_NUM AND "
        cQuery += " SC6.D_E_L_E_T_ = ' ' AND "
        cQuery += " SC5.D_E_L_E_T_ = ' ' AND "
        cQuery += " SC5.C5_ORIGEM  = ' ' AND "//Pedidos de integracao devem ser feito individualmente.

        if SC5->(FieldPos("C5_ZZDVENC")) > 0
            cQuery += " (SC5.C5_ZZDVENC < '"+%Exp:cDtBase% +"' AND SC5.C5_ZZDVENC <> SPACE(08)) AND "
        endif
        cQuery += " SC6.C6_BLQ <> 'R ' AND SC6.C6_BLQ <> 'S ' AND "
        cQuery += " (SC6.C6_QTDVEN - SC6.C6_QTDENT) > 0  "
        cQuery += " ORDER BY C6_FILIAL,C6_NUM,C6_ITEM"

        cQuery := ChangeQuery(cQuery)
        dbUseArea(.T.,"TOPCONN",TcGenQry(,,cQuery),cAlias,.T.,.T.)
        (cAlias)->(DBGOTOP())

        If (cAlias)->(Eof())
            lRet := .f.
        EndIf
    endIf

return(lRet)

/*
    Rotina que salva um LOG, caso exista necessidade
*/
static function FwSavLog(cTexto,cFile)
    local cComputer     := UPPER(GetComputerName())
    local cClientIP     := GetClientIP()
    local cLogFileName  := ""
    local cLogFileErro  := ""
    local cLogErro      := ""
    local cLogFile      := ""
    local cMsg          := ""
    local cUser         := iif( !lMenu, "This - EcoResiduo", __cUserID +" - "+Alltrim(Upper(cUserName)) ) 
    local hLog
    local cDados        := DtoC( MSDate() ) + " " + Time()
    local _lFirst       := .T.

    cLogFileName    := cFile + "_" + cComputer + "_" + DtoS( MsDate() )+".log"
    cLogFileErro    := cFile + "_" + cComputer + "_" + DtoS( MsDate() )+"_ERRO.log"

    cLogFile        := cNetDir + cLogFileName
    cLogErro        := cNetDir + cLogFileErro

    Makedir(cNetDir)

    if( !File(cLogFile) )
        hLog:= FCreate(cLogFile)
        _lFirst	:= .T.
    else
        hLog:= FOpen(cLogFile,2)
        _lFirst	:= .F.
    endIf

    if( hLog >= 0 )
        FSeek(hLog,0,2)

        if( _lFirst )
            cMsg := "Iniciando Log.................."+CRLF
            cMsg += "Remote    = "+cComputer+CRLF
            cMsg += "Remote IP = "+cClientIP+CRLF
            cMsg += "Usuario   = "+cUser+CRLF
            cMsg += "Informacao= ["+cDados+"] "+cTexto+CRLF
        else
            cMsg := "Informacao= ["+cDados+"] "+cTexto+CRLF
        endIf

        FWrite(hLog,cMsg)
        FClose(hLog)
    else

        if( !File(cLogErro) )
            hLog:= FCreate(cLogErro)
        else
            hLog:= FOpen(cLogErro,2)
        endIf

        cMsg = 	"Iniciando Log.................."+CRLF
        cMsg += "Remote    = "+cComputer+CRLF
        cMsg += "Remote IP = "+cClientIP+CRLF
        cMsg += "Usuario   = "+cUser+CRLF
        cMsg += "Data/Hora = "+cDados+CRLF
        cMsg += "Informacao= ERRO NA CRIACAO DO ARQUIVO "+CRLF

        FWrite(hLog,cMsg)
        FClose(hLog)
    endIf

return(cLogFileName)
