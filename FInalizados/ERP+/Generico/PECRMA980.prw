#include "protheus.ch"
#include "parmtype.ch"
#include 'FWMVCDEF.CH'

//-------------------------------------------------------------------
/*/{Protheus.doc} CRMA980
Ponto de entrada para incluir automaticamente um  item contábil para
cada cliente cadastrado.

@type function
@author Jose Donizete R.Silva
@since 02/2022
@version P12.1.33
@Return
/*/
//-------------------------------------------------------------------

User Function CRMA980()

Local oObj
Local nOper
Local aParam := PARAMIXB
Local cIdPonto := ""
Local cIdModel := ""
Local xRet     := .t.

// Usado pelo ERP+
// Observação: para este PE funcionar alterar o parâmetro MV_MVCSA1 com .T.
Local cCtaCli := ""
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

If SuperGetMV("ZZ_TPCTA", .f., 0)==0
    Return xRet
EndIf

If aParam <> NIL

    oObj := aParam[1]
    nOper := oObj:GetOperation()

    cIdPonto := aParam[2]
    cIdModel := aParam[3]

    If cIdPonto == "MODELCOMMITTTS"

        If nOper == MODEL_OPERATION_INSERT

            If !ExistBlock("TIPAC018",.F.,.T.)
                MsgStop("Progama TIPAC018 não encontra-se no RPO. Conta/Item não será criado", "#CUSTOMERVENDOR: Erro")
                Return xRet
            EndIf

            If SuperGetMV("ZZ_TPCTA", .f., 0)==1 //Criação é por conta contábil

                // Revisar e apagar ou comentar as duas linhas abaixo
                MsgInfo("Olá! Este PE precisa ser analisado se há uma regra especifica do cliente para criar a conta. Gentileza revisar o fonte PECRMA980.PRW", "#ERP+PECRMA980")
                Return xRet

                // Defina aqui a regra do Cliente...
                If SA1->A1_EST=="EX"
                    cPrefNor := "" //informe prefixo da conta de clientes
                    cRefNor  := "" //informe referencial ref.a clientes
                    cPrefAdt := "" //informe prefixo da conta da conta de adiantamento a clientes
                    cRefAdt  := "" //informe referencial ref.adiantamento a clientes
                    cEntRef  := "10" //verificar de acordo com o clientes
                else
                    cPrefNor := "" //informe prefixo da conta de clientes
                    cRefNor  := "" //informe referencial ref.a clientes
                    cPrefAdt := "" //informe prefixo da conta da conta de adiantamento a clientes
                    cRefAdt  := "" //informe referencial ref.adiantamento a clientes
                    cEntRef  := "10" //verificar de acordo com o clientes
                EndIf

                // Conta do cliente
                cCtaCli :=  cPrefNor + SA1->A1_COD+SA1->A1_LOJA

                // Conta de adiantamento (caso necessário)
                cCtaAdt :=  cPrefAdt + SA1->A1_COD+SA1->A1_LOJA

                If Empty(SA1->A1_CONTA) .And. !Empty(cCtaCli)
                        // Criação de conta do fornecedor
                        If U_TIPAC018(cCtaCli,SA1->A1_NOME,1,3,cRefNor,cEntRef,cCodPla,cVersao,cCusto,/*cFilEnt,cAcCust,cAcItem,cAcCl,cCcObr,cItObr,cClObr*/) //Código, Desc.Conta, 1-Cliente/2-Fornecedor,3-Inclusão/5-Exclusão,cCtaRef,cEntRef,cCodPla,cVersao,cCusto
                            SA1->A1_CONTA := cCtaCli // Atualiza o cadastro
                        EndIf
                EndIf

                If SA1->(FieldPos("A1_ZZCTAAD")) > 0
                    If Empty(SA1->A1_ZZCTAAD) .And. !Empty(cCtaAdt)
                        If U_TIPAC018(cCtaAdt,SA1->A1_NOME,1,3,cRefAdt,cEntRef,cCodPla,cVersao,cCusto,/*cFilEnt,cAcCust,cAcItem,cAcCl,cCcObr,cItObr,cClObr*/) //Código, Desc.Conta, 1-Cliente/2-Fornecedor,3-Inclusão/5-Exclusão,cCtaRef,cEntRef,cCodPla,cVersao,cCusto
                            SA1->A1_ZZCTAAD := cCtaAdt
                        EndIf
                    EndIf
                EndIf

            ElseIf SuperGetMV("ZZ_TPCTA", .f., 0)==2 //Criação é por item contábil
                cPrefNor := "C" // Defina aqui qual o prefixo desejado para o código do item contábil
                cCtaCli :=  cPrefNor + SA1->A1_COD+SA1->A1_LOJA
                U_TIPAC018(cCtaCli,SA1->A1_NOME,1,3,cRefNor,cEntRef,cCodPla,cVersao,cCusto,/*cFilEnt,cAcCust,cAcItem,cAcCl,cCcObr,cItObr,cClObr*/) //Código, Desc.Conta, 1-Cliente/2-Fornecedor,3-Inclusão/5-Exclusão,cCtaRef,cEntRef,cCodPla,cVersao,cCusto,Filial

                If Empty(EJEFOR("MVCONTROL-CLI")) .OR. EJEFOR("MVCONTROL-CLI") == NIL
                    MsgInfo("Como esta sendo usado Item Contábil para controlar cliente/fornecedor, a chave MVCONTROL-CLI da tabela CWK " + ;
                        "precisa ser configurada com a composição do código do cliente.", "#ERP+PECUSTOMERVENDOR")
                EndIf

            EndIf

        ElseIf nOper == MODEL_OPERATION_DELETE
            If !Empty(SA1->A1_CONTA)
                MsgInfo("A exclusao de conta contabil deve ser manual. Avisar o contador para excluir a(s) conta(s):" + ;
                (chr(13) + chr(10)) + SA1->A1_CONTA, "#ERP+PECRMA980")
            EndIf
        EndIf
    EndIf
EndIf

Return xRet
