#INCLUDE "totvs.ch"
#INCLUDE "parmtype.ch"
#include 'protheus.ch'
#include 'topconn.ch'

#DEFINE TIPO_SAIDA 		"S"
#DEFINE TIPO_ENTRADA 	"E"

/*/{Protheus.doc} PE01NFESEFAZ

Implementação do ponto de entrada da NFE para buscar as msg da notas da tabela de mensagen

@type function
@author Daniel A Braga
@since 14/07/2017

@history 14/07/2017, Daniel A Braga, Exemplo de implementação da nova função. 
@history 20/04/2023, David de Oliveira, Implementado informações da transportadora, placa do veículo, quantidade, espécie, peso líquido, peso bruto, em seus respectivos campos
@see Classe FswTemplMsg
@Retirado do Nfesefaz, e adicionado ao ponto de entrada PE01NFESEFAZ()
/*/


User Function PE01NFESEFAZ()
	Local aArea 	    := Lj7GetArea({"SC5","SC6","SF1","SF2","SD1","SD2","SA1","SA2","SB1","SB5","SF4","SA3"})
	Local aParam 	    := PARAMIXB 
	Local aNota   	    := aParam[05]
	Local cTipo			:= iif(aNota[4] == "1" ,TIPO_SAIDA,TIPO_ENTRADA)
	Local cDocNF 		:= iif(cTipo == TIPO_SAIDA,SF2->F2_DOC     ,SF1->F1_DOC)
	Local cSerieNF		:= iif(cTipo == TIPO_SAIDA,SF2->F2_SERIE   ,SF1->F1_SERIE)
	Local cCodCliFor	:= iif(cTipo == TIPO_SAIDA,SF2->F2_CLIENTE ,SF1->F1_FORNECE)
	Local cLoja			:= iif(cTipo == TIPO_SAIDA,SF2->F2_LOJA    ,SF1->F1_LOJA)
	Local oFswTemplMsg 	:= FswTemplMsg():TemplMsg(cTipo,cDocNF,cSerieNF,cCodCliFor,cLoja)      
	Private cMensCli	:= aParam[02] 	

	if FWIsInCallStack('U_uExecFatAut')

		U_DadosMot()

	endif

	U_DadosPISCOF()

    cMensCli += CRLF + oFswTemplMsg:getMsgNFE()
    
	aParam[2] := cMensCli

	Lj7RestArea(aArea)  	

Return aParam

User Function DadosMot()

			DbSelectArea("Z97")
			DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   
		if	Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))


				DbSelectArea("DA4")	
				DbSetOrder(1)
			if	DA4->(DbSeek(xFilial("DA4")+Z97->Z97_CODMOT))

				cMensCli += " * Motorista: "+Alltrim(DA4->DA4_COD)+" "+Alltrim(DA4->DA4_NOME)
				cMensCli += " - CNH: "+Alltrim(DA4->DA4_NUMCNH)+" - Reg.CNH: "+Alltrim(DA4->DA4_REGCNH)
				cMensCli += " - Emissão CNH: "+ dtoc(DA4->DA4_DTECNH) +" - Vencto.CNH: "+ dtoc(DA4->DA4_DTVCNH)
				
			endif
		

		endif
								
return

User Function DadosPISCOF()

		if SF2->F2_VALIMP6 > 0 

			cMensCli += " PIS: " + Transform(SF2->F2_VALIMP6,"@E 999,999.99") 

		endif

		if SF2->F2_VALIMP5 > 0 

			cMensCli += " COFINS: " + Transform(SF2->F2_VALIMP5,"@E 999,999.99") 

		endif
								
return
