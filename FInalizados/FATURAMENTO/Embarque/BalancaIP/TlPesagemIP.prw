#INCLUDE 'PROTHEUS.CH'
#INCLUDE "RWMAKE.CH"

/*
===============================================================================
 LEITURA DE PESO VIA TCP/IP - SERVICO balanca.js
===============================================================================
 O servico publica o peso de cada plataforma em uma porta propria, em fluxo
 continuo (um frame a cada ~100ms), no formato:

    <STX> + 6 digitos + "EL_" + CRLF        ex.: \x02010720EL_\r\n

 A porta define o que sera lido, portanto nao existe mais fatiamento de
 plataforma no buffer nem o protocolo de identificacao da Saturno
 (">I0" placa/ticket, ">P_", ">IC"):

    ENTRADA                          SAIDA
    2101 - Plataforma A              2104 - Plataforma A
    2102 - Plataforma B              2105 - Plataforma B
    2103 - Conjugado (A + B)         2106 - Conjugado (A + B)
    2107 - BAL ANTIGA GRA            2108 - BAL ANTIGA PEQ

 A soma do conjugado e feita pelo proprio servico (portas 2103 / 2106).

 PARAMETRO
    MV_XBALTMO N  Timeout de socket em milissegundos ..... default 5000
    MV_XBALLEI N  Leituras iguais para considerar estavel  default 3
===============================================================================
*/

// Frame publicado pelo servico da balanca
#DEFINE BAL_TERMINADOR  "EL_"
#DEFINE BAL_TAM_PESO    6

// Janela de leitura: ~100ms por frame, 40 tentativas ~= 4 segundos
#DEFINE BAL_MAX_TENT    40

/*/{Protheus.doc} TlPesagemIP
Tela de pesagem: exibe o peso lido do IP/porta da balan selecionada.

@param cBalanca    "IP:PORTA" da balan/plataforma (ver U_TlBalGenova)
@param cPlataforma "A", "B", "CJ" ou "UN" - usado apenas para exibi/log
@param cPlaca      Placa do ve - mantido por compatibilidade
@param cTicket     Ticket - mantido por compatibilidade
@return Num com o peso em kg (0 quando n houve leitura est)

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type function
/*/
User Function TlPesagemIP(cBalanca, cPlataforma, cPlaca, cTicket)
    Local xPeso   := ""
    Local cInfo   := ""
    Private _lLoop    := .T.
    Private _lEstavel := .F.
    Private _nPsMsg   := 0.00

    Private oDlgToled
    Private oPsMsg

    Default cBalanca    := ""
    Default cPlataforma := ""
    Default cPlaca      := ""
    Default cTicket     := ""

    DEFINE FONT oFONT8 NAME "Ms Sans Serif" SIZE  0, -40 BOLD
    DEFINE FONT oFONT7 NAME "Ms Sans Serif" SIZE  0, -10 BOLD

    cInfo := "F6-SAIR   |   " + AllTrim(cBalanca) + "   Plat.: " + descPlat(cPlataforma)

    //Deixe Somente o F6
    SetKey( VK_F6, { || KEY_F6() })

    While _lLoop

        xPeso := procBalanca(cBalanca, cPlataforma, cPlaca, cTicket)

        // Mantem _nPsMsg sempre numerico para nao conflitar com a Picture da tela
        If ValType(xPeso) == "N"
            _nPsMsg   := xPeso
            _lEstavel := .T.
        Else
            _nPsMsg   := 0.00
            _lEstavel := .F.
        EndIf

        DEFINE MSDIALOG oDlgToled TITLE "Pesagem Balanca" FROM Def_C(221),Def_C(351) TO Def_C(298),Def_C(632) PIXEL
        // Cria Componentes Padroes do Sistema
        @ Def_C(002),Def_C(001) Say oPsMsg var _nPsMsg Picture "9,999,999.99 kg" Size Def_C(136),Def_C(020) COLOR CLR_GREEN PIXEL OF oDlgToled FONT oFONT8
        @ Def_C(028),Def_C(001) Say cInfo Size Def_C(136),Def_C(006) COLOR CLR_BLACK PIXEL OF oDlgToled FONT oFONT7
        // Cria ExecBlocks dos Componentes Padroes do Sistema
        //DEFINE TIMER oTimer INTERVAL 200 OF oDlgToled
        ACTIVATE MSDIALOG oDlgToled CENTERED
        If !_lLoop
            Exit
        Endif
    Enddo
    //Reset do F6
    SetKey( VK_F6, { || Nil  })

    If !_lEstavel
        Alert("Balan oscilando ou sem comunica, tente novamente")
        _nPsMsg := 0.00
    Endif

    If _nPsMsg < 0.00
        _nPsMsg := 0.00
    Endif

