#include "Protheus.ch"
#include "Topconn.ch"

/*
--------------------------------------------------------------
Etiquetas de Produtos - 2 etiquetas por linha (50x30 mm cada)
--------------------------------------------------------------
Parametros:
mv_par01     // Produto De
mv_par02     // Produto Ate
mv_par03     // Local de Impressao (CB5)
mv_par04     // Armazem
MV_PAR05     // Quantidade de Copias
MV_PAR06     // Filial
@type Function
@author Rodrigo Calis
@since 18/09/2026
@version 2.0
@return Nil
--------------------------------------------------------------
*/

User Function ECOR004()

Local cPerg  := "ECOR004"
LOCAL titulo := "Etiquetas de Produtos "
LOCAL wnrel  := "ECOR004"

PRIVATE aReturn  := { "Zebrado", 1, "Administracao", 2, 2, 1, "", 1 }
PRIVATE nLastKey := 0

If Funname() == "ECOR004"
    If pergunte(cPerg, .T.)
        RptStatus({|lEnd| C270Imp(@lEnd, wnrel, titulo)}, titulo)
    Endif
Endif

Return NIL


Static Function C270Imp(lEnd, wnrel, titulo)

Local cCmdSB2 := ""
LOCAL nCopias := IIF(TYPE("MV_PAR05") == "U", 1, MV_PAR05)
LOCAL n       := 0
LOCAL k       := 0
LOCAL aEtq    := {}
LOCAL nColEsq := 4     // X da etiqueta da esquerda (mm)
LOCAL nColDir := 57    // X da etiqueta da direita (mm) = 50 + margem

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

// Monta a fila de etiquetas (ja multiplicada pelas copias)
While !Eof()
    For n := 1 To nCopias
        AAdd(aEtq, { AllTrim(ETIEND->B2_COD),;
                     AllTrim(ETIEND->B1_DESC),;
                     AllTrim(ETIEND->B2_LOCALIZ),;
                     AllTrim(ETIEND->B1_ZZCODSG) })
    Next
    dbSkip()
EndDo

dbSelectArea("ETIEND")
dbCloseArea()

If Len(aEtq) == 0
    MsgInfo("Nenhum registro encontrado para os parametros informados.", titulo)
    Return Nil
Endif

CB5SETIMP(mv_par03, .T.)

// Imprime 2 etiquetas por linha (esquerda + direita)
For k := 1 To Len(aEtq) Step 2

    MSCBBEGIN(1, 6)
    MSCBInfoEti("Produto", "110X50")

    ImpEtiq(aEtq[k], nColEsq)

    If k + 1 <= Len(aEtq)
        ImpEtiq(aEtq[k+1], nColDir)
    Endif

    MSCBEND()

Next

MSCBCLOSEPRINTER()

If aReturn[5] == 1
    Set Printer TO
    Commit
    OurSpool(wnrel)
Endif

MS_FLUSH()

Return()


/*---------------------------------------------------------------------*
 | Imprime o conteudo de uma etiqueta a partir de uma posicao X        |
 *---------------------------------------------------------------------*/
Static Function ImpEtiq(aDados, nX)

Local aLinhas := {}
Local nYAtual := 3.0
Local i       := 0

// 50 mm de largura: limite menor de caracteres por linha
aLinhas := QuebraTexto(aDados[1] + " - " + aDados[2], 30)

For i := 1 To Len(aLinhas)
    MSCBSAY(nX, nYAtual, aLinhas[i], "N", "0", "030,026")
    nYAtual += 5.5
Next

MSCBSAY(nX, nYAtual, "End.: " + aDados[3], "N", "0", "035,030")
nYAtual += 5.2

MSCBSAY(nX, nYAtual, "Cod. Sagi: " + aDados[4], "N", "0", "035,030")

Return Nil


/*---------------------------------------------------------------------*
 | Funcao auxiliar para quebrar o texto sem cortar palavras ao meio    |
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

        // Busca o ultimo espaco dentro do limite para nao cortar a palavra
        nPos := RAt(" ", cParte)

        If nPos > 0
            AAdd(aRet, SubStr(cParte, 1, nPos - 1))
            cResto := AllTrim(SubStr(cResto, nPos + 1))
        Else
            // Palavra gigante sem espaco: corta no limite
            AAdd(aRet, cParte)
            cResto := AllTrim(SubStr(cResto, nTamMax + 1))
        EndIf
    EndIf
EndDo

Return aRet
