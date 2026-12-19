#Include "Totvs.ch"

//-------------------------------------------------------------------
/*/{Protheus.doc} A650LEMP
Ponto de entrada para tratar armazém de empenho.

@type	User Function
@author Marcelo Garcia de Souza
@since 	18/11/2022
@version P12
/*/
//-------------------------------------------------------------------
User Function A650LEMP()
	
	Local aAreaAtu	:= GetArea()
	Local cLocal 	:= PARAMIXB[3] 
	
	if cFilant == "0401"
		cLocal:= Alltrim(SuperGetMv("ZZ_LOCPROD",,"04"))  
	endif	
	
	RestArea(aAreaAtu)
	
Return(cLocal)

	