#include 'protheus.ch'
#include 'topconn.ch'
User function FwLogFatAut(cTexto,cFile)
    local cComputer     := UPPER(GetComputerName())
    local cClientIP     := GetClientIP()
    local cLogFileName  := ""
    local cLogFileErro  := ""
    local cLogErro      := ""
    local cLogFile      := ""
    local cMsg          := ""
    local cUser         := RetCodUsr() + " - "+ alltrim(UsrRetName(RetCodUsr()) )
    local hLog
    local cDados        := DtoC( MSDate() ) + " " + Time()
    local _lFirst       := .T.
    local cNetDir       := "\LogPV\"

    cLogFileName    := cFile +"_" + DtoS( MsDate() )+".log"
    cLogFileErro    := cFile +"_" + DtoS( MsDate() )+"_ERRO.log"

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