Return(_nPsMsg)


Static Function Def_C(nTam)
    Local nHRes	:=	oMainWnd:nClientWidth	// Resolucao horizontal do monitor

    If nHRes == 640	// Resolucao 640x480 (soh o Ocean e o Classic aceitam 640)
        nTam *= 0.8
    ElseIf (nHRes == 798).Or.(nHRes == 800)	// Resolucao 800x600
        nTam *= 1
    Else	// Resolucao 1024x768 e acima
        nTam *= 1.28
    EndIf

Return Int(nTam)

/*
*/
Static Function KEY_F6()
    _lLoop := !_lLoop
    oDlgToled:End()
Return

/*/{Protheus.doc} procBalanca
Dispara a leitura do peso no IP/porta da balan.

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type function
/*/
Static Function procBalanca(cBalanca, cPlataforma, cPlaca, cTicket)
    Local xPeso := ""
    Local aArea := GetArea()

    // cPlaca / cTicket sao mantidos apenas na assinatura: o servico da balanca
    // nao usa o protocolo de identificacao (">I0"/">IC") da Saturno.
    ConOut("[procBalanca] Balanca " + AllTrim(cValToChar(cBalanca)) + ;
           " | Plataforma " + AllTrim(cValToChar(cPlataforma))      + ;
           " | Placa "      + AllTrim(cValToChar(cPlaca))           + ;
           " | Ticket "     + AllTrim(cValToChar(cTicket)))

    xPeso := U_TlBalPeso(cBalanca)

    RestArea(aArea)

Return xPeso

/*/{Protheus.doc} TlBalPeso
L diretamente do IP e porta informados.

A porta determina a plataforma lida (ver mapa no topo do fonte). Aguarda
nLeituras frames consecutivos com o mesmo valor para considerar o peso
est.

@param cBalanca  "IP:PORTA" da balan/plataforma
@param nLeituras Leituras iguais consecutivas para considerar est (default MV_XBALLEI / 3)
@param nTimeOut  Timeout de socket em milissegundos (default MV_XBALTMO / 5000)
@return Num com o peso em kg; caracter "" quando n obteve peso est

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type function
/*/
User Function TlBalPeso(cBalanca, nLeituras, nTimeOut)
    Local cIPServer := ""
    Local nPorta    := 0
    Local oSocket
    Local nSockResp := 0
    Local cBuffer   := ""
    Local nPeso     := 0
    Local nPesoAnt  := 0
    Local nEstavel  := 0
    Local nTent     := 0
    Local xPeso     := Nil
    Local aConfig   := {}

    Default cBalanca  := ""
    Default nLeituras := Val(AllTrim(cValToChar(GetMv("MV_XBALLEI", .F., 3))))
    Default nTimeOut  := Val(AllTrim(cValToChar(GetMv("MV_XBALTMO", .F., 5000))))

    If nLeituras <= 0
        nLeituras := 3
    EndIf

    If nTimeOut <= 0
        nTimeOut := 5000
    EndIf

    aConfig   := parseBal(cBalanca)
    cIPServer := aConfig[1]
    nPorta    := aConfig[2]

    If Empty(cIPServer) .Or. nPorta <= 0
        ConOut("[TlBalPeso] Balanca invalida (esperado IP:PORTA): " + AllTrim(cValToChar(cBalanca)))
        Return ""
    EndIf

    oSocket   := tSocketClient():New()
    nSockResp := oSocket:Connect(nPorta, cIPServer, nTimeOut)

    If nSockResp <> 0
        ConOut("[TlBalPeso] Falha ao conectar em " + cIPServer + ":" + AllTrim(Str(nPorta)) + ;
               " - retorno " + AllTrim(Str(nSockResp)))
        oSocket:CloseConnection()
        Return ""
    EndIf

    ConOut("[TlBalPeso] Conectado em " + cIPServer + ":" + AllTrim(Str(nPorta)))

    For nTent := 1 To BAL_MAX_TENT

        cBuffer := ""
        oSocket:Receive(@cBuffer, nTimeOut)

        If Empty(cBuffer)
            Loop
        EndIf

        xPeso := extraiPeso(cBuffer)

        // Frame incompleto ou sem terminador: descarta e le o proximo
        If ValType(xPeso) <> "N"
            Loop
        EndIf

        nPeso := xPeso

        If nEstavel > 0 .And. nPeso == nPesoAnt
            nEstavel++
        Else
            nEstavel := 1
            nPesoAnt := nPeso
        EndIf

        If nEstavel >= nLeituras
            Exit
        EndIf

    Next nTent

    oSocket:CloseConnection()

    If nEstavel < nLeituras
        ConOut("[TlBalPeso] Peso instavel/sem leitura apos " + AllTrim(Str(BAL_MAX_TENT)) + " tentativas")
        Return ""
    EndIf

    ConOut("[TlBalPeso] Peso estavel: " + AllTrim(Str(nPeso, 12, 2)))

