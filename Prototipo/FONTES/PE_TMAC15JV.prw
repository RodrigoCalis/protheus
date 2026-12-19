#Include "Protheus.ch"

/*/{Protheus.doc} TMAC15JV
Ponto de Entreda disparado durante a geracao da viagem no Repom
PE desenvolvido para alterar o tipo de composicao do veiculo e, quando
origem e destino da viagem sao o mesmo municipio (mesmo codigo IBGE),
incluir tambem a referencia geografica (Lat/Long), exigida pelo Repom
nesse cenario. As tags de IBGE (BrazilianIBGECodeSource/Destination)
sao obrigatorias pela API e NUNCA devem ser removidas do JSON. A Lat/
Long de origem vem da tabela DAR (DAR_ENTIDA = 'CC2', DAR_CODENT =
codigo IBGE); a de destino usa o mesmo registro, com um acrescimo de
10 em cada eixo (regra de negocio para evitar Lat/Long identicas em
origem e destino quando o municipio e o mesmo).
@type function
@version 1.0
@author Marcelo Abreu
@since 27/08/2026
@return variant, return null
/*/

User Function TMAC15JV()

Local cBody    := PARAMIXB[1]
Local cMetodo  := PARAMIXB[2]
Local oJson    := JsonObject():New()
Local cErro    := ""
Local cCodIBGE := ""
Local cLatOri  := ""
Local cLongOri := ""
Local nOffSet  := 0.0001

If cMetodo == "ShippingCreate"

    cErro := oJson:FromJson(cBody)
    oJson:GetJsonObject("MinimumFreightCost")
    If Empty(cErro)

        oJson[1]["MinimumFreightCost"]["VeichleComposition"] := .F.

        If oJson[1]["BrazilianIBGECodeSource"] == oJson[1]["BrazilianIBGECodeDestination"]

            //-- Quando origem e destino sao o mesmo municipio (mesmo codigo
            //-- IBGE), o Repom tambem exige referencia geografica (Lat/Long)
            //-- - confirmado no schema Swagger da API (qa.repom.com.br/
            //-- Repom.Frete.WebAPI): OriginLat/OriginLong/DestinationLat/
            //-- DestinationLong.
            //-- IMPORTANTE: BrazilianIBGECodeSource/Destination sao
            //-- obrigatorios pela API e devem permanecer no JSON - o Lat/
            //-- Long e um ACRESCIMO, nao um substituto (tentativa anterior
            //-- de remove-los causou erro 725/728 "not found"/"nao pode
            //-- ser nulo" na Repom).
            //-- Lat/Long de origem: busca na tabela DAR pelo codigo IBGE
            //-- (DAR_ENTIDA = 'CC2' / DAR_CODENT = codigo IBGE). Destino
            //-- usa o mesmo registro (mesmo municipio) com +10 em cada
            //-- eixo, por regra de negocio.
            cCodIBGE := oJson[1]["BrazilianIBGECodeSource"]

            BeginSQL Alias "QRYDAR"
                SELECT DAR.DAR_LATITU, DAR.DAR_LONGIT
                  FROM %table:DAR% DAR
                 WHERE DAR.DAR_FILENT = %exp:cFilAnt%
                   AND DAR.DAR_ENTIDA = 'CC2'
                   AND DAR.DAR_CODENT = %exp:cCodIBGE%
                   AND DAR.%notDel%
            EndSQL

            If !QRYDAR->(Eof())
                cLatOri  := AllTrim(QRYDAR->DAR_LATITU)
                cLongOri := AllTrim(QRYDAR->DAR_LONGIT)

                oJson[1]["OriginLat"]       := cLatOri
                oJson[1]["OriginLong"]      := cLongOri
                oJson[1]["DestinationLat"]  := AllTrim(Str(Val(cLatOri)  + nOffSet, 15, Len(SubStr(cLatOri , At(".", cLatOri ) + 1))))
                oJson[1]["DestinationLong"] := AllTrim(Str(Val(cLongOri) + nOffSet, 15, Len(SubStr(cLongOri, At(".", cLongOri) + 1))))

            EndIf

            QRYDAR->(DbCloseArea())

        EndIf

        cBody := oJson:ToJson()

    EndIf

EndIf

Return cBody
