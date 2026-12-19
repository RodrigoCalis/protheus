#include "protheus.ch"
#include "parmtype.ch"
#include 'FWMVCDEF.CH'

//-------------------------------------------------------------------
/*/{Protheus.doc} CUSTOMERVENDOR
Ponto de entrada para incluir automaticamente um  item contábil ou
conta contábil para cada fornecedor cadastrado.

@type function
@author CES J.Donizete
@since 02/2022
@version P12.1.33
@Return
/*/
//-------------------------------------------------------------------

User Function CUSTOMERVENDOR()

Local oObj
Local nOper
Local aParam := PARAMIXB
Local cIdPonto := ""
Local cIdModel := ""
Local xRet     := .t.

// Usado pelo ERP+
Local cCtaFor := ""
Local cCtaAdt := ""
Local cPrefNor:= ""
Local cPrefAdt:= ""
// Variáveis para o plano referencial
Local cEntRef := ""
Local cCodPla := ""
Local cVersao := ""
Local cRefNor := ""
Local cRefAdt := ""
Local cCusto  := ""

If aParam <> NIL

    oObj := aParam[1]
    nOper := oObj:GetOperation()

    cIdPonto := aParam[2]
    cIdModel := aParam[3]

    If cIdPonto == "MODELCOMMITTTS"

        If nOper == MODEL_OPERATION_INSERT

            If SuperGetMV("ZZ_TPCTA", .f., 0)==1 //Criação é por conta contábil

                MsgInfo("Olá! Este PE precisa ser analisado, se há uma regra especifica do cliente para criar a conta. Gentileza revisar o fonte PECUSTOMERVENDOR.PRW", "#ERP+PECUSTOMERVENDOR")
                Return xRet

                If !ExistBlock("TIPAC018",.F.,.T.)
                    MsgStop("Progama TIPAC018 não encontra-se no RPO. Conta/Item não será criado", "#CUSTOMERVENDOR: Erro")
                    Return xRet
                EndIf

                // Aqui você pode definir regras para compor a conta usando Z2_ZZTIPO (precisa configurar o campo como usado)

                // Defina aqui a regra do Fornecedor...
                If SA2->A2_EST=="EX"
                    cPrefNor := "" //informe prefixo da conta de fornecedores
                    cRefNor  := "" //informe referencial ref.a fornecedores
                    cPrefAdt := "" //informe prefixo da conta da conta de adiantamento a fornecedores
                    cRefAdt  := "" //informe referencial ref.adiantamento a fornecedores
                    cEntRef  := "10" //verificar de acordo com o cliente
                else
                    cPrefNor := "2101" //informe prefixo da conta de fornecedores
                    cRefNor  := "" //informe referencial ref.a fornecedores
                    cPrefAdt := "1101" //informe prefixo da conta da conta de adiantamento a fornecedores
                    cRefAdt  := "" //informe referencial ref.adiantamento a fornecedores
                    cEntRef  := "10" //verificar de acordo com o cliente
                EndIf

                // Conta do fornecedor
                cCtaFor :=  cPrefNor + SA2->A2_COD+SA2->A2_LOJA

                // Conta de adiantamento (caso necessário)
                cCtaAdt :=  cPrefAdt + SA2->A2_COD+SA2->A2_LOJA

                If Empty(SA2->A2_CONTA) .And. !Empty(cCtaFor)
                        // Criação de conta do fornecedor
                        If U_TIPAC018(cCtaFor,M->A2_NOME,2,3,cRefNor,cEntRef,cCodPla,cVersao,cCusto,/*cFilEnt,cAcCust,cAcItem,cAcCl,cCcObr,cItObr,cClObr*/) //Código, Desc.Conta, 1-Cliente/2-Fornecedor,3-Inclusão/5-Exclusão,cCtaRef,cEntRef,cCodPla,cVersao,cCusto,Filial
                            SA2->A2_CONTA := cCtaFor // Atualiza o cadastro
                        EndIf
                EndIf

                If SA2->(FieldPos("A2_ZZCTAAD")) > 0
                    If Empty(SA2->A2_ZZCTAAD) .And. !Empty(cCtaAdt)
                        If U_TIPAC018(cCtaAdt,SA2->A2_NOME,2,3,cRefAdt,cEntRef,cCodPla,cVersao,cCusto,/*cFilEnt,cAcCust,cAcItem,cAcCl,cCcObr,cItObr,cClObr*/) //Código, Desc.Conta, 1-Cliente/2-Fornecedor,3-Inclusão/5-Exclusão,cCtaRef,cEntRef,cCodPla,cVersao,cCusto,Filial
                            SA2->A2_ZZCTAAD := cCtaAdt
                        EndIf
                    EndIf
                EndIf

            ElseIf SuperGetMV("ZZ_TPCTA", .f., 0)==2 //Criação é por item contábil

                If !ExistBlock("TIPAC018",.F.,.T.)
                    MsgStop("Progama TIPAC018 não encontra-se no RPO. Conta/Item não será criado", "#CUSTOMERVENDOR: Erro")
                    Return xRet
                EndIf

                cPrefNor := "F" // Defina aqui qual o prefixo desejado para o código do item contábil
                cCtaFor :=  cPrefNor + SA2->A2_COD+SA2->A2_LOJA
                U_TIPAC018(cCtaFor,SA2->A2_NOME,2,3,cRefNor,cEntRef,cCodPla,cVersao,cCusto,/*cFilEnt,cAcCust,cAcItem,cAcCl,cCcObr,cItObr,cClObr*/) //Código, Desc.Conta, 1-Cliente/2-Fornecedor,3-Inclusão/5-Exclusão,cCtaRef,cEntRef,cCodPla,cVersao,cCusto,Filial

                If Empty(EJEFOR("MVCONTROL-FOR")) .OR. EJEFOR("MVCONTROL-FOR") == NIL
                    MsgInfo("Como esta sendo usado Item Contábil para controlar cliente/fornecedor, a chave MVCONTROL-FOR da tabela CWK " + ;
                        "precisa ser configurada com a composição do código do fornecedor.", "#ERP+PECUSTOMERVENDOR")
                EndIf

            EndIf

        ElseIf nOper == MODEL_OPERATION_DELETE
            If !Empty(SA2->A2_CONTA)
                MsgInfo("A exclusao de conta contabil deve ser manual. Avisar o contador para excluir a(s) conta(s):" + ;
                (chr(13) + chr(10)) + SA2->A2_CONTA, "#ERP+PECUSTOMERVENDOR")
            EndIf
        EndIf
    EndIf
EndIf

Return xRet
