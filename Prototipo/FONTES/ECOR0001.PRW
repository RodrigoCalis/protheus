#include "Protheus.ch"
#include "Topconn.ch"

/*
--------------------------------------------------------------
Verifica as perguntas selecionadas                            ³
--------------------------------------------------------------
Variaveis utilizadas para parametros                         ³
mv_par01     // Ordem de Separacao                           ³
mv_par02     // Local de Impressao                           ³
MV_PAR08     // Quantidade de Cópia                          ³
MV_PAR06     // FILIAL    
@type Function
@author Rodrigo Calis
@since 18/09/2026
@version 1.0
@return Nil                                   ³
--------------------------------------------------------------
*/

User Function ECOR001()

Local cPerg  := "ECOR001"
LOCAL titulo := "Etiquetas de Produtos "
LOCAL wnrel  := "ECOR001"

PRIVATE aReturn  := { "Zebrado", 1, "Administracao", 2, 2, 1, "", 1 }
PRIVATE nLastKey := 0 

If Funname() == "ECOR001"
    If pergunte(cPerg, .T.)
        RptStatus({|lEnd| C270Imp(@lEnd, wnrel, titulo)}, titulo)
    Endif
Endif

Return NIL


Static Function C270Imp(lEnd, wnrel, titulo)

Local cTipoBar   := 'MB07' 
Local cCmdSB2    := ""
LOCAL nCopias    := IIF(TYPE("MV_PAR05") == "U", 1, MV_PAR05)
LOCAL n          := 0
LOCAL i          := 0
LOCAL cTextoFull := ""
LOCAL aLinhas    := {}
LOCAL nYAtual    := 0

cCmdSB2 += " SELECT SB2.B2_COD, SB2.B2_LOCALIZ, SB1.B1_DESC, SB1.B1_ZZCODSG "
cCmdSB2 += " FROM  " + RetSqlName("SB2") + " SB2 "
cCmdSB2 += " INNER JOIN " + RetSqlName("SB1") + " SB1 "
cCmdSB2 += " ON    SB1.B1_COD    = SB2.B2_COD "
cCmdSB2 += " AND   SB1.D_E_L_E_T_ = ' ' "
cCmdSB2 += " WHERE "
cCmdSB2 += " SB2.B2_FILIAL  = '" + AllTrim(mv_par06) + "' "
cCmdSB2 += " AND SB2.B2_COD    >= '" + mv_par01 + "' "
cCmdSB2 += " AND SB2.B2_COD    <= '" + mv_par02 + "' "
cCmdSB2 += " AND SB2.B2_LOCAL   = '" + mv_par04 + "' "
cCmdSB2 += " AND SB2.D_E_L_E_T_ = ' ' "
cCmdSB2 += " ORDER BY SB2.B2_COD "

If Select("ETIEND") > 0
    ETIEND->(dbCloseArea())
Endif

tcQuery cCmdSB2 New Alias "ETIEND"

dbSelectArea("ETIEND")
dbgoTop()

CB5SETIMP(mv_par03, .T.)

While !Eof()

    For n := 1 To nCopias
        MSCBBEGIN(1, 6)
        
        // Padrão de dimensões (Comprimento X Altura)
        MSCBInfoEti("Produto", "100X30")
        
        cTextoFull := AllTrim(ETIEND->B2_COD) + " - " + AllTrim(ETIEND->B1_DESC)
        
        // Limite ajustado para caber ~42 caracteres por linha com recuo menor
        aLinhas := QuebraTexto(cTextoFull, 42)
        
        nYAtual := 2.0
        
        // Imprime todas as linhas geradas para a descrição (Margem X em 02)
        For i := 1 To Len(aLinhas)
            MSCBSAY(06, nYAtual, aLinhas[i], "N", "0", "045,035")
            nYAtual += 4.7
        Next

        // --- Endereço Padrão ---
        MSCBSAY(06, nYAtual, "End.: " + AllTrim(ETIEND->B2_LOCALIZ), "N", "0", "040,030")
        nYAtual += 4.9
        
        
        // --- Código SAGI ---
        MSCBSAY(06, nYAtual, "Cod. Sagi: " + AllTrim(ETIEND->B1_ZZCODSG), "N", "0", "040,030")
        nYAtual += 4.11
        
        // --- Código de Barras (Iniciando em X=02, Altura 7, Multiplicador 2) ---
        MSCBSAYBAR(06, nYAtual, AllTrim(ETIEND->B2_COD), "N", cTipoBar, 7, .F., .F., .F., , 3, 1, .F., .F., "1", .T.)
        
        sConteudo := MSCBEND()
    Next

    dbSelectArea("ETIEND")
    dbSkip()

EndDo

MSCBCLOSEPRINTER()

dbSelectArea("ETIEND")
dbCloseArea()

If aReturn[5] == 1
    Set Printer TO
    Commit
    OurSpool(wnrel)
Endif

MS_FLUSH()

Return()

/*---------------------------------------------------------------------*
 | Função auxiliar para quebrar o texto sem cortar palavras ao meio   |
 *---------------------------------------------------------------------*/
Static Function QuebraTexto(cTexto, nTamMax)
    Local aRet   := {}
    Local cResto := AllTrim(cTexto)
    Local cParte := ""
    Local nPos   := 0

    While !Empty(cResto)
        If Len(cResto) <= nTamMax
            AAdd(aRet, cResto)
            Exit
        Else
            cParte := SubStr(cResto, 1, nTamMax)
            
            // Busca o último espaço dentro do limite para não cortar a palavra
            nPos := Rat(" ", cParte)
            
            If nPos > 0
                AAdd(aRet, SubStr(cParte, 1, nPos - 1))
                cResto := AllTrim(SubStr(cResto, nPos + 1))
            Else
                // Se for uma palavra gigante sem espaço, corta no limite
                AAdd(aRet, cParte)
                cResto := AllTrim(SubStr(cResto, nTamMax + 1))
            EndIf
        EndIf
    EndDo

Return aRet
