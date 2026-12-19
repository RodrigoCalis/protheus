#INCLUDE "PROTHEUS.CH"

User Function MT250TOK()
//旼컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴커
//� Declaracao de variaveis                                      �
//읕컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴컴켸
Local _aArea		:= GetArea()
Local _lRet := .T.
                      

If  M->D3_PARCTOT='T' 
    M->D3_PARCTOT := "P"
    lProdTotal    := "P"
endif
                     
RestArea(_aArea)
Return(_lRet)
