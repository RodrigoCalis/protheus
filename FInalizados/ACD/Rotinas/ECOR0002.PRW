#include "Protheus.ch"
#include "Topconn.ch"


User Function ECOR002()

Local cPerg  := "AII020"
LOCAL titulo := "Etiquetas de Endereços "
LOCAL wnrel  := "AII020"

PRIVATE aReturn:= { "Zebrado", 1,"Administracao", 2, 2, 1, "",1 }
PRIVATE nLastKey := 0 

//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Verifica as perguntas selecionadas                           ³
//³ AJUSTE 21/02/2025 - RODRIGO CALIS                            ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ
//ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿
//³ Variaveis utilizadas para parametros                         ³
//³ mv_par01     // Ordem de Separacao                           ³
//³ mv_par02     // Local de Impressao                           ³
//³ mv_par06     // Informar se e par ou impar                   ³
//ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ

If Funname() = "ECOR002"
	If pergunte(cPerg,.T.)
		RptStatus({|lEnd| C270Imp(@lEnd,wnrel,titulo)},titulo)
	Endif
// Else
// 	 C270Imp(@lEnd,wnrel,titulo)
Endif

Return NIL


Static Function C270Imp(lEnd,wnrel,titulo)


Local cTipoBar := 'MB07' 
Local cCmdSBE  := ""

cCmdSBE += " SELECT * "
cCmdSBE += " FROM  " + RetSqlName("SBE")
cCmdSBE += " WHERE " 
cCmdSBE += "     BE_FILIAL   = '"+xFilial("SBE")+"'"
cCmdSBE += " AND BE_LOCAL   >= '"+mv_par01+"'"
cCmdSBE += " AND BE_LOCAL   <= '"+mv_par02+"'"
cCmdSBE += " AND BE_LOCALIZ >= '"+mv_par03+"'"
cCmdSBE += " AND BE_LOCALIZ <= '"+mv_par04+"'"
cCmdSBE += " AND BE_LOCALIZ LIKE '%"+mv_par06+"%'"
cCmdSBE += " AND D_E_L_E_T_  = ' ' " 
cCmdSBE += " ORDER BY BE_LOCAL, BE_LOCALIZ "
	
If Select("ETIEND") > 0
	ETIEND->(dbCloseArea())
Endif

tcQuery cCmdSBE New Alias "ETIEND"

	
dbSelectArea("ETIEND")			// Cadastro de produtos 
dbgoTop()

CB5SETIMP(mv_par05,.T.)

While !Eof() 
 
	MSCBBEGIN(1,6)
	MSCBSAY(05,03,  Alltrim(ETIEND->BE_LOCAL) + " - " +  Alltrim(ETIEND->BE_LOCALIZ),"N","0","030,040")
	MSCBSAYBAR(03,15, Alltrim(ETIEND->BE_LOCAL) + Alltrim(ETIEND->BE_LOCALIZ) ,"N",cTipoBar,8.5,.F.,.F.,.F.,,2,1,.F.,.F.,"1",.T.)

	
	dbSelectArea("ETIEND")
	dbSkip()
	IF !Eof()
		MSCBSAY(60,03,  Alltrim(ETIEND->BE_LOCAL) + " - " +  Alltrim(ETIEND->BE_LOCALIZ),"N","0","030,040")
		MSCBSAYBAR(56,15,Alltrim(ETIEND->BE_LOCAL) + Alltrim(ETIEND->BE_LOCALIZ) ,"N",cTipoBar,8.5,.F.,.F.,.F.,,2,1,.F.,.F.,"1",.T.)
	Endif

	MSCBInfoEti("Produto","30X100")
	sConteudo:=MSCBEND()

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
