#Include "Totvs.ch"
#Include "RestFul.ch"

#Define Enter Chr(13)+Chr(10)

//-------------------------------------------------------------------
/*/{Protheus.doc} CENTRALPROCTMS
Descricao: Classe centralizadora de funcionalidades do TMS.
Processamento executado no ambiente ja preparado pelo REST.
@author Hermiro Junior
@since 24/08/2025
@version 1.1
/*/
//-------------------------------------------------------------------
Class CentralProcTms

    Data lReturn       as Logical
    Data Error         as Character
    Data IdProcesso    as Character
    Data IdCompany     as Character
    Data IdBranch      as Character
    Data Response      as Character
    Data Content       as Character
    Data Agendamento   as Character

    Data DF0           as Array
    Data DF1           as Array
    Data DF2           as Array

    Method New() Constructor

    Method createEnv()
    Method resetEnv()
    Method procExecute()
    Method vldDataAgendamento()
    Method DataAgendamento()
    Method UpdateAgendamento()

    // Sets
    Method setReturn()
    Method setRetorno()
    Method setCompany()
    Method setBranch()
    Method setError()
    Method setIdProcesso()
    Method setOriResponse()
    Method setDF0()
    Method setDF1()
    Method setDF2()
    Method setAgendamento()

    // Gets
    Method getReturn()
    Method getRetorno()
    Method getCompany()
    Method getBranch()
    Method getError()
    Method getIdProcesso()
    Method getOriResponse()
    Method getDF0()
    Method getDF1()
    Method getDF2()
    Method getAgendamento()

End Class

//-------------------------------------------------------------------
/*/{Protheus.doc} UpdateAgendamento
Descricao: Gravacao dos dados do agendamento.
/*/
//-------------------------------------------------------------------
Method UpdateAgendamento() class CentralProcTms

    Local aDadosDF0 as Array
    Local aDadosDF1 as Array
    Local aDadosDF2 as Array
    Local nX         as Numeric
    Local nY         as Numeric
    Local cCampo     as Character
    Local cTmpObs    as Character

    aDadosDF0 := self:getDF0()
    aDadosDF1 := self:getDF1()
    aDadosDF2 := self:getDF2()
    nX         := 0
    nY         := 0
    cTmpObs    := ""

    Begin Transaction

    // DF0 - capa do agendamento
    If !RecLock("DF0", .T.)
        self:setError("Nao foi possivel bloquear o registro da tabela DF0.")
        self:setReturn(.F.)
        DisarmTransaction()
        Return .F.
    EndIf

    For nX := 1 To Len(aDadosDF0)
        If aDadosDF0[nX][1] == "DF0_OBS"
            cTmpObs := aDadosDF0[nX][2]
        Else
            cCampo := "DF0->" + aDadosDF0[nX][1]
            Replace &(cCampo) With aDadosDF0[nX][2]
        EndIf
    Next nX

    DF0->(MsUnlock())

    // Observacao longa, quando informada
    If !Empty(cTmpObs)
        If !RecLock("DF0", .F.)
            self:setError("Nao foi possivel bloquear DF0 para gravar a observacao.")
            self:setReturn(.F.)
            DisarmTransaction()
            Return .F.
        EndIf

        MSMM(, TamSX3("DF0_OBS")[1], , cTmpObs, 1, , , "DF0", "DF0_CODOBS")
        DF0->(MsUnlock())
    EndIf

    // DF1 - itens do agendamento
    For nX := 1 To Len(aDadosDF1)

        If !RecLock("DF1", .T.)
            self:setError("Nao foi possivel incluir registro na tabela DF1.")
            self:setReturn(.F.)
            DisarmTransaction()
            Return .F.
        EndIf

        For nY := 1 To Len(aDadosDF1[nX])
            cCampo := "DF1->" + aDadosDF1[nX][nY][1]
            Replace &(cCampo) With aDadosDF1[nX][nY][2]
        Next nY

        DF1->(MsUnlock())
    Next nX

    // DF2 - produtos do agendamento
    For nX := 1 To Len(aDadosDF2)

        If !RecLock("DF2", .T.)
            self:setError("Nao foi possivel incluir registro na tabela DF2.")
            self:setReturn(.F.)
            DisarmTransaction()
            Return .F.
        EndIf

        For nY := 1 To Len(aDadosDF2[nX])
            cCampo := "DF2->" + aDadosDF2[nX][nY][1]
            Replace &(cCampo) With aDadosDF2[nX][nY][2]
        Next nY

        DF2->(MsUnlock())
    Next nX

    End Transaction

    If !Empty(DF0->DF0_NUMAGE)
        self:setAgendamento(DF0->DF0_NUMAGE)
        self:setReturn(.T.)
    Else
        self:setError("O numero do agendamento nao foi gerado na tabela DF0.")
        self:setReturn(.F.)
    EndIf

