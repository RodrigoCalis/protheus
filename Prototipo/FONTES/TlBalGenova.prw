#include "protheus.ch"
#include "topconn.ch"
#include "totvs.ch"
#include "tbiconn.ch"

/*
===============================================================================
 MAPA DE PORTAS (deve espelhar o servico balanca.js)
===============================================================================
 Cada plataforma e publicada em uma porta propria pelo bridge. A porta define
 o que sera lido, por isso nao existe mais tratamento de plataforma no buffer.

    ENTRADA                          SAIDA
    2101 - Plataforma A              2104 - Plataforma A
    2102 - Plataforma B              2105 - Plataforma B
    2103 - Conjugado (A + B)         2106 - Conjugado (A + B)

    BALANCAS ANTIGAS (plataforma unica - nao possuem conjugado/soma)
    2107 - Balanca Antiga Grande
    2108 - Balanca Antiga Pequena

 PARAMETROS (SX6)
    MV_XBAIPE  C  IP da balanca de entrada (aceita "IP" ou "IP:PORTA")
    MV_XBAIPS  C  IP da balanca de saida   (aceita "IP" ou "IP:PORTA")
    MV_XBAIPAG C  IP da balanca antiga grande  (aceita "IP" ou "IP:PORTA")
    MV_XBAIPAP C  IP da balanca antiga pequena (aceita "IP" ou "IP:PORTA")
    MV_XBALPEA N  Porta entrada plataforma A .......... default 2101
    MV_XBALPEB N  Porta entrada plataforma B .......... default 2102
    MV_XBALPES N  Porta entrada conjugado (soma) ...... default 2103
    MV_XBALPSA N  Porta saida plataforma A ............ default 2104
    MV_XBALPSB N  Porta saida plataforma B ............ default 2105
    MV_XBALPSS N  Porta saida conjugado (soma) ........ default 2106
    MV_XBALPAG N  Porta balanca antiga grande ......... default 2107
    MV_XBALPAP N  Porta balanca antiga pequena ........ default 2108

 Obs.: a porta informada em MV_XBAIPE/MV_XBAIPS/MV_XBAIPAG/MV_XBAIPAP e
 ignorada - a porta efetiva vem sempre do parametro da balanca/plataforma
 escolhida.
===============================================================================
*/

/*/{Protheus.doc} TlBalGenova
Tela para realizar a sele das balans e plataformas.

Retorna array com a configura escolhida:
    aRet[1] - Balan no formato "IP:PORTA" (porta j por tipo + plataforma)
    aRet[2] - Plataforma ("A", "B", "CJ" ou "UN" = unica, balancas antigas)
    aRet[3] - Tipo da balan ("E" = Entrada / "S" = Saida /
              "AG" = Antiga Grande / "AP" = Antiga Pequena)

Retorna array vazio quando o usu sai sem confirmar.

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type function
/*/
User Function TlBalGenova()
    Local oTlBalGenova := TlBalGenova():new_TlBalGenova()
    Local aRet         := {}

    oTlBalGenova:build_TlBalGenova()

    If oTlBalGenova:lConfirma .And. !Empty(oTlBalGenova:cBalanca)
        aRet := { oTlBalGenova:cBalanca, oTlBalGenova:cPlataforma, oTlBalGenova:cTipo }
    EndIf

Return aRet

/*/{Protheus.doc} Classe TlBalGenova
Classe

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type class
/*/
Class TlBalGenova
    Data lConfirma
    Data oDlg1
    Data oDlg2
    Data cError
    Data cBalanca
    Data cPlataforma
    Data cTipo
    Data cIP
    Data nPorta
    Data nRadMenu1
    Data nRadMenu2

    Method new_TlBalGenova() Constructor
    Method build_TlBalGenova()
    Method avanca_TlBalGenova()
    Method isAntiga_TlBalGenova()
    Method getPlataforma_TlBalGenova()
    Method resolve_TlBalGenova()
    Method setBalanca_TlBalGenova()
    Method testa_TlBalGenova()

EndClass

/*/{Protheus.doc} new_TlBalGenova
Constructor

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type method
/*/
Method new_TlBalGenova() Class TlBalGenova

    ::lConfirma   := .F.
    ::oDlg2       := Nil
    ::cError      := ""
    ::cBalanca    := ""
    ::cPlataforma := ""
    ::cTipo       := ""
    ::cIP         := ""
    ::nPorta      := 0
    ::nRadMenu1   := 1
    ::nRadMenu2   := 1

Return Self

