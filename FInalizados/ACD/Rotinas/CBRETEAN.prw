#Include "TOTVS.ch"
#INCLUDE "APVT100.CH"
#INCLUDE "Acdv250.ch"
#include "protheus.ch"
#include "apvt100.ch"
#Include 'TopConn.ch'

User Function CBRETEAN()

	Local aArea    := Lj7GETAREA({"SB1"})
	Local cID      := PARAMIXB[1]
	Local cProd    := ""
	Local nQtd     := 0
	Local cLote    := CriaVar("D3_LOTECTL",.F.)
	Local dDtValid := CriaVar("B8_DTVALID",.F.)
	Local aRet     := {}
	Local cPS      := Alltrim(SuperGetMv("ZZ_ACDSEP",.f.,";"))

	If !Empty(cID)

		nAux := At(cPs, cID)

		If nAux == 0
			cProd := Alltrim(cID) + Space(TamSx3("B1_COD")[1]-Len(Alltrim(cID)))
			If Alltrim(Funname()) $ "ACDV035,ACDV040,ACDV120,ACDV121,ACDV130"
				nQtd := IIF(nQtdEtiq > 0, nQtdEtiq / nQtdEtiq, nQtdEtiq)
			ElseIf Alltrim(Funname()) $ "ACDV150,ACDV151"
				nQtd  := IIF(nQtde > 0, nQtde / nQtde, nQtde)
			ElseIf Alltrim(Funname()) $ "ACDV050,ACDV060,ACDV010"
				nQtd  := IIF(nQtdePro > 0, nQtdePro / nQtdePro, nQtdePro)
			Endif
		Else
			aUsrOPOS := StrToKarr(Alltrim(cID), cPs)
			If Len(aUsrOPOS) = 1
				cProd 	:= aUsrOPOS[1] + Space(TamSx3("B1_COD")[1]-Len(aUsrOPOS[1]))
				cProd 	:= aUsrOPOS[1] + Space(TamSx3("B1_COD")[1]-Len(aUsrOPOS[1]))
			ElseIf  Len(aUsrOPOS) = 2
				cProd 	:= aUsrOPOS[1] + Space(TamSx3("B1_COD")[1]-Len(aUsrOPOS[1]))
				cProd 	:= aUsrOPOS[1] + Space(TamSx3("B1_COD")[1]-Len(aUsrOPOS[1]))
				nQtd	:= Val(aUsrOPOS[2])
			ElseIf  Len(aUsrOPOS) = 3
				cProd 	:=  aUsrOPOS[1] + Space(TamSx3("B1_COD")[1]-Len(aUsrOPOS[1]))
				cProd 	:=  aUsrOPOS[1] + Space(TamSx3("B1_COD")[1]-Len(aUsrOPOS[1]))
				cLote	:=  aUsrOPOS[2] + Space(TamSx3("D1_LOTECTL")[1]-Len(aUsrOPOS[2]))
				nQtd	:=  Val(aUsrOPOS[3])
			Endif

		EndIf

		aRet := {cProd, nQtd, cLote, dDtValid, CriaVar("DB_NUMSERI", .F.)}

	Endif

	Lj7RestArea(aArea)

Return(aRet)