Return nPeso

/*/{Protheus.doc} parseBal
Separa a string "IP:PORTA" em { cIP, nPorta }

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type function
/*/
Static Function parseBal(cBalanca)
    Local cIP    := ""
    Local nPorta := 0
    Local nPos   := 0

    cBalanca := AllTrim(cValToChar(cBalanca))
    nPos     := At(":", cBalanca)

    If nPos > 0
        cIP    := AllTrim(SubStr(cBalanca, 1, nPos - 1))
        nPorta := Val(AllTrim(SubStr(cBalanca, nPos + 1)))
    Else
        cIP := cBalanca
    EndIf

Return { cIP, nPorta }

/*/{Protheus.doc} extraiPeso
Extrai o peso do  frame completo recebido no buffer.

Frame esperado: <STX> + d + "EL_" + CRLF. Como o fluxo , o
buffer normalmente cont frames e o primeiro deles pode estar
truncado - por isso a leitura  para frente a partir do 
terminador.

@param cBuffer Buffer recebido do socket
@return Num com o peso, ou Nil quando n h completo

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type function
/*/
Static Function extraiPeso(cBuffer)
    Local cDigitos := ""
    Local cChar    := ""
    Local nPos     := 0
    Local nI       := 0
    Local lFrameOk := .F.

    cBuffer := cValToChar(cBuffer)
    cBuffer := StrTran(StrTran(cBuffer, Chr(13), ""), Chr(10), "")
    nPos    := RAt(BAL_TERMINADOR, cBuffer)

    If nPos == 0
        Return Nil
    EndIf

    // Caminha de tras para frente a partir do terminador juntando os digitos
    For nI := nPos - 1 To 1 Step -1
        cChar := SubStr(cBuffer, nI, 1)

        If cChar >= "0" .And. cChar <= "9"
            cDigitos := cChar + cDigitos

        ElseIf cChar == "-" .And. Len(cDigitos) > 0
            cDigitos := cChar + cDigitos
            lFrameOk := .T.
            Exit

        Else
            // STX delimita o inicio do frame - garante que ele veio completo
            lFrameOk := (cChar == Chr(2))
            Exit
        EndIf
    Next nI

    If Len(cDigitos) == 0
        Return Nil
    EndIf

    // Sem STX antes dos digitos: aceita somente se o campo veio inteiro
    If !lFrameOk .And. Len(cDigitos) < BAL_TAM_PESO
        Return Nil
    EndIf

Return Val(cDigitos)

/*/{Protheus.doc} descPlat
Descri da plataforma para exibi

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type function
/*/
Static Function descPlat(cPlataforma)
    Local cRet := ""

    Do Case
        Case AllTrim(Upper(cValToChar(cPlataforma))) == "A"
            cRet := "A"
        Case AllTrim(Upper(cValToChar(cPlataforma))) == "B"
            cRet := "B"
        Case AllTrim(Upper(cValToChar(cPlataforma))) == "CJ"
            cRet := "A+B"
        Case AllTrim(Upper(cValToChar(cPlataforma))) == "UN"
            cRet := "Unica"   // Balancas antigas - plataforma unica, sem soma
        OtherWise
            cRet := "-"
    EndCase

Return cRet