/*/{Protheus.doc} build_TlBalGenova
Metodo para montar a tela de sele da balan
(entrada / saida / antiga grande / antiga pequena)

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type method
/*/
Method build_TlBalGenova() Class TlBalGenova
    Local oSalvar
    Local oSair
    Local oTestar
    Local oGroup
    Private oRadMenu1

    DEFINE MSDIALOG ::oDlg1 TITLE "TOTVS" FROM 000, 000  TO 140, 430 COLORS 0, 16777215 PIXEL

        @ 001, 001 GROUP oGroup TO 65, 215 PROMPT "Selecionar Balança" OF ::oDlg1 COLOR 0, 16777215  PIXEL

        @ 007, 160 BUTTON oSalvar PROMPT "Avançar" ACTION ( ::avanca_TlBalGenova() ) SIZE 037, 012 OF ::oDlg1 PIXEL

        @ 007, 120 BUTTON oSair   PROMPT "Sair"    ACTION ( ::lConfirma := .F., ::oDlg1:End() ) SIZE 037, 012 OF ::oDlg1 PIXEL

        // Balancas antigas nao passam pela tela de plataforma - testam por aqui
        @ 023, 160 BUTTON oTestar PROMPT "Testar" ;
            ACTION ( Iif(::isAntiga_TlBalGenova(), ;
                         ::testa_TlBalGenova(), ;
                         MsgStop("Avance para a tela de plataforma para testar esta balança.", "TOTVS")) ) ;
            SIZE 037, 012 OF ::oDlg1 PIXEL

        @ 007, 005 RADIO oRadMenu1 VAR ::nRadMenu1 ;
            ITEMS "Balança Entrada" , "Balança Saida" , "Balança Ant Gra" , "Balança Ant Peq" ;
            SIZE 080, 080 OF ::oDlg1 COLOR 0 ,   16777215  PIXEL

    ACTIVATE MSDIALOG ::oDlg1 CENTERED

Return

/*/{Protheus.doc} isAntiga_TlBalGenova
Indica se a balanca selecionada e uma das balancas antigas (grande/pequena).
Elas possuem plataforma unica, portanto nao tem conjugado (soma A + B).

@author Rodrigo Calis - Eco Primos
@since 14/09/2026
@version 2.1
@type method
@return Logico, .T. quando a selecao e uma balanca antiga
/*/
Method isAntiga_TlBalGenova() Class TlBalGenova
Return ::nRadMenu1 == 3 .Or. ::nRadMenu1 == 4

/*/{Protheus.doc} avanca_TlBalGenova
Acao do botao "Avancar" da primeira tela.

Entrada / Saida abrem a tela de selecao de plataforma. As balancas antigas
tem plataforma unica, entao pulam essa tela e ja confirmam a configuracao.

@author Rodrigo Calis - Eco Primos
@since 14/09/2026
@version 2.1
@type method
/*/
Method avanca_TlBalGenova() Class TlBalGenova

    If ::isAntiga_TlBalGenova()
        ::lConfirma := .T.
        ::setBalanca_TlBalGenova()
        Return
    EndIf

    ::getPlataforma_TlBalGenova()

Return

/*/{Protheus.doc} getPlataforma_TlBalGenova
Metodo para montar a tela de sele da plataforma

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type method
/*/
Method getPlataforma_TlBalGenova() Class TlBalGenova
    Local oConfirma
    Local oTestar
    Local oSair
    Local oGroup
    Private oRadMenu2

    DEFINE MSDIALOG ::oDlg2 TITLE "TOTVS" FROM 000, 000  TO 120, 430 COLORS 0, 16777215 PIXEL

        @ 001, 001 GROUP oGroup TO 55, 215 PROMPT "Selecionar Plataforma" OF ::oDlg2 COLOR 0, 16777215 PIXEL

        @ 007, 160 BUTTON oConfirma PROMPT "Confirmar" ACTION ( ::lConfirma := .T., ::setBalanca_TlBalGenova() ) SIZE 037, 012 OF ::oDlg2 PIXEL

        @ 007, 120 BUTTON oSair     PROMPT "Sair"      ACTION ( ::lConfirma := .F., ::oDlg2:End() ) SIZE 037, 012 OF ::oDlg2 PIXEL

        @ 023, 120 BUTTON oTestar   PROMPT "Testar"    ACTION ( ::testa_TlBalGenova() ) SIZE 037, 012 OF ::oDlg2 PIXEL

        @ 007, 005 RADIO oRadMenu2 VAR ::nRadMenu2 ITEMS "Plataforma A" , "Plataforma B", "Conj (A+B)" SIZE 050, 050 OF ::oDlg2 COLOR 0 ,   16777215 PIXEL

    ACTIVATE MSDIALOG ::oDlg2 CENTERED

    ::oDlg1:End()

Return

/*/{Protheus.doc} resolve_TlBalGenova
Resolve tipo, plataforma, IP e porta a partir da sele da tela.
Monta ::cBalanca no formato "IP:PORTA" consumido por U_TlPesagemIP.

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type method
@return Logico, .T. quando a configura foi resolvida com sucesso
/*/
Method resolve_TlBalGenova() Class TlBalGenova

    // Tipo da balanca
    Do Case
        Case ::nRadMenu1 == 1
            ::cTipo := "E"    // Entrada
        Case ::nRadMenu1 == 2
            ::cTipo := "S"    // Saida
        Case ::nRadMenu1 == 3
            ::cTipo := "AG"   // Antiga grande
        OtherWise
            ::cTipo := "AP"   // Antiga pequena
    EndCase

    // Plataforma
    Do Case
        Case ::isAntiga_TlBalGenova()
            ::cPlataforma := "UN"   // Unica - balancas antigas nao tem conjugado
        Case ::nRadMenu2 == 1
            ::cPlataforma := "A"
        Case ::nRadMenu2 == 2
            ::cPlataforma := "B"
        OtherWise
            ::cPlataforma := "CJ"   // Conjugado - soma das plataformas A + B
    EndCase

    ::cIP    := getIPBal(::cTipo)
    ::nPorta := getPorta(::cTipo, ::cPlataforma)

    If Empty(::cIP) .Or. ::nPorta <= 0
        ::cError   := "IP ou porta da balança Não configurados." + CRLF + ;
                      "Verifique os par MV_XBAIPE / MV_XBAIPS e MV_XBALP*."
        ::cBalanca := ""
        Return .F.
    EndIf

    ::cError   := ""
    ::cBalanca := ::cIP + ":" + AllTrim(cValToChar(::nPorta))