Return self:getReturn()

//-------------------------------------------------------------------
/*/{Protheus.doc} ProcExecute
Descricao: Organizador do processamento do TMS.
/*/
//-------------------------------------------------------------------
Method ProcExecute() class CentralProcTms

    ConOut("[CentralProcTms] Inicio do processo: " + self:getIdProcesso())

    // Em REST, o framework ja prepara o ambiente pelo tenantID.
    If !self:createEnv()
        self:setReturn(.F.)
        self:setError("O ambiente REST nao corresponde a empresa/filial informada no tenantID.")
        Return
    EndIf

    If self:getIdProcesso() == "AGENDAMENTO"

        If self:vldDataAgendamento()

            self:DataAgendamento()

            If self:getReturn()

                If self:UpdateAgendamento()
                    self:setRetorno()
                Else
                    self:setError("Problema ao gravar os dados do agendamento.")
                    self:setReturn(.F.)
                EndIf

            Else
                self:setError("Problema ao gerar os dados do agendamento.")
                self:setReturn(.F.)
            EndIf

        EndIf

    Else
        self:setError("Processo nao reconhecido: " + self:getIdProcesso())
        self:setReturn(.F.)
    EndIf

    // Nao fecha o ambiente REST.
    self:resetEnv()

    ConOut("[CentralProcTms] Fim do processo. Sucesso: " + ;
        IIf(self:getReturn(), "SIM", "NAO"))

    If !Empty(self:getError())
        ConOut("[CentralProcTms] Erro: " + self:getError())
    EndIf

Return

