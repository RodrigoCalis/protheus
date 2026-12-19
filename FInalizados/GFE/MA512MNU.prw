#Include "Totvs.ch"

/*/{Protheus.doc} MA512MNU
Ponto de entrada na rotina Expedições (MATA512) para habilitar ou desabilitar 
opções customizadas no menu de ações (aRotina).
@type Function
@author Marcos Vitorasso
@since 19/11/2026
@see https://tdn.totvs.com.br/display/public/PROT/MA512MNU+-+Habilitar+ou+desabilitar+browse
/*/
User Function MA512MNU()
    Local aArea     := GetArea()
    Local lHabilita := SuperGetMV("MV_ZZ512FR", .F., .T.) // Parâmetro para ativar/desativar a rotina

    If lHabilita
        // Adiciona a opção no menu da rotina MATA512
        // Estrutura: { Título, Função, Reservado, Operação (4=Alterar), Acesso, Habilita Browse }
        AAdd(aRotina, { "@Alterar Tipo Frete", "U_ECOFAT01()", 0, 4, 0, .F. })
    EndIf

    RestArea(aArea)
Return Nil
