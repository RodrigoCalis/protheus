#Include 'Protheus.ch'
#Include 'FWPrintSetup.ch'
#INCLUDE 'FILEIO.CH'

/*/{Protheus.doc} ImpBolEmb
Metodo para carregar
@type method
@version 1.0
@author Geeker Company
@since 29/01/2023
/*/
User Function ImpBolEmb()

	Local aCabec		:= {}
	Local cBanco		:= ""
	Local cAgenci		:= ""
	Local cConta		:= ""
	Local cSubConta		:= ""
    Local cImpressora	:= ALLTRIM(SuperGetMv("GK_IMPDANF",.F.,""))
    
    Local oBoleto       := nil
    Local cPath			:= GetTempPath()    

	Private lMsErroAuto	:= .F.

    if Z99->Z99_STATUS != 'F'

        alert("Impressão só será realizada após faturamento")

    else

		dbSelectArea("ZB1")
		ZB1->(dbSetOrder(1))
		ZB1->(DbSeek(xFilial("ZB1")))

		cBanco		:= ALLTRIM(ZB1->ZB1_BANCO)
		cAgenci		:= ALLTRIM(ZB1->ZB1_AGENCI)
		cConta		:= ALLTRIM(ZB1->ZB1_CONTA)
		cSubConta	:= ALLTRIM(ZB1->ZB1_SUBCON)

        DbSelectArea("Z98") 
        DbSetOrder(1)//Z98_FILIAL+Z98_COD+Z98_PEDIDO+Z98_ITEM 

        if Z98->(DbSeek(xFilial("Z98")+Z99->Z99_COD+Z99->Z99_PEDIDO))


            If !empty(Z98->Z98_NUMNF)

                dbSelectArea("SE1")
                SE1->(dbSetOrder(2))
                SE1->(DbSeek(Z99->Z99_FILIAL + Z99->Z99_CLIENT + Z99->Z99_LOJA + Z98->Z98_SERNF + Z98->Z98_NUMNF))

                While SE1->(!Eof()) .And. ;
                        SE1->(E1_FILIAL+E1_CLIENTE+E1_LOJA+E1_PREFIXO+E1_NUM) == FWxFilial("SE1")+SF2->(Z99->Z99_CLIENT+Z99->Z99_LOJA+Z98->Z98_SERNF+Z98->Z98_NUMNF)
                    aCabec := {}

                    cFile := cPath+SE1->E1_NUM+SE1->E1_PARCELA+".pdf"

                    aAdd(aCabec, {"E1_PREFIXO",     SE1->E1_PREFIXO})
                    aAdd(aCabec, {"E1_NUM",         SE1->E1_NUM})
                    aAdd(aCabec, {"E1_PARCELA",     SE1->E1_PARCELA})
                    aAdd(aCabec, {"E1_TIPO",        SE1->E1_TIPO})
                    aAdd(aCabec, {"EE_CODIGO",      cBanco})
                    aAdd(aCabec, {"EE_AGENCIA",     cAgenci})
                    aAdd(aCabec, {"EE_CONTA",       cConta})
                    aAdd(aCabec, {"EE_SUBCTA",      cSubConta})
                    //aADD(aCabec, {"PRINTER",        ::cImpressora})
			        aADD(aCabec, {"ARQUIVO",cFile })

                    U_AutoBolFlex( aCabec )

                    if lMsErroAuto
                        mostraerro()
                    else
                            nRet := ShellExecute("open", SE1->E1_NUM+SE1->E1_PARCELA+".pdf", "", cPath, 1)
                                
                                //Se houver algum erro
                                If nRet <= 32
                                    MsgStop("Não foi possível abrir o arquivo " +cPath+SE1->E1_NUM+SE1->E1_PARCELA+".pdf"+ "!", "Atenção")
                                EndIf 
                    endIf

                    SE1->(DbSkip())

                EndDo

            endif

	    endIf

    endif
    
Return
