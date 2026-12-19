User Function TMSA2403()
	Local aYesFields := PARAMIXB
	AAdd( aYesFields , 'DTR_XCODVE')
Return aYesFields

User Function XGATTMS4()
	local nPosCAV
	local nPosCAR1
	local nPosCAR2
	local nPosCAR3
	Local campo := ""
	Local nlinha := 1
	lOCAL cAliasQry


	cNEQry := " SELECT DF1_XCDVEI,DF1_XCDRB1,DF1_XCDRB2,DF1_XCDRB3  FROM "+RetSqlname("DF1")+" WHERE DF1_FILIAL='"+xFilial("DF1")+"' AND DF1_NUMAGE='"+DF1->DF1_NUMAGE+"' AND D_E_L_E_T_='' GROUP BY DF1_XCDVEI,DF1_XCDRB1,DF1_XCDRB2,DF1_XCDRB3"
	cAliasQry := MPSysOpenQuery(cNEQry)

	If IsInCallStack("REGTOMEMORY") //.OR. IsInCallStack("TMSAF76")
		M->DTR_CODVEI := (cAliasQry)->DF1_XCDVEI
		campo := (cAliasQry)->DF1_XCDVEI
	Else
		If Type("aHeader")=="A"
			nPosCAV   := aScan(aHeader,{|x|AllTrim(Upper(x[2]))==Upper("DTR_CODVEI")})
			nPosCAR1  := aScan(aHeader,{|x|AllTrim(Upper(x[2]))==Upper("DTR_CODRB1")})
			nPosCAR2  := aScan(aHeader,{|x|AllTrim(Upper(x[2]))==Upper("DTR_CODRB2")})
			nPosCAR3  := aScan(aHeader,{|x|AllTrim(Upper(x[2]))==Upper("DTR_CODRB3")})

			If nPosCAV > 0 .and. nPosCAR1 >0 .and. nPosCAR2>0 .and. nPosCAR3>0
				If !(cAliasQry)->(Eof())
					M->DTR_CODVEI := (cAliasQry)->DF1_XCDVEI
					campo := (cAliasQry)->DF1_XCDVEI
					acols[nlinha][nPosCAV]  := (cAliasQry)->DF1_XCDVEI
					RunTrigger(2,nlinha,nil,nil,'DTR_CODVEI')
					acols[nlinha][nPosCAR1] := (cAliasQry)->DF1_XCDRB1
					RunTrigger(2,nlinha,nil,nil,'DTR_CODRB1')
					acols[nlinha][nPosCAR2] := (cAliasQry)->DF1_XCDRB2
					RunTrigger(2,nlinha,nil,nil,'DTR_CODRB2')
					acols[nlinha][nPosCAR3] := (cAliasQry)->DF1_XCDRB3
					RunTrigger(2,nlinha,nil,nil,'DTR_CODRB3')
				EndIf
			EndIf
		EndIf
	Endif
	(cAliasQry)->(DbClosearea())
Return campo
