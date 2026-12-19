#include "Totvs.ch"

/* 
Ponto de entrada executado após a montagem do array Acabec
antes das chamadas das rotinas automáticas que irão gerar 
o cabeçalho do pedido de vendas, do documento de entrada ou 
da fatura de entrada (localizado). É utilizado para permitir
que o usuário manipule o array aCabec que contém os itens do 
cabeçalho do pedido de vendas, documento de entrada ou fatura de entrada. 
É passado um parâmetro para identificar a rotina a ser executada após o ponto de entrada.
*/

User Function M310CABEC

Local cProg  :=  PARAMIXB[1]
Local aCabec :=  PARAMIXB[2]
Local aPar   :=  PARAMIXB[3]

If cProg == 'MATA410'    
 aadd(aCabec,{'C5_XPEDEMB','N',Nil}) 
Endif

Return(aCabec)