//-------------------------------------------------------------------
/*/{Protheus.doc} DataAgendamento
Descricao: Monta os dados para gravacao do agendamento.
/*/
//-------------------------------------------------------------------
Method DataAgendamento() class CentralProcTms

    Local cNrAgenda  as Character
    Local cCodItem   as Character
    Local cCodNeg    as Character
    Local cCliDev    as Character
    Local cLojDev    as Character
    Local cTipTra    as Character
    Local cTipFre    as Character
    Local cCdrOri    as Character
    Local cCdrDes    as Character
    Local cSolRemet  as Character
    Local cObservacao as Character

    Local aDadosDF0  as Array
    Local aDadosDF1  as Array
    Local aDadosDF2  as Array
    Local aAux       as Array

    Local lSolRemet  as Logical
    Local oContent   as Object

    oContent := JsonObject():New()
    oContent:FromJson(self:getOriResponse())

    cCodItem   := StrZero(0, TamSX3("DF1_ITEAGE")[1])
    aDadosDF0  := {}
    aDadosDF1  := {}
    aDadosDF2  := {}
    aAux       := {}

    lSolRemet  := .F.
    cCliDev    := ""
    cLojDev    := ""
    cTipTra    := ""
    cTipFre    := ""
    cCdrOri    := ""
    cCdrDes    := ""
    cCodNeg    := ""

    cNrAgenda := GetSxeNum("DF0", "DF0_NUMAGE")
    ConfirmSX8()

    cSolRemet := Upper(AllTrim(oContent:GetJsonText("solicitanteremetente")))
    lSolRemet := (cSolRemet == "TRUE" .Or. cSolRemet == "1" .Or. cSolRemet == "S")

    // Posiciona o solicitante
    dbSelectArea("DUE")
    DUE->(dbSetOrder(5))

    If !MsSeek(xFilial("DUE") + oContent:GetJsonText("solicitante"))
        self:setError("Solicitante nao localizado na tabela DUE durante a montagem do agendamento.")
        self:setReturn(.F.)
        Return
    EndIf

    // DF0 - capa
    aAdd(aDadosDF0, {"DF0_FILIAL", xFilial("DF0")})
    aAdd(aDadosDF0, {"DF0_NUMAGE", cNrAgenda})
    aAdd(aDadosDF0, {"DF0_CODSOL", DUE->DUE_CODSOL})
    aAdd(aDadosDF0, {"DF0_DATCAD", Date()})
    aAdd(aDadosDF0, {"DF0_STATUS", "1"})
    aAdd(aDadosDF0, {"DF0_QTDITE", 0})
    aAdd(aDadosDF0, {"DF0_TIPDIS", "1"})
    aAdd(aDadosDF0, {"DF0_INIDIS", "1"})
    aAdd(aDadosDF0, {"DF0_DISTIV", "2"})

    cObservacao := AllTrim(oContent:GetJsonText("observacao"))
    If !Empty(cObservacao) .And. Lower(cObservacao) != "null"
        aAdd(aDadosDF0, {"DF0_OBS", cObservacao})
    EndIf

    self:setDF0(aDadosDF0)

    // DF1 - item do agendamento
    cCodItem := Soma1(cCodItem)
    aAux := {}

    aAdd(aAux, {"DF1_FILIAL", xFilial("DF1")})
    aAdd(aAux, {"DF1_NUMAGE", cNrAgenda})
    aAdd(aAux, {"DF1_ITEAGE", cCodItem})
    aAdd(aAux, {"DF1_STACOL", "1"})
    aAdd(aAux, {"DF1_STAENT", "1"})
    aAdd(aAux, {"DF1_LOCCOL", "1"})
    aAdd(aAux, {"DF1_FILORI", xFilial("DF1")})

    If lSolRemet
        aAdd(aAux, {"DF1_CLIREM", DUE->DUE_CODCLI})
        aAdd(aAux, {"DF1_LOJREM", DUE->DUE_LOJCLI})
    Else
        dbSelectArea("SA1")
        SA1->(dbSetOrder(3))

        If !MsSeek(xFilial("SA1") + oContent:GetJsonText("remetente"))
            self:setError("Remetente nao localizado na tabela SA1 durante a montagem.")
            self:setReturn(.F.)
            Return
        EndIf

        aAdd(aAux, {"DF1_CLIREM", SA1->A1_COD})
        aAdd(aAux, {"DF1_LOJREM", SA1->A1_LOJA})
    EndIf

    dbSelectArea("DUE")
    DUE->(dbSetOrder(5))
    MsSeek(xFilial("DUE") + oContent:GetJsonText("solicitante"))

    aAdd(aAux, {"DF1_TIPTRA", DUE->DUE_TIPTRA})
    cTipTra := DUE->DUE_TIPTRA

    If Upper(AllTrim(oContent:GetJsonText("tipofrete"))) == "C"

        cTipFre := "1"
        aAdd(aAux, {"DF1_TIPFRE", cTipFre})

        dbSelectArea("SA1")
        SA1->(dbSetOrder(3))

        If !MsSeek(xFilial("SA1") + oContent:GetJsonText("remetente"))
            self:setError("Cliente remetente nao localizado para o frete CIF.")
            self:setReturn(.F.)
            Return
        EndIf

        aAdd(aAux, {"DF1_CLIDEV", SA1->A1_COD})
        aAdd(aAux, {"DF1_LOJDEV", SA1->A1_LOJA})

    ElseIf Upper(AllTrim(oContent:GetJsonText("tipofrete"))) == "F"

        cTipFre := "2"
        aAdd(aAux, {"DF1_TIPFRE", cTipFre})

        dbSelectArea("SA1")
        SA1->(dbSetOrder(3))

        If !MsSeek(xFilial("SA1") + oContent:GetJsonText("destinatario"))
            self:setError("Cliente destinatario nao localizado para o frete FOB.")
            self:setReturn(.F.)
            Return
        EndIf

        aAdd(aAux, {"DF1_CLIDEV", SA1->A1_COD})
        aAdd(aAux, {"DF1_LOJDEV", SA1->A1_LOJA})
    EndIf

    cCliDev := SA1->A1_COD
    cLojDev := SA1->A1_LOJA

    // Centro de origem do solicitante
    dbSelectArea("DUE")
    DUE->(dbSetOrder(5))

    If !MsSeek(xFilial("DUE") + oContent:GetJsonText("solicitante"))
        self:setError("Solicitante nao localizado para obter o centro de origem.")
        self:setReturn(.F.)
        Return
    EndIf

    aAdd(aAux, {"DF1_CDRORI", DUE->DUE_CDRSOL})
    cCdrOri := DUE->DUE_CDRSOL

    // Destinatario
    dbSelectArea("SA1")
    SA1->(dbSetOrder(3))

    If !MsSeek(xFilial("SA1") + oContent:GetJsonText("destinatario"))
        self:setError("Destinatario nao localizado durante a montagem.")
        self:setReturn(.F.)
        Return
    EndIf

    aAdd(aAux, {"DF1_CLIDES", SA1->A1_COD})
    aAdd(aAux, {"DF1_LOJDES", SA1->A1_LOJA})

    dbSelectArea("DUE")
    DUE->(dbSetOrder(3))

    If MsSeek(xFilial("DUE") + SA1->A1_COD + SA1->A1_LOJA)
        aAdd(aAux, {"DF1_CDRDES", DUE->DUE_CDRSOL})
        cCdrDes := DUE->DUE_CDRSOL
    EndIf

    aAdd(aAux, {"DF1_SELORI", "2"})
    aAdd(aAux, {"DF1_CODNEG", "01"})
    cCodNeg := "01"

    aAdd(aAux, {"DF1_SERVIC", U_GetSrvTms(cCliDev, cLojDev, cTipFre, cTipTra, cCodNeg, StrZero(3, TamSX3("DTC_SERTMS")[1]))})

    // Veiculo
    If !Empty(oContent:GetJsonText("veiculo")) .And. ;
       Lower(AllTrim(oContent:GetJsonText("veiculo"))) != "null"

        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))

        If !MsSeek(xFilial("DA3") + oContent:GetJsonText("veiculo"))
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + oContent:GetJsonText("veiculo"))
                self:setError("Veiculo nao localizado durante a montagem do agendamento.")
                self:setReturn(.F.)
                Return
            EndIf
        EndIf

        aAdd(aAux, {"DF1_XCDVEI", DA3->DA3_COD})

        If Empty(oContent:GetJsonText("reboque1")) .Or. ;
           Lower(AllTrim(oContent:GetJsonText("reboque1"))) == "null"
            aAdd(aAux, {"DF1_XCDRB1", DA3->DA3_XCDRB1})
        EndIf

        If Empty(oContent:GetJsonText("reboque2")) .Or. ;
           Lower(AllTrim(oContent:GetJsonText("reboque2"))) == "null"
            aAdd(aAux, {"DF1_XCDRB2", DA3->DA3_XCDRB2})
        EndIf

        If Empty(oContent:GetJsonText("reboque3")) .Or. ;
           Lower(AllTrim(oContent:GetJsonText("reboque3"))) == "null"
            aAdd(aAux, {"DF1_XCDRB3", DA3->DA3_XCDRB3})
        EndIf

        If Empty(oContent:GetJsonText("motorista")) .Or. ;
           Lower(AllTrim(oContent:GetJsonText("motorista"))) == "null"
            aAdd(aAux, {"DF1_XCDMOT", DA3->DA3_MOTORI})
            aAdd(aAux, {"DF1_XNMMOT", DA3->DA3_XDSMOT})
        EndIf

    EndIf

    // Reboque 1 informado na requisicao
    If !Empty(oContent:GetJsonText("reboque1")) .And. ;
       Lower(AllTrim(oContent:GetJsonText("reboque1"))) != "null"

        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))

        If !MsSeek(xFilial("DA3") + oContent:GetJsonText("reboque1"))
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + oContent:GetJsonText("reboque1"))
                self:setError("Reboque1 nao localizado durante a montagem.")
                self:setReturn(.F.)
                Return
            EndIf
        EndIf

        aAdd(aAux, {"DF1_XCDRB1", DA3->DA3_COD})
    EndIf

    // Reboque 2 informado na requisicao
    If !Empty(oContent:GetJsonText("reboque2")) .And. ;
       Lower(AllTrim(oContent:GetJsonText("reboque2"))) != "null"

        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))

        If !MsSeek(xFilial("DA3") + oContent:GetJsonText("reboque2"))
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + oContent:GetJsonText("reboque2"))
                self:setError("Reboque2 nao localizado durante a montagem.")
                self:setReturn(.F.)
                Return
            EndIf
        EndIf

        aAdd(aAux, {"DF1_XCDRB2", DA3->DA3_COD})
    EndIf

    // Reboque 3 informado na requisicao
    If !Empty(oContent:GetJsonText("reboque3")) .And. ;
       Lower(AllTrim(oContent:GetJsonText("reboque3"))) != "null"

        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))

        If !MsSeek(xFilial("DA3") + oContent:GetJsonText("reboque3"))
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + oContent:GetJsonText("reboque3"))
                self:setError("Reboque3 nao localizado durante a montagem.")
                self:setReturn(.F.)
                Return
            EndIf
        EndIf

        aAdd(aAux, {"DF1_XCDRB3", DA3->DA3_COD})
    EndIf

    // Motorista informado na requisicao
    If !Empty(oContent:GetJsonText("motorista")) .And. ;
       Lower(AllTrim(oContent:GetJsonText("motorista"))) != "null"

        dbSelectArea("DA4")
        DA4->(dbSetOrder(3))

        If !MsSeek(xFilial("DA4") + oContent:GetJsonText("motorista"))
            self:setError("Motorista nao localizado durante a montagem.")
            self:setReturn(.F.)
            Return
        EndIf

        aAdd(aAux, {"DF1_XCDMOT", DA4->DA4_COD})
        aAdd(aAux, {"DF1_XNMMOT", DA4->DA4_NOME})
    EndIf

    aAdd(aAux, {"DF1_QTDVOL", 0})
    aAdd(aAux, {"DF1_PESO", 0})
    aAdd(aAux, {"DF1_PESOM3", 0})
    aAdd(aAux, {"DF1_VALMER", 0})

    aAdd(aDadosDF1, aAux)
    self:setDF1(aDadosDF1)

    // DF2 - produto vinculado ao solicitante
    dbSelectArea("DUE")
    DUE->(dbSetOrder(5))

    If !MsSeek(xFilial("DUE") + oContent:GetJsonText("solicitante"))
        self:setError("Solicitante nao localizado para obter os produtos.")
        self:setReturn(.F.)
        Return
    EndIf

    dbSelectArea("DVJ")
    DVJ->(dbSetOrder(1))

    If MsSeek(xFilial("DVJ") + DUE->DUE_CODSOL)

        aAux := {}

        aAdd(aAux, {"DF2_FILIAL", xFilial("DF2")})
        aAdd(aAux, {"DF2_NUMAGE", cNrAgenda})
        aAdd(aAux, {"DF2_ITEAGE", "001"})
        aAdd(aAux, {"DF2_CODPRO", DVJ->DVJ_CODPRO})
        aAdd(aAux, {"DF2_CODEMB", DVJ->DVJ_CODEMB})
        aAdd(aAux, {"DF2_QTDVOL", 0})
        aAdd(aAux, {"DF2_QTDUNI", 0})
        aAdd(aAux, {"DF2_PESO", 0})
        aAdd(aAux, {"DF2_PESOM3", 0})
        aAdd(aAux, {"DF2_VALMER", 0})
        aAdd(aAux, {"DF2_BASSEG", 0})
        aAdd(aAux, {"DF2_METRO3", 0})

        aAdd(aDadosDF2, aAux)
    EndIf

    self:setDF2(aDadosDF2)
    self:setReturn(.T.)

