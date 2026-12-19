#Include "Protheus.ch"

/*/{Protheus.doc} XMLENV02
Ponto de Entreda disparado durante a transmissão da nota fiscal de serviço no módulo faturamento
PE desenvolvido para incluir informações referentes ao documento do cliente relacionados a este serviço. 
@type function
@version 1.0 
@author Marcelo
@since 27/08/2026
@return variant, return null
/*/

User Function XMLENV02()

    Local cXML      := PARAMIXB
    Local cRet      := cXML
    Local cMensagem := ""
    Local nIni      := 0
    Local nFim      := 0
    Local cDiscrim  := ""

    nIni := At("<discr>", cRet)
    nFim := At("</discr>", cRet)

    If nIni > 0 .And. nFim > nIni
        
        dbSelectArea("DTC")
        DTC->( dbSetOrder(3) )
        If MsSeek( xFilial("DTC") + SF2->F2_FILIAL + SF2->F2_DOC +SF2->F2_SERIE)    
            cMensagem := "Nota Fiscal de Servico Referente ao documento: " + DTC->DTC_NUMNFC + " Serie: "+ DTC->DTC_SERNFC
        
            nIni += Len("<discr>")

            cDiscrim := SubStr(cRet, nIni, nFim - nIni)

            cRet := StrTran( ;
                cRet, ;
                "<discr>" + cDiscrim + "</discr>", ;
                "<discr>" + cDiscrim + ;
                " - " + cMensagem + ;
                "</discr>" ;
            )
        Endif
    EndIf

Return cRet
