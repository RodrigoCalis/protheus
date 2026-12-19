#include "totvs.ch"

#define POS_ID_NOTA 1

User Function FISMNTNFE()

    Local cNota  := ""
    Local cSerie := ""
    Local cFil   := cEmpAnt + cFilAnt
    Local aParam := ParamIXB
    Local aNota  := {}
    Local nx

    // Executa somente na filial 0401
    If cFil <> "0401"
        Return
    EndIf

    If !FWIsInCallStack("SPEDNFE")
        Return
    EndIf

    // Verifica se ParamIXB possui a segunda posição
    If ValType(aParam) <> "A" .Or. Len(aParam) < 2
        ConOut("FISMNTNFE: ParamIXB fora do formato esperado.")
        Return
    EndIf

    // Verifica se a segunda posição é um array
    If ValType(aParam[2]) <> "A"
        Return
    EndIf

    For nx := 1 To Len(aParam[2])

        // Verifica se o registro possui a posição 9
        If ValType(aParam[2][nx]) == "A" .And. ;
           Len(aParam[2][nx]) >= 9

            If aParam[2][nx][9] == "100"

                If ValType(aParam[POS_ID_NOTA]) == "C"

                    aNota := StrTokArr(AllTrim(aParam[POS_ID_NOTA]), " ")

                    If Len(aNota) >= 2

                        cSerie := AllTrim(aNota[1])
                        cNota  := AllTrim(aNota[2])

                        U_AtuEmbNFe(cNota, cSerie)

                    Else
                        ConOut("FISMNTNFE: Numero e serie da NF-e em formato invalido.")
                    EndIf

                EndIf

            EndIf

        EndIf

    Next nx

Return