Return

//-------------------------------------------------------------------
/*/{Protheus.doc} vldDataAgendamento
Descricao: Validacao dos dados recebidos no JSON.
/*/
//-------------------------------------------------------------------
Method vldDataAgendamento() class CentralProcTms

    Local lSolRemet as Logical
    Local cSolRemet as Character
    Local cValor    as Character
    Local oContent  as Object

    lSolRemet := .F.
    cSolRemet := ""
    cValor    := ""

    If Empty(self:getOriResponse())
        self:setError("JSON da requisicao nao informado.")
        self:setReturn(.F.)
        Return .F.
    EndIf

    oContent := JsonObject():New()
    oContent:FromJson(self:getOriResponse())

    // A validacao comeca como verdadeira; qualquer falha abaixo altera para falso.
    self:setReturn(.T.)

    // Solicitante
    cValor := AllTrim(oContent:GetJsonText("solicitante"))

    If Empty(cValor) .Or. Lower(cValor) == "null"
        self:setError("Propriedade: Solicitante nao informado.")
        self:setReturn(.F.)
    Else
        dbSelectArea("DUE")
        DUE->(dbSetOrder(5))

        If !MsSeek(xFilial("DUE") + cValor)
            self:setError("Propriedade: Solicitante nao cadastrado no Protheus.")
            self:setReturn(.F.)
        EndIf
    EndIf

    // Indicador de solicitante como remetente
    cSolRemet := Upper(AllTrim(oContent:GetJsonText("solicitanteremetente")))

    If Empty(cSolRemet) .Or. Lower(cSolRemet) == "null"
        self:setError("Propriedade: SolicitanteRemetente nao informado.")
        self:setReturn(.F.)
    Else
        lSolRemet := (cSolRemet == "TRUE" .Or. cSolRemet == "1" .Or. cSolRemet == "S")
    EndIf

    // Remetente
    cValor := AllTrim(oContent:GetJsonText("remetente"))

    If Empty(cValor) .Or. Lower(cValor) == "null"
        self:setError("Propriedade: Remetente nao informado.")
        self:setReturn(.F.)
    ElseIf !lSolRemet
        dbSelectArea("SA1")
        SA1->(dbSetOrder(3))

        If !MsSeek(xFilial("SA1") + cValor)
            self:setError("Propriedade: Remetente nao cadastrado no Protheus.")
            self:setReturn(.F.)
        EndIf
    EndIf

    // Destinatario
    cValor := AllTrim(oContent:GetJsonText("destinatario"))

    If Empty(cValor) .Or. Lower(cValor) == "null"
        self:setError("Propriedade: Destinatario nao informado.")
        self:setReturn(.F.)
    Else
        dbSelectArea("SA1")
        SA1->(dbSetOrder(3))

        If !MsSeek(xFilial("SA1") + cValor)
            self:setError("Propriedade: Destinatario nao cadastrado no Protheus.")
            self:setReturn(.F.)
        EndIf
    EndIf

    // Tipo de frete
    cValor := Upper(AllTrim(oContent:GetJsonText("tipofrete")))

    If Empty(cValor) .Or. Lower(cValor) == "null"
        self:setError("Propriedade: TipoFrete nao informado.")
        self:setReturn(.F.)
    ElseIf !(cValor $ "C|F")
        self:setError("Propriedade: TipoFrete precisa ser C=CIF ou F=FOB.")
        self:setReturn(.F.)
    EndIf

    // Veiculo
    cValor := AllTrim(oContent:GetJsonText("veiculo"))

    If Empty(cValor) .Or. Lower(cValor) == "null"
        self:setError("Propriedade: Veiculo nao informado.")
        self:setReturn(.F.)
    Else
        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))

        If !MsSeek(xFilial("DA3") + cValor)
            DA3->(dbSetOrder(3))

            If !MsSeek(xFilial("DA3") + cValor)
                self:setError("Propriedade: Veiculo nao cadastrado no Protheus.")
                self:setReturn(.F.)
            EndIf
        EndIf
    EndIf

    // Reboques opcionais
    cValor := AllTrim(oContent:GetJsonText("reboque1"))
    If !Empty(cValor) .And. Lower(cValor) != "null"
        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))
        If !MsSeek(xFilial("DA3") + cValor)
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + cValor)
                self:setError("Propriedade: Reboque1 nao cadastrado no Protheus.")
                self:setReturn(.F.)
            EndIf
        EndIf
    EndIf

    cValor := AllTrim(oContent:GetJsonText("reboque2"))
    If !Empty(cValor) .And. Lower(cValor) != "null"
        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))
        If !MsSeek(xFilial("DA3") + cValor)
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + cValor)
                self:setError("Propriedade: Reboque2 nao cadastrado no Protheus.")
                self:setReturn(.F.)
            EndIf
        EndIf
    EndIf

    cValor := AllTrim(oContent:GetJsonText("reboque3"))
    If !Empty(cValor) .And. Lower(cValor) != "null"
        dbSelectArea("DA3")
        DA3->(dbSetOrder(1))
        If !MsSeek(xFilial("DA3") + cValor)
            DA3->(dbSetOrder(3))
            If !MsSeek(xFilial("DA3") + cValor)
                self:setError("Propriedade: Reboque3 nao cadastrado no Protheus.")
                self:setReturn(.F.)
            EndIf
        EndIf
    EndIf

    // Motorista opcional
    cValor := AllTrim(oContent:GetJsonText("motorista"))
    If !Empty(cValor) .And. Lower(cValor) != "null"
        dbSelectArea("DA4")
        DA4->(dbSetOrder(3))

        If !MsSeek(xFilial("DA4") + cValor)
            self:setError("Propriedade: Motorista nao cadastrado no Protheus.")
            self:setReturn(.F.)
        EndIf
    EndIf

