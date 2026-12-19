#include "Protheus.ch"
#include "Topconn.ch"


User Function ECOR003()

Local cPerg  := "ECOR003"
LOCAL titulo := "Etiquetas de Produtos "
LOCAL wnrel  := "ECOR003"

PRIVATE aReturn:= { "Zebrado", 1,"Administracao", 2, 2, 1, "",1 }
PRIVATE nLastKey := 0 

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Verifica as perguntas selecionadas                           ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Variaveis utilizadas para parametros                         ³
//³ mv_par01     // Ordem de Separacao                           ³
//³ mv_par02     // Local de Impressao                           ³
//³ MV_PAR05     // Quantidade de Cópia           
//³ MV_PAR06     // FILIAL                   ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

If Funname() = "ECOR003"
	If pergunte(cPerg,.T.)
		RptStatus({|lEnd| C270Imp(@lEnd,wnrel,titulo)},titulo)
	Endif
// Else
// 	 C270Imp(@lEnd,wnrel,titulo)
Endif

Return NIL


Static Function C270Imp(lEnd,wnrel,titulo)


Local cTipoBar := 'MB07' 
Local cCmdSB2  := ""
LOCAL nCopias := IIF(TYPE("MV_PAR05") == "U", 1, MV_PAR05)
LOCAL n // A declaração deve ser a primeira do bloco WHILE



	cCmdSB2 += " SELECT SB2.B2_COD, SB2.B2_LOCALIZ, SB1.B1_DESC "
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

dbSelectArea("ETIEND")			// Cadastro de produtos 
dbgoTop()

CB5SETIMP(mv_par03,.T.)

While !Eof()

	For n := 1 To nCopias
		MSCBBEGIN(1,6)
		MSCBSAY(05,03, AllTrim(ETIEND->B2_COD) + " - " + SubStr(AllTrim(ETIEND->B1_DESC),1,42),"N","0","040,030")
		MSCBSAY(05,09,'End. Padrao: ',"N","0","025,035")
		MSCBSAY(30,08, AllTrim(ETIEND->B2_LOCALIZ),"N","0","040,030")
		MSCBSAYBAR(12,18, AllTrim(ETIEND->B2_COD),"N",cTipoBar,8.5,.F.,.F.,.F.,,2,1,.F.,.F.,"1",.T.)
		MSCBInfoEti("Produto","30X100")
		sConteudo := MSCBEND()
	Next

	dbSelectArea("ETIEND")
	dbSkip()

EndDo




MSCBCLOSEPRINTER()

dbSelectARea("ETIEND")
dbCloseArea()


If aReturn[5] = 1
	Set Printer TO
	Commit
	OurSpool(wnrel)
Endif

MS_FLUSH()

Return()
