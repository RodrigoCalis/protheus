#Include "Totvs.ch"

/*/{Protheus.doc} ECOFAT01
Rotina customizada para alteração do Tipo de Frete (F2_TPFRETE) a partir da rotina de Expedições (MATA512).
@type Function
@author Marcos Vitorasso
@since 19/11/2026
/*/
User Function ECOFAT01()
    Local aArea     := GetArea()
    Local aAreaSF2  := SF2->(GetArea())
    Local cMsgAviso := ""

    // Valida se há registro posicionado no Browse
    If SF2->(Eof())
        MsgStop("Nenhum documento de saída selecionado.", "Atenção")
        RestArea(aAreaSF2)
        RestArea(aArea)
        Return Nil
    EndIf

    // Alerta fiscal obrigatório antes da alteração
    cMsgAviso := "ATENÇÃO - ORIENTAÇÃO FISCAL:" + CRLF + CRLF
    cMsgAviso += "Qualquer alteração nos dados da Nota Fiscal (" + AllTrim(SF2->F2_DOC) + "/" + AllTrim(SF2->F2_SERIE) + ") "
    cMsgAviso += "deve ser previamente alinhada com o departamento Fiscal da empresa." + CRLF + CRLF
    cMsgAviso += "Ressaltamos a possibilidade de regularização das informações através da emissão de Carta de Correção Eletrônica (CC-e)." + CRLF + CRLF
    cMsgAviso += "Deseja prosseguir com a alteração do Tipo de Frete?"

    If MsgYesNo(cMsgAviso, "Alerta Fiscal - Alteração de Frete")
        fTelaFrete()
    EndIf

    RestArea(aAreaSF2)
    RestArea(aArea)
Return Nil

/*/{Protheus.doc} fTelaFrete
Monta a interface gráfica para seleção do novo Tipo de Frete com valor padrão "C" (CIF).
@type Static Function
@author Marcos Vitorasso
@since 19/11/2026
/*/
Static Function fTelaFrete()
    Local oDlg       := Nil
    Local oCombo     := Nil
    Local oBtnConf   := Nil
    Local oBtnCanc   := Nil
    Local aOpcoes    := {}
    Local cComboSel  := "C" // Opção inicial padrão definida como "C"
    Local cTpAtual   := AllTrim(SF2->F2_TPFRETE)
    Local lConfirmou := .F.

    // Opções padrão do campo F2_TPFRETE
    aOpcoes := { ;
        "C=CIF", ;
        "F=FOB", ;
        "T=Por conta terceiros", ;
        "R=Por conta remetente", ;
        "D=Por conta destinatário", ;
        "S=Sem frete" ;
    }

    DEFINE MSDIALOG oDlg TITLE "Alteração do Tipo de Frete" FROM 000, 000 TO 210, 420 PIXEL

        @ 010, 010 SAY "Documento / Série: " + AllTrim(SF2->F2_DOC) + " / " + AllTrim(SF2->F2_SERIE) SIZE 190, 010 OF oDlg PIXEL
        @ 022, 010 SAY "Tipo de Frete Atual: " + If(Empty(cTpAtual), "Não informado", cTpAtual) SIZE 190, 010 OF oDlg PIXEL

        @ 042, 010 SAY "Selecione o Novo Tipo de Frete:" SIZE 150, 010 OF oDlg PIXEL
        @ 052, 010 MSCOMBOBOX oCombo VAR cComboSel ITEMS aOpcoes SIZE 190, 012 OF oDlg PIXEL

        @ 080, 085 BUTTON oBtnConf PROMPT "Confirmar" SIZE 050, 015 OF oDlg PIXEL ACTION (lConfirmou := .T., oDlg:End())
        @ 080, 145 BUTTON oBtnCanc PROMPT "Cancelar"  SIZE 050, 015 OF oDlg PIXEL ACTION (lConfirmou := .F., oDlg:End())

    ACTIVATE MSDIALOG oDlg CENTERED

    If lConfirmou
        fGravaSF2(Left(cComboSel, 1))
    EndIf

Return Nil

/*/{Protheus.doc} fGravaSF2
Realiza o bloqueio do registro na SF2 e atualiza o campo F2_TPFRETE.
@type Static Function
@param cNovoFrete, Character, Código do novo tipo de frete (1 caractere)
@author Marcos Vitorasso
@since 19/11/2026
/*/
Static Function fGravaSF2(cNovoFrete)

    If SF2->(FieldPos("F2_TPFRETE")) > 0
        If RecLock("SF2", .F.)
            SF2->F2_TPFRETE := cNovoFrete
            SF2->(MsUnlock())
            MsgInfo("Tipo de frete alterado com sucesso para: " + cNovoFrete, "Sucesso")
        Else
            MsgStop("Não foi possível bloquear o registro da Nota Fiscal para alteração. Tente novamente.", "Erro de Bloqueio")
        EndIf
    Else
        MsgStop("Campo F2_TPFRETE não encontrado no dicionário de dados (SF2).", "Erro de Dicionário")
    EndIf

Return Nil