Return self:getReturn()

//-------------------------------------------------------------------
/*/{Protheus.doc} New
Descricao: Construtor da classe.
/*/
//-------------------------------------------------------------------
Method New(cProcesso) class CentralProcTms

    self:lReturn     := .F.
    self:Error       := ""
    self:IdCompany   := ""
    self:IdBranch    := ""
    self:IdProcesso  := ""
    self:Response    := ""
    self:Content     := ""
    self:Agendamento := ""

    self:DF0 := {}
    self:DF1 := {}
    self:DF2 := {}

    self:setIdProcesso(cProcesso)

Return

//-------------------------------------------------------------------
/*/{Protheus.doc} resetEnv
Descricao: Nao fecha ambiente em processamento REST.
/*/
//-------------------------------------------------------------------
Method resetEnv() class CentralProcTms

    // O framework REST controla o ambiente e seu encerramento.
    // Nao executar RpcClearEnv() neste contexto.

    ConOut("[CentralProcTms] Ambiente REST mantido pelo framework.")

Return

//-------------------------------------------------------------------
/*/{Protheus.doc} createEnv
Descricao: Valida o ambiente REST ja aberto pelo framework.
/*/
//-------------------------------------------------------------------
Method createEnv() class CentralProcTms

    Local cEmpAtual as Character
    Local cFilAtual as Character

    cEmpAtual := AllTrim(cEmpAnt)
    cFilAtual := AllTrim(cFilAnt)

    ConOut("[CentralProcTms] Empresa do ambiente REST: <" + cEmpAtual + ">")
    ConOut("[CentralProcTms] Filial do ambiente REST: <" + cFilAtual + ">")
    ConOut("[CentralProcTms] Empresa solicitada: <" + AllTrim(self:getCompany()) + ">")
    ConOut("[CentralProcTms] Filial solicitada: <" + AllTrim(self:getBranch()) + ">")

    If cEmpAtual != AllTrim(self:getCompany()) .Or. ;
       cFilAtual != AllTrim(self:getBranch())

        self:setError("Empresa/filial do ambiente REST diferente do tenantID informado.")
        self:setReturn(.F.)
        Return .F.
    EndIf

    self:setReturn(.T.)