Return .T.

/*/{Protheus.doc} setBalanca_TlBalGenova
Seta as configura da balan e encerra a tela

@author Rodrigo Calis - Eco Primos
@since 15/09/2026
@version 2.0
@type method
/*/
Method setBalanca_TlBalGenova() Class TlBalGenova

    If !::resolve_TlBalGenova()
        ::lConfirma := .F.
        MsgStop(::cError, "TOTVS")
        Return .F.
    EndIf

    ConOut("[TlBalGenova] Balanca " + ::cBalanca + " | Tipo " + ::cTipo + " | Plataforma " + ::cPlataforma)

    // As balancas antigas nao passam pela tela de plataforma: encerra a tela 1
    If ValType(::oDlg2) == "O"
        ::oDlg2:End()
    Else
        ::oDlg1:End()
    EndIf

Return .T.

/*/{Protheus.doc} testa_TlBalGenova
Faz uma leitura de teste no IP/porta selecionado, sem sair da tela.

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type method
/*/
Method testa_TlBalGenova() Class TlBalGenova
    Local xPeso := ""

    If !::resolve_TlBalGenova()
        MsgStop(::cError, "TOTVS")
        Return
    EndIf

    // 2 leituras iguais bastam para o teste
    xPeso := U_TlBalPeso(::cBalanca, 2)

    If ValType(xPeso) == "N"
        MsgInfo("Balan....: " + ::cBalanca                     + CRLF + ;
                "Plataforma.: " + ::cPlataforma                  + CRLF + ;
                "Peso lido..: " + AllTrim(Str(xPeso, 12, 2)) + " kg", "Teste de Balança")
    Else
        MsgStop("Não foi possivel ler um peso em " + ::cBalanca + "." + CRLF + ;
                "Verifique se o serviço da balança e a porta " + ;
                "corresponde  escolhida.", "Teste de Balança")
    EndIf

Return

/*/{Protheus.doc} getIPBal
Retorna somente o IP da balan (descarta a porta se vier no par)

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type function
/*/
Static Function getIPBal(cTipo)
    Local cVal := ""
    Local nPos := 0

    Do Case
        Case cTipo == "E"
            cVal := GetMv("MV_XBAIPE" , .F., "192.168.0.4:2101")   // Balan de entrada
        Case cTipo == "S"
            cVal := GetMv("MV_XBAIPS" , .F., "192.168.0.4:2104")   // Balan de saida
        Case cTipo == "AG"
            cVal := GetMv("MV_XBAIPAG", .F., "192.168.0.4:2107")   // Balan antiga grande
        OtherWise
            cVal := GetMv("MV_XBAIPAP", .F., "192.168.0.4:2108")   // Balan antiga pequena
    EndCase

    cVal := AllTrim(cValToChar(cVal))
    nPos := At(":", cVal)

    If nPos > 0
        cVal := SubStr(cVal, 1, nPos - 1)
    EndIf

Return AllTrim(cVal)

/*/{Protheus.doc} getPorta
Retorna a porta TCP correspondente ao tipo de balan + plataforma

@author Rodrigo Calis
@since 13/09/2026
@version 1.0
@type function
/*/
Static Function getPorta(cTipo, cPlataforma)
    Local nPorta := 0

    Do Case
        Case cTipo == "AG"   // Antiga grande - plataforma unica, sem conjugado
            nPorta := GetMv("MV_XBALPAG", .F., 2107)

        Case cTipo == "AP"   // Antiga pequena - plataforma unica, sem conjugado
            nPorta := GetMv("MV_XBALPAP", .F., 2108)

        Case cPlataforma == "A"
            nPorta := Iif(cTipo == "E", GetMv("MV_XBALPEA", .F., 2101), GetMv("MV_XBALPSA", .F., 2104))

        Case cPlataforma == "B"
            nPorta := Iif(cTipo == "E", GetMv("MV_XBALPEB", .F., 2102), GetMv("MV_XBALPSB", .F., 2105))

        OtherWise   // Conjugado - soma A + B publicada pelo bridge
            nPorta := Iif(cTipo == "E", GetMv("MV_XBALPES", .F., 2103), GetMv("MV_XBALPSS", .F., 2106))
    EndCase

Return Val(AllTrim(cValToChar(nPorta)))