Return .T.

//-------------------------------------------------------------------
/*/{Protheus.doc} GETS
Descricao: Metodos getters.
/*/
//-------------------------------------------------------------------
Method getReturn() class CentralProcTms
Return self:lReturn

Method getCompany() class CentralProcTms
Return self:IdCompany

Method getBranch() class CentralProcTms
Return self:IdBranch

Method getError() class CentralProcTms
Return self:Error

Method getRetorno() class CentralProcTms
Return self:Response

Method getIdProcesso() class CentralProcTms
Return self:IdProcesso

Method getOriResponse() class CentralProcTms
Return self:Content

Method getDF0() class CentralProcTms
Return self:DF0

Method getDF1() class CentralProcTms
Return self:DF1

Method getDF2() class CentralProcTms
Return self:DF2

Method getAgendamento() class CentralProcTms
Return self:Agendamento

//-------------------------------------------------------------------
/*/{Protheus.doc} SETS
Descricao: Metodos setters.
/*/
//-------------------------------------------------------------------
Method setReturn(lRet) class CentralProcTms
    self:lReturn := lRet
Return

Method setCompany(cId) class CentralProcTms
    self:IdCompany := cId
Return

Method setBranch(cId) class CentralProcTms
    self:IdBranch := cId
Return

Method setError(cError) class CentralProcTms

    If Empty(self:Error)
        self:Error := cError
    Else
        self:Error += Enter + cError
    EndIf

Return

Method setRetorno() class CentralProcTms

    Local oRetorno as Object

    oRetorno := JsonObject():New()

    oRetorno["nroAgendamento"] := self:getAgendamento()
    oRetorno["message"] := "Sucesso ao gerar o agendamento"

    self:Response := oRetorno:ToJson()

Return

Method setIdProcesso(cId) class CentralProcTms
    self:IdProcesso := cId
Return

Method setOriResponse(cResponse) class CentralProcTms
    self:Content := cResponse
Return

Method setDF0(aArray) class CentralProcTms
    self:DF0 := aArray
Return

Method setDF1(aArray) class CentralProcTms
    self:DF1 := aArray
Return

Method setDF2(aArray) class CentralProcTms
    self:DF2 := aArray
Return

Method setAgendamento(cIDAgendamento) class CentralProcTms
    self:Agendamento := cIDAgendamento
Return

//-------------------------------------------------------------------
/*/{Protheus.doc} GetSrvTms
Descricao: Busca o servico conforme os dados do agendamento.
/*/
//-------------------------------------------------------------------
User Function GetSrvTms(cCliDev, cLojDev, cTipFre, cTipTra, cCodNeg, cSerTMS)

    Local cCodServ as Character
    Local cQuery   as Character
    Local cAlias   as Character
    Local aContrat as Array
    Local aRet     as Array

    Default cCliDev := ""
    Default cLojDev := ""
    Default cTipFre := ""
    Default cTipTra := ""
    Default cCodNeg := ""

    aContrat := {}
    aRet     := {}
    cCodServ := ""

    aContrat := TMSContrat(cCliDev, cLojDev,,,.T.,cTipFre,.T.,"1",,,,,cTipTra,,,,,,,,,cCodNeg)

    If Len(aContrat) > 0

        cQuery := " SELECT "
        cQuery += " DDA_SERVIC, DDA_TABFRE, DDA_TIPTAB, DDA_TABALT, DDA_TIPALT, "
        cQuery += " DDA.R_E_C_N_O_ RECDDA, DDA_CODNEG, "
        cQuery += " DC5_SERTMS, DC5_TIPTRA, DC5_DOCTMS, MAX(DC5.R_E_C_N_O_) RECDC5 "
        cQuery += " FROM " + RetSqlName("DDA") + " DDA, " + RetSqlName("DC5") + " DC5 "
        cQuery += " , " + RetSqlName("DDC") + " DDC "
        cQuery += " WHERE DDA_FILIAL = '" + xFilial("DDA") + "' "
        cQuery += " AND DDA_NCONTR = '" + aContrat[1, 1] + "' "

        If !Empty(cCodNeg)
            cQuery += " AND DDA_CODNEG = '" + cCodNeg + "' "
        EndIf

        cQuery += " AND DDA.D_E_L_E_T_ = ' ' "
        cQuery += " AND DDC.DDC_FILIAL = '" + xFilial("DDC") + "' "
        cQuery += " AND DDC.DDC_NCONTR = DDA.DDA_NCONTR "
        cQuery += " AND DDC.DDC_CODNEG = DDA.DDA_CODNEG "
        cQuery += " AND DDC.D_E_L_E_T_ = ' ' "
        cQuery += " AND DC5_FILIAL = '" + xFilial("DC5") + "' "
        cQuery += " AND DC5_SERVIC = DDA_SERVIC "
        cQuery += " AND DC5_DOCTMS <> '3' "

        If !Empty(cSerTMS)
            cQuery += " AND DC5_SERTMS = '" + cSerTMS + "' "
        EndIf

        If !Empty(cTipTra)
            cQuery += " AND DC5_TIPTRA = '" + cTipTra + "' "
        EndIf

        cQuery += " AND DC5.D_E_L_E_T_ = ' ' "
        cQuery += " GROUP BY DDA_CODNEG, DDA_SERVIC, DDA_TABFRE, DDA_TIPTAB, "
        cQuery += " DDA_TABALT, DDA_TIPALT, DDA.R_E_C_N_O_, "
        cQuery += " DC5_SERTMS, DC5_TIPTRA, DC5_DOCTMS "

        cAlias := MpSysOpenQuery(ChangeQuery(cQuery))

        If !Empty(cAlias)
            dbSelectArea(cAlias)

            While !(cAlias)->(Eof())
                aAdd(aRet, {(cAlias)->DDA_SERVIC, ;
                    Tabela("L4", (cAlias)->DDA_SERVIC, .F.), ;
                    , (cAlias)->DDA_CODNEG})

                (cAlias)->(dbSkip())
            EndDo

            (cAlias)->(dbCloseArea())
        EndIf

        If Len(aRet) > 0
            cCodServ := aRet[1][1]
        EndIf

    EndIf

Return cCodServ
