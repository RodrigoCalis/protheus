#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} execFatAutp
Executa o faturamento do pedido

@author Geeker Company - David de Oliveira
@since 13/03/2023
@version 1.0
/*/
user function uExecFatAut()
	local oexecFatAut 	:= execFatAut():new()
	local oGkFAtAut     := GKFATAUT():New()
	Local cErro			:= " "

	if MsgYesNo("Deseja faturar o Agendamento?")

		oGkFAtAut:TstTSS()

		cErro:= oGkFAtAut:cError

		if empty(cErro)

			oexecFatAut:manregis_execFatAut()	
		
		else

			Aviso(FunDesc(), cErro, {"OK"}, 3, "ExecFatAut  ")
		
		endif
	
	endif

return

/*/{Protheus.doc} execFatAut
Executa o faturamento do pedido
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
class execFatAut

    data cErro
	data cLog
	data aDados
	data lCred
	data lEstoque
	data cTipoProduto
	data cLocal
	data cProduto
	data nValTrf
	data aPrdTrf
	data aDocSD3
	data cDocSD3

	data nVolume1
	data nVolume2
	data cEspecie1
	data cEspecie2
	data nPbruto
	data nPliq
	data nDesKG 
    data nCapaciMax
	data lCapacidade

	data lFat

    data oDadosEmbarque
	data oDadosPesagem
    data oDocSaidaClass
	data oExecPesagem

	method new() constructor

    method manregis_execFatAut()
	method getItens_DadosPesagem() 
    method setInfo_execFatAut()
    method vldFat_execFatAut()
    method geraSC9_execFatAut()
    method desRecC9_execFatAut()
    method libPedido_execFatAut()
	method prepDoc_execFatAut()
	method gerNFByLib_execFatAut()
	method validEmbarque_execFatAut()
    method DocSaidaClass()
	method atuSC6_execFatAut()
	method avalCredito_execFatAut()
	method geraSaldoC9_execFatAut()
	method validPedido_execFatAut()
	method setAfericao_execFatAut()
	method setPbruto_execFatAut()
	method validEstoque_execFatAut()
	method validCapacidade_DadosPesagem()
	method CheckSC9_execFatAut()
	method TransfReserva_DadosPesagem() 
	method GetDocSD3_execFatAut()
	method validQtdFat_execFatAut()


endclass

/*/{Protheus.doc} new_execFatAut
Metodo construtor
@author David de Oliveira - Geeker Company
@since 01/02/2023 
@version 1.0
/*/
method new() class execFatAut

        ::cErro        	:= ""
		::cLog			:= ""
		::aDados	   	:= {}
		::lCred		   	:= .T.
		::lEstoque	   	:= .T.
		::aDocSD3		:= {}

		::cTipoProduto	:= ""
		::cLocal		:= ""
		::cProduto		:= ""
		::nValTrf		:= 0
		::aPrdTrf		:= {}
		

		::nPbruto	   	:= 0
		::nPliq		   	:= 0
	    ::nVolume1	   	:= 0
	    ::nVolume2	   	:= 0	 
		::nDesKG 	   	:= 0
	    ::cEspecie1	   	:= ''
	    ::cEspecie2	   	:= ''
		::lCapacidade  	:= .F.

		::lFat			:= .T.
return

/*/{Protheus.doc} manregis_execFatAut
executa metodos para preparar o documento de saida

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method manregis_execFatAut() class execFatAut

	if( Empty( ::cErro ) )
	  FwMsgRun(,{|| ::getItens_DadosPesagem()}, , "Iniciando Faturamento..." )  	
	endIf

	if( Empty( ::cErro ) )
	  FwMsgRun(,{|| ::validEmbarque_execFatAut()}, , "Validando Agendamento..." )  	
	endIf
		
	if( Empty( ::cErro ) )
	  FwMsgRun(,{|| ::validEstoque_execFatAut()}, , "Validando estoque.." )  	
	endIf
	
	if( Empty( ::cErro ) ) //.And. Z99->Z99_TPTRAN = '1'

	  FwMsgRun(,{|| ::validCapacidade_ExecPesagem()}, , "Validando capacidade..." )  	

	endIf

	/*
	if( Empty( ::cErro ) )
	  FwMsgRun(,{|| ::validPedido_execFatAut()}, , "Validando Agendamento..." )  	
	endIf
	*/
	if( Empty( ::cErro ) )
	  FwMsgRun(,{|| ::setAfericao_execFatAut()}, , "Setando dados do transporte..." )  	
	endIf

	if( Empty( ::cErro ) )
	  FwMsgRun(,{|| ::setPbruto_execFatAut()}, , "Setando dados do transporte..." )  	
	endIf

	if( Empty( ::cErro ) )

	  FwMsgRun(,{|| ::desRecC9_execFatAut()}, , "Estornando liberação..." )  	
        
    endIf

/*
    if( Empty( ::cErro ) )

	  FwMsgRun(,{|| ::libPedido_execFatAut()}, , "Executando liberação..." )  
        
    endIf

*/	
	if( Empty( ::cErro ) )

		FwMsgRun(,{|| ::atuSC6_execFatAut()}, , "Atualizando quantitades no pedido..." )  
		
	endIf

	if( Empty( ::cErro ) )
		FwMsgRun(,{|| ::geraSC9_execFatAut()}, , "Executando liberação..." )  	
	endIf


	if empty(::cErro)


		if( Empty( ::cErro ) )
			FwMsgRun(,{|| ::geraSaldoC9_execFatAut()}, , "Gerando saldo disponível..." )  	
		endIf
			
		if( Empty( ::cErro ) )
			FwMsgRun(,{|| ::prepDoc_execFatAut()}, , "Preparando documento saída..." )  
			
		endIf


    else

        Aviso(FunDesc(), ::cErro, {"OK"}, 3, "ExecFatAut  ")

	endif


return


/*/{Protheus.doc} getItens_DadosPesagem
metodo para consultar dados

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method getItens_DadosPesagem() class execFatAut


        ::oDadosPesagem   := DadosPesagem():new_DadosPesagem()

        ::oDadosPesagem:cEmbarque       := Z99->Z99_COD

        ::aDados := ::oDadosPesagem:getByBd_DadosPesagem()

return

/*/{Protheus.doc} validEstoque_execFatAut
metodo para consultar dados

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method validEstoque_execFatAut() class execFatAut
Local nx
Local lTransfer := GetMv("MV_XTRFAUT",.F.,.F.) //Habilita trasnferência Automática no faturamento
Local nSaldoSB2	:= 0
local aSaldo	:= {}
Local cMVTPPRD  := GetMv("MV_XTPPRDF",.F.,"PA/ME") //Habilita trasnferência Automática no faturamento

::aPrdTrf := {}


		for nx:=1 to len(::aDados)

			/*
			if  SC6->(DBSeek(xFilial("SC6")+::aDados[nx]:cPedido+;
											alltrim(::aDados[nx]:cItem)+;
													::aDados[nx]:cProduto))

				::lEstoque := A440VerSB2(::aDados[nx]:nPesoTot,.F.,.F.,,,.T.)
			*/
				::cTipoProduto := ""
				::cLocal	   := ""
				::cProduto     := ::aDados[nx]:cProduto
				nSaldoSB2	   := 0
				

				::cTipoProduto := Posicione("SB1",1,xFilial("SB1")+::aDados[nx]:cProduto,"B1_TIPO")

				::cLocal := Posicione("SB1",1,xFilial("SB1")+::aDados[nx]:cProduto,"B1_LOCPAD")


					If lTransfer .And. ::cTipoProduto $ cMVTPPRD //"PA/ME" 

							dbSelectArea("SB2")
							dbSeek(xFilial("SB2") + ::aDados[nx]:cProduto + ::cLocal)
							
							aSaldo := CalcEst(::aDados[nx]:cProduto,::cLocal,ddatabase+1,cFilAnt)

							nSaldoSB2 := aSaldo[1]
							
							::nValTrf := ::aDados[nx]:nPesoTot - nSaldoSB2

							if ::nValTrf > 0

								aadd(::aPrdTrf,{::cProduto,::nValTrf,::cTipoProduto})

							endif
							
					endif
			//endif

		next nx



					if len(::aPrdTrf) > 0

							::TransfReserva_DadosPesagem()

					endif

					if !::lEstoque

						::cErro := "Produto sem saldo para atender o Agendamento."

					endif

return ::cErro

/*/{Protheus.doc} TransfReserva_DadosPesagem
metodo para executar transferencia entre estoque

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method TransfReserva_DadosPesagem() class execFatAut
Local aAuto		   := {}
Local cProdReserva := ""
Local nx
Local nOpcAuto := 3
Local cDoctrf := ""

Private lMsErroAuto := .F.
	
	::aDocSD3 := {}

	::cDocSD3 := ::GetDocSD3_execFatAut()

	 aadd(aAuto,{/*GetSx8Num("SD3","D3_DOC")*/::cDocSD3,dDataBase}) //Cabecalho

	ConfirmSX8()

			for nx = 1 to len(::aPrdTrf)

					if ::aPrdTrf[nx][3] = "PA"

							cProdReserva := GetMv("MV_XPRDPA",.F.,"MP0000001")

					elseif ::aPrdTrf[nx][3] = "ME"

							cProdReserva := GetMv("MV_XPRDREV",.F.,"RV0000001")

					Endif

					aLinha := {}

						//Origem 

							SB1->(DbSeek(xFilial("SB1")+PadR(cProdReserva, tamsx3('D3_COD') [1])))

							aadd(aLinha,SB1->B1_COD)	 //D3_COD
							aadd(aLinha,SB1->B1_DESC) 	 //D3_DESCRI
							aadd(aLinha,SB1->B1_UM)      //D3_UM		
							aadd(aLinha,SB1->B1_LOCPAD)  //D3_LOCAL		
							aadd(aLinha,"")				 //D3_LOCALIZ			

						//Destino 
							SB1->(DbSeek(xFilial("SB1")+PadR(::aPrdTrf[nx][1], tamsx3('D3_COD') [1])))

							aadd(aLinha,SB1->B1_COD)	 //D3_COD		
							aadd(aLinha,SB1->B1_DESC) 	 //D3_DESCRI				
							aadd(aLinha,SB1->B1_UM)      //D3_UM		
							aadd(aLinha,SB1->B1_LOCPAD)  //D3_LOCAL		
							aadd(aLinha,"")				 //D3_LOCALIZ		

							aadd(aLinha,"") //D3_NUMSERI		
							aadd(aLinha,"")	//D3_LOTECTL  		
							aadd(aLinha,"") //D3_NUMLOTE		
							aadd(aLinha,stod(''))	//D3_DTVALID		
							aadd(aLinha,0)	//D3_POTENCI	

						//Quantidade
							aadd(aLinha,::aPrdTrf[nx][2])	//D3_QUANT	  

							aadd(aLinha,0)	//D3_QTSEGUM		
							aadd(aLinha,"") //D3_ESTORNO		
							aadd(aLinha,"") //D3_NUMSEQ 		
							aadd(aLinha,'')	//D3_LOTECTL		
							aadd(aLinha,stod(''))	//D3_DTVALID		
							aadd(aLinha,"")	//D3_ITEMGRD
							aadd(aLinha,"")	//D3_OBSERVA

						aAdd(aAuto,aLinha)

						aadd(::aDocSD3, {aAuto[1][1],SB1->B1_COD,cProdReserva})

			next nx

					MSExecAuto({|x,y| mata261(x,y)},aAuto,nOpcAuto)

					if lMsErroAuto 
					
						MostraErro()

						::lEstoque := .F.
						
					else

						::lEstoque := .T.

					EndIf
return

/*/{Protheus.doc} geraSC9_execFatAut
metodo para liberar pedido de venda / gerar SC9

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method geraSC9_execFatAut() class execFatAut
local nx
local aEmpenho    := {}
local pTol := GetMv('MV_XTOLEMB')
local nValTol     := 0 
local nLimCred    := 0
Local nValCred    := 0
local nVlAprov	  := 0
Local nValFat 	  := 0
Local nQtdEnt	  := 0 
Local lRet		  := .T.
local cAliasTmp := GetNextAlias() 
local cAliasSC9 := GetNextAlias() 

Public _lEmb	  := .F.

	for nx:=1 to len(::aDados)
		
		//if ::aDados[nx]:cFatLib != 'S'  //Se liberado manual, já existe C9

			iif(Select(cAliasTmp)>0,(cAliasTmp)->(DbCloseArea()),Nil)

				cQuery :=		 "				   										   "
				cQuery += CRLF + " SELECT R_E_C_N_O_ as RECNO ,C9_QTDLIB                   "
				cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
				cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ ::aDados[nx]:cPedido +"'         "
				cQuery += CRLF + " AND   C9_ITEM    = '" + ::aDados[nx]:cItem +"'          "
				cQuery += CRLF + " AND   C9_CLIENTE    = '" + ::aDados[nx]:cCliente +"'    "
				cQuery += CRLF + " AND   C9_LOJA       = '" + ::aDados[nx]:cLoja    +"'    "
				cQuery += CRLF + " AND   C9_FILIAL  = '" + xFilial("SC9")+"'               "
				cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
				cQuery += CRLF + " AND   C9_XEMBARQ  = ''					               "
				cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
				cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

				TcQuery cQuery New Alias (cAliasTmp)

					If (cAliasTmp)->C9_QTDLIB = ::aDados[nx]:nPesoTot

						dbSelectArea("SC9")
						SC9->(DbGoTo((cAliasTmp)->RECNO))

						RecLock("SC9",.F.)

							SC9->C9_XEMBARQ := Z99->Z99_COD

						SC9->(MsUnlock())

						lRet := .F.
						
					endif
		if lRet

				DbSelectArea("SA1")
				DbSetOrder(1)
				SA1->(DbSeek(xFilial('SA1')+::aDados[nx]:cCliente+::aDados[nx]:cLoja))

				nLimCred    := (SA1->A1_LC - SA1->A1_SALDUP - SA1->A1_SALPEDL) 

				nValTol 	:= (nLimCred*pTol)/100

				nValCred	:= nLimCred+nValTol

				nQtdEnt		:= SC6->C6_QTDENT

				DbSelectArea("SC6")
				DbSetOrder(1)		

				if  SC6->(DBSeek(xFilial("SC6")+::aDados[nx]:cPedido+;
										alltrim(::aDados[nx]:cItem)+;
												::aDados[nx]:cProduto))

					nVlAprov := SC6->C6_PRCVEN * SC6->C6_XQTDEMB 
					
					nVlAprov += (nVlAprov*pTol)/100

					nValFat :=  ::aDados[nx]:nPesoTot * SC6->C6_PRCVEN

                	iif(Select(cAliasSC9)>0,(cAliasSC9)->(DbCloseArea()),Nil)

						cQuery :=		 "				   										   "
						cQuery += CRLF + " SELECT R_E_C_N_O_ as RECNO                              "
						cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
						cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ ::aDados[nx]:cPedido +"'         "
						cQuery += CRLF + " AND   C9_ITEM    = '" + ::aDados[nx]:cItem +"'          "
						cQuery += CRLF + " AND   C9_CLIENTE    = '" + ::aDados[nx]:cCliente +"'    "
						cQuery += CRLF + " AND   C9_LOJA       = '" + ::aDados[nx]:cLoja    +"'    "
						cQuery += CRLF + " AND   C9_FILIAL  = '" + xFilial("SC9")+"'               "
						cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
						cQuery += CRLF + " AND   C9_XEMBARQ  = '"+Z99->Z99_COD+"'                  "
						cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
						cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

						TcQuery cQuery New Alias (cAliasSC9)

						if empty((cAliasSC9)->RECNO)
					
								if ( nValFat > nVlAprov) 

									::lCred := MaAvalCred(::aDados[1]:cCliente,::aDados[1]:cLoja,nValFat,SC5->C5_MOEDA,.T.,aEmpenho,0,nValCred)									

											Begin Transaction

												SC6->(RecLock("SC6",.F.))

													if ::lCred 
														MaLibDoFat((SC6->(RecNo())) ,::aDados[nx]:nPesoTot,.T.,.F.,.F.,.F.,.F.,.F.) //Sem bloqueio
													else	
														MaLibDoFat((SC6->(RecNo())) ,::aDados[nx]:nPesoTot,.F.,.F.,.T.,.F.,.F.,.F.) // Com bloqueio
													endif
													
												SC6->(MsUnlock())

											End Transaction

											if !(::lCred)

												::cErro += "Pedido "+::aDados[nx]:cPedido+" com bloqueio de crédito, favor consultar comercial. " 
												::cErro += CRLF + "Valor Aprovado: " + Transform(nVlAprov,"@E 9,999,999.999")
												::cErro += CRLF + "Valor a Faturar: " + Transform(nValFat,"@E 9,999,999.999")
												
											endif

								else
											MaLibDoFat((SC6->(RecNo())) ,::aDados[nx]:nPesoTot,.T.,.F.,.F.,.F.,.F.,.F.)// Sem Bloqueio
								endif
						endif
					
				Endif		

		endif
	//endif
	next nX

return ::cErro

/*/{Protheus.doc} geraSaldoC9_execFatAut
metodo para gera saldo  SC9 com a quantidade restante
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method geraSaldoC9_execFatAut() class execFatAut
local nx
local SldPed	:= 0
local cAliasSC9 := GetNextAlias() 
local nQtdLib	:= 0

Public _lEmb	:= .T.


	for nx:=1 to len(::aDados)

				DbSelectArea("SC6")
				DbSetOrder(1)		

				if  SC6->(DBSeek(xFilial("SC6")+::aDados[nx]:cPedido+;
										alltrim(::aDados[nx]:cItem)+;
												::aDados[nx]:cProduto))

				SldPed := SC6->C6_QTDVEN - (SC6->C6_QTDENT + ::aDados[nx]:nPesoTot)

					if SldPed > 0

						dbSelectArea("SC9")
						SC9->(dbSetOrder(12)) 

						iif(Select(cAliasSC9)>0,(cAliasSC9)->(DbCloseArea()),Nil)

						cQuery :=		 "				   										   "
						cQuery += CRLF + " SELECT C9_QTDLIB                                "
						cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
						cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ ::aDados[nx]:cPedido +"'         "
						cQuery += CRLF + " AND   C9_ITEM    = '" + ::aDados[nx]:cItem +"'          "
						cQuery += CRLF + " AND   C9_CLIENTE    = '" + ::aDados[nx]:cCliente +"'    "
						cQuery += CRLF + " AND   C9_LOJA       = '" + ::aDados[nx]:cLoja    +"'    "
						cQuery += CRLF + " AND   C9_FILIAL  = '" + xFilial("SC9")+"'               "
						cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
						cQuery += CRLF + " AND   C9_XEMBARQ  != '"+Z99->Z99_COD+"'                 "
						cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
						cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

						TcQuery cQuery New Alias (cAliasSC9)

						while  (cAliasSC9)->(!Eof()) 

							 nQtdLib += (cAliasSC9)->C9_QTDLIB

							 (cAliasSC9)->(DbSkip())

						enddo

							SldPed := SldPed - nQtdLib
							
								If SldPed > 0

									Begin Transaction

										SC6->(RecLock("SC6",.F.))

											MaLibDoFat((SC6->(RecNo())) ,SldPed,.T.,.F.,.F.,.F.,.F.,.F.)
											
										SC6->(MsUnlock())
								
									End Transaction

								endif
						

					endif

				endif
		
	next nX

return ::cErro

/*/{Protheus.doc} desRecC9_execFatAut
Deslibera os itens pela SC9
@author Geeker
@since 07/07/2017 
@version 1.0
/*/
method desRecC9_execFatAut() class execFatAut
	local nx
	local cQuery := ""
	Local cAliasSeq := GetNextAlias()

	for nx:=1 to len(::aDados)

		//if ::aDados[nx]:cFatLib != 'S'  // Se pedido foi liberado manualmente, continua o faturamento

		
			iif(Select(cAliasSeq)>0,(cAliasSeq)->(DbCloseArea()),Nil)

			cQuery :=		 "				   										   "
			cQuery += CRLF + " SELECT R_E_C_N_O_ AS REC                                "
			cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
			cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ ::aDados[nx]:cPedido +"'         "
			cQuery += CRLF + " AND   C9_ITEM    = '" + ::aDados[nx]:cItem +"'          "
			cQuery += CRLF + " AND   C9_CLIENTE    = '" + ::aDados[nx]:cCliente +"'    "
			cQuery += CRLF + " AND   C9_LOJA       = '" + ::aDados[nx]:cLoja    +"'    "
			cQuery += CRLF + " AND   C9_FILIAL  = '" + xFilial("SC9")+"'               "
			cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
			cQuery += CRLF + " AND   C9_XEMBARQ  = '"+Z99->Z99_COD+"'                  "
			cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
			cQuery += CRLF + " ORDER BY C9_SEQUEN DESC                                 "

			TcQuery cQuery New Alias (cAliasSeq)

			if !empty((cAliasSeq)->REC)

				dbSelectArea("SC9")
				SC9->(DbGoTo((cAliasSeq)->REC))

							//Estorno de Liberaçãoo de Pedido. (david.silFatxFun.prx)
							SC9->(DbGoTo(SC9->(RecNo())))
						
								lRet := SC9->(A460Estorna())

							u_UnLkLibEstor()
							
						if(!lRet)
							::cErro:= "Problema ao desempenhar o pedido"
						endIf
			endif

		//endif

	next nx


return ::cErro
/*/{Protheus.doc} GetDocSD3_execFatAut
metodo para liberar cabeçalho pedido
@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
method GetDocSD3_execFatAut() class execFatAut
Local cAliasTop  := GetNextAlias()
		
		
		cQuery:= " SELECT "+Char(10)
		cQuery+= " 	MAX(SD3.D3_DOC) D3_DOC "+Char(10)
		cQuery+= " FROM "+Char(10)
		cQuery+= " 	"+RetSqlName("SD3")+" SD3 "+Char(10)
		cQuery+= " WHERE "+Char(10)
		cQuery+= " 	 SD3.D_E_L_E_T_ = ' ' "+Char(10)
		cQuery+= " AND SD3.D3_FILIAL  = '"+xFilial("SD3")+"' "+Char(10)
		cQuery+= " AND SUBSTRING(SD3.D3_DOC,1,2) <> ('SK') "+Char(10)
  		cQuery+= " AND SUBSTRING(SD3.D3_DOC,1,5) <> ('INVEN') "+Char(10)
		cQuery+= " AND SD3.D3_ESTORNO = ' ' "+Char(10)

		TcQuery cQuery New Alias (cAliasTop)

		::cDocSD3 := soma1((cAliasTop)->D3_DOC)

Return ::cDocSD3



/*/{Protheus.doc} libPedido_execFatAut
metodo para liberar cabeçalho pedido
@author David de Oliveira - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
method libPedido_execFatAut() class execFatAut
	Local aArea     := GetArea()
	Local aAreaSC6  := SC6->(GetArea())
    Local aAreaSC5  := SC5->(GetArea())
	Local lLibPed	:= .T.

    dbSelectArea("SC5")
	dbSetOrder(1)
	dbSeek(::aDados[1]:cFil+::aDados[1]:cPedido)
	
	If lLibPed
		//³Chama evento de liberacao de regras com o SC5 posicionado               ³	
		Begin Transaction
			MaAvalSC5("SC5",9)
		End Transaction
	EndIf


	RestArea(aAreaSC6)
    RestArea(aAreaSC5)
	RestArea(aArea)

Return


/*/{Protheus.doc} prepDoc_execFatAut
metodo prepara array para gerar documento saida
@author Victor S Henrique - Geeker Company
@since 15/03/2023
@version 1.0
@type function
/*/
Method prepDoc_execFatAut() Class execFatAut
local aDadosLib := {}
local cAliasLib := GetNextAlias()
	/*
        dbSelectArea("SC9")
		SC9->(dbSetOrder(12)) 

		If SC9->(DbSeek(::aDados[1]:cFil+::aDados[1]:cPedido+::aDados[1]:cEmbarque))

	*/

			iif(Select(cAliasLib)>0,(cAliasLib)->(DbCloseArea()),Nil)

			cQuery :=		 "				   										   "
			//cQuery += CRLF + " SELECT R_E_C_N_O_ AS REC                                "
			cQuery += CRLF + " SELECT C9_NFISCAL, C9_XEMBARQ, C9_PEDIDO	,C9_PRODUTO,C9_LOCAL,C9_ITEM, C9_PRCVEN,C9_QTDLIB,C9_SEQUEN, R_E_C_N_O_ AS REC			   "
			cQuery += CRLF + " FROM "         + RetSqlName("SC9") +" SC9               "
			cQuery += CRLF + " WHERE C9_PEDIDO  = '"+ ::aDados[1]:cPedido +"'          "
			//cQuery += CRLF + " AND   C9_ITEM    = '" + ::aDados[1]:cItem +"'         "
			cQuery += CRLF + " AND   C9_CLIENTE    = '" + ::aDados[1]:cCliente +"'     "
			cQuery += CRLF + " AND   C9_LOJA       = '" + ::aDados[1]:cLoja    +"'     "
			cQuery += CRLF + " AND   C9_FILIAL  = '" + xFilial("SC9")+"'               "
			cQuery += CRLF + " AND   C9_NFISCAL  = ''                                  "
			cQuery += CRLF + " AND   C9_XEMBARQ  = '"+::aDados[1]:cEmbarque+"'         "
			cQuery += CRLF + " AND   SC9.D_E_L_E_T_=''                                 "
			cQuery += CRLF + " ORDER BY C9_ITEM 		                               "

			TcQuery cQuery New Alias (cAliasLib)

		if !empty((cAliasLib)->REC)

			//dbSelectArea("SC9")
			//SC9->(DbGoTo((cAliasLib)->REC))

            
            //While  SC9->(!Eof()) .AND. Alltrim(SC9->C9_NFISCAL) = '' .And. (SC9->C9_XEMBARQ=::aDados[1]:cEmbarque .And. SC9->C9_PEDIDO=::aDados[1]:cPedido)
			While  (cAliasLib)->(!Eof()) 
			
			SE4->(DbSeek(xFilial("SE4")+SC5->C5_CONDPAG))
            SB1->(DbSeek(xFilial("SB1")+(cAliasLib)->C9_PRODUTO))
            SB2->(DbSeek(xFilial("SB2")+(cAliasLib)->C9_PRODUTO+(cAliasLib)->C9_LOCAL))
            SF4->(DbSeek(xFilial("SF4")+SC6->C6_TES))
			SC6->(DbSeek(xFilial("SC6")+(cAliasLib)->C9_PEDIDO+(cAliasLib)->C9_ITEM+(cAliasLib)->C9_PRODUTO))

						aAdd(aDadosLib,{;
							(cAliasLib)->C9_PEDIDO,;
							(cAliasLib)->C9_ITEM,;
							(cAliasLib)->C9_SEQUEN,;
							(cAliasLib)->C9_QTDLIB,;
							(cAliasLib)->C9_PRCVEN,;
							(cAliasLib)->C9_PRODUTO,;
							.F.,;
							SC9->((cAliasLib)->REC),;
							SC5->(RECNO()),;
							SC6->(RECNO()),;
							SE4->(RECNO()),;
							SB1->(RECNO()),;
							SB2->(RECNO()),;
							SF4->(RECNO());
							})

                    (cAliasLib)->(DbSkip())
            Enddo

        endif

		::gerNFByLib_execFatAut(aDadosLib)
        

Return

/*/{Protheus.doc} validQtdFat_execFatAut
preparar documento saida
@author David de Oliveira - Geeker Company
@since 28/09/2017 
@version 1.0
/*/
method validQtdFat_execFatAut(aDadosLib,cNFSaida) class execFatAut
local nx
local cNetDir := "\LogPV\"
local oMail	    	:= 	SendMail():newSendMail()
local aAttach		:= {}
local cAnexo		:= ""
default cAneMail 	:= ""


		for nx := 1 to len(aDadosLib)

			if aDadoslib[nx][4] != ::aDados[nx]:nPesoTot


				::cLog := " Divergencia entre quantidade pesada: "+alltrim(str(self:aDados[1]:nPesoTot))+" x quantidade liberada para faturamento: "+ alltrim(str(aDadoslib[nx][4]))+CRLF
				::cLog += "NF: "+cNFSaida 				+CRLF
				::cLog += "Agendamento: "+Z99->Z99_COD	+CRLF
				::cLog += "Pedido: "+Z99->Z99_PEDIDO	+CRLF
				::cLog += "Produto: "+aDadoslib[nx][6]	+CRLF
				
				cFile := U_FwLogFatAut(::cLog,"EcoFaturamento")
				
				if( !Empty(cFile))
					Makedir("C:\TEMP")
					CpyS2T( cNetDir+cFile , "C:\TEMP" )
				endIf

				ConOut("["+DTOC(MSDATE())+"]["+Time()+"] u_EcoLogFatAut --> Log de processamento gerado na Pasta ["+cNetDir+"] ")

				cAnexo:= cNetDir+cFile

			endif	

		next nx

			
			If !Empty(cAnexo)

				aAttach := separa(cAnexo, ",")
				oMail:send('david@gkcmp.com.br;marcelo.garcia@totvs.com.br;rodrigo.calis@ecoprimos.com.br', 'Log - EcoPrimos', 'Segue anexo log gerado após faturamento.',aAttach)

				::lFat := .F.

			Endif
       	
return

/*/{Protheus.doc} gerNFByLib_execFatAut
preparar documento saida
@author David de Oliveira - Geeker Company
@since 28/09/2017 
@version 1.0
/*/
method gerNFByLib_execFatAut(aDadosLib) class execFatAut
	local cNFSaida		:= ""
	local nx		
	local cAliasSD2		:= GetNextAlias()
	Local cUpd			:= ""
	Local cRet			:= ""
	
	private _cNotaGer 	:= ""
	private cMsgErro  	:= ""
	
	default cSerie    	:= SuperGetMV("MV_XSEREMB", .T., "002") 

		if(Empty(aDadosLib))
			::cErro += "Dados vazios"
		else
			
			::validQtdFat_execFatAut(aDadosLib,cNFSaida)

			if ::lFat 
			
				//Gera documento de saida			
				cNFSaida := MaPvlNfs(aDadosLib, cSerie, .F. , .F. , .F. , .F. , .F., 0, 0, .F., .F.)	

			else

					::cErro += "Não foi possível gerar a Nota Fiscal, divergencias entre quantidades pesada x liberada para faturamento.

					Aviso(FunDesc(), ::cErro, {"OK"}, 3, "ExecFatAut  ")

			endif

			if(Empty(cNFSaida))						
				
				::cErro += "Não foi possível gerar a Nota fiscal numero " + _cNotaGer + CHR(10) + CHR(13)
			
			Else

				::validQtdFat_execFatAut(aDadosLib,cNFSaida)

				for nx := 1 to len(::aDocSD3)

					iif(Select(cAliasSD2)>0,(cAliasSD2)->(DbCloseArea()),Nil)

						cQuery :=		 "				   										   "
						cQuery += CRLF + " SELECT R_E_C_N_O_ as RECNO , D2_COD                     "
						cQuery += CRLF + " FROM "         + RetSqlName("SD2") +" SD2               "
						cQuery += CRLF + " WHERE D2_DOC    = '"+ cNFSaida +"'        			   "
						cQuery += CRLF + " AND   D2_SERIE  = '" +cSerie   +"'               	   "
						cQuery += CRLF + " AND   D2_COD  = '" +::aDocSD3[nx][2]  +"'           	   "
						cQuery += CRLF + " AND   D2_FILIAL = '" + xFilial("SD2")+"'                "
						cQuery += CRLF + " AND   SD2.D_E_L_E_T_=''                                 "

						TcQuery cQuery New Alias (cAliasSD2)

						if !empty((cAliasSD2)->RECNO)

							dbSelectArea("SD2")
							SD2->(DbGoTo((cAliasSD2)->RECNO))

							RecLock("SD2",.F.)

								SD2->D2_XDOCSD3 := ::aDocSD3[nx][1]

							SD2->(MsUnlock())


							    cUpd := " UPDATE "+ RetSqlName("SD3") +"  SET D3_OBSERVA = '"+cSerie+cNFSaida+"' WHERE D3_DOC='"+::aDocSD3[nx][1]+"'   "
								cUpd += " AND D_E_L_E_T_='' "
        
                				cRet:= TcSqlExec(cUpd)

						endif
							
				next nx				
				
			endIf				
			
		endIf

return ::cErro


/*/{Protheus.doc} atuSC6_execFatAut
atualiza quantidade na SC6
@author David de Oliveira - Geeker Company
@since 21/03/2023 
@version 1.0
/*/
method atuSC6_execFatAut() class execFatAut
Local aArea     := GetArea()
Local aHeader := {}
Local aItens  := {}
Local aLines  := {}
Local nQtdEnt := 0
Local lAlter	:= .F.
local nx


					DbSelectArea("SC6")
					DbSetOrder(1)		

			if  SC6->(DBSeek(xFilial("SC6")+Z99->Z99_PEDIDO))

				While SC6->(!Eof()) .And. SC6->C6_NUM = Z99->Z99_PEDIDO

					
					if !empty(self:adados[1])

							for nx:=1 to len(::aDados)
							
									If ::aDados[nx]:cProduto = SC6->C6_PRODUTO .And. alltrim(::aDados[nx]:cItem) == alltrim(SC6->C6_ITEM)
										
										/*
										nQtdEnt := SC6->C6_QTDENT

										nQtdLib := SC6->C6_XQTDEMB

										nQtdDif := nQtdLib - nQtdEnt

										nQtdFat := (::aDados[nx]:nPesoTot + nQtdEnt)
										*/										

										nQtdEnt := SC6->C6_QTDENT

									 	nQtdFat := (::aDados[nx]:nPesoTot + nQtdEnt)
										//if ::aDados[nx]:nPesoTot > nQtdDif

										if nQtdFat > SC6->C6_QTDVEN

												if !lAlter
												
														lAlter := .T.

												endif
												
											endif

										//if ::aDados[nx]:nPesoTot > nQtdDif
										  if nQtdFat > SC6->C6_QTDVEN
											aLines :={}

													// DADOS DOS ITENS - Alretando quantidade na SC6
													aadd(aLines,{"C6_FILIAL" , SC6->C6_FILIAL     , Nil })
													aadd(aLines,{"C6_ITEM",alltrim(::aDados[nx]:cItem),Nil})
													aadd(aLines,{"C6_PRODUTO",::aDados[nx]:cProduto,Nil})
													aadd(aLines,{"C6_QTDVEN",nQtdFat,Nil})
													aadd(aLines,{"C6_PRCVEN",SC6->C6_PRCVEN,Nil})
													aadd(aLines,{"C6_PRUNIT",SC6->C6_PRUNIT,Nil})
													aadd(aLines,{"C6_XQTDEMB",SC6->C6_XQTDEMB,Nil})
													aadd(aLines,{"C6_TES",SC6->C6_TES,Nil})

													aadd(aItens,aLines)

													aDel(::aDados, nX)
													exit
											
											else
												
													aLines :={}
													// DADOS DOS ITENS - Não precisou alterar as quantidades
													aadd(aLines,{"C6_FILIAL" , SC6->C6_FILIAL     , Nil })
													aadd(aLines,{"C6_ITEM",alltrim(::aDados[nx]:cItem),Nil})
													aadd(aLines,{"C6_PRODUTO",::aDados[nx]:cProduto,Nil})
													aadd(aLines,{"C6_QTDVEN",SC6->C6_QTDVEN,Nil})
													aadd(aLines,{"C6_PRCVEN",SC6->C6_PRCVEN,Nil})
													aadd(aLines,{"C6_PRUNIT",SC6->C6_PRUNIT,Nil})
													aadd(aLines,{"C6_XQTDEMB",SC6->C6_XQTDEMB,Nil})
													aadd(aLines,{"C6_TES",SC6->C6_TES,Nil})
													aadd(aItens,aLines)

													aDel(::aDados, nX)
													exit
											
										endif

									else
												aLines :={}

												// DADOS DOS ITENS - Não precisou alterar as quantidades
												aadd(aLines,{"C6_FILIAL" , SC6->C6_FILIAL     , Nil })
												aadd(aLines,{"C6_ITEM",SC6->C6_ITEM,Nil})
												aadd(aLines,{"C6_PRODUTO",SC6->C6_PRODUTO,Nil})
												aadd(aLines,{"C6_QTDVEN",SC6->C6_QTDVEN,Nil})
												aadd(aLines,{"C6_PRCVEN",SC6->C6_PRCVEN,Nil})
												aadd(aLines,{"C6_PRUNIT",SC6->C6_PRUNIT,Nil})
												aadd(aLines,{"C6_XQTDEMB",SC6->C6_XQTDEMB,Nil})
												aadd(aLines,{"C6_TES",SC6->C6_TES,Nil})

												aadd(aItens,aLines)
												exit
									endif


							next nx	
					else
								aLines :={}

								// DADOS DOS ITENS - Não precisou alterar as quantidades
								aadd(aLines,{"C6_FILIAL" , SC6->C6_FILIAL     , Nil })
								aadd(aLines,{"C6_ITEM",SC6->C6_ITEM,Nil})
								aadd(aLines,{"C6_PRODUTO",SC6->C6_PRODUTO,Nil})
								aadd(aLines,{"C6_QTDVEN",SC6->C6_QTDVEN,Nil})
								aadd(aLines,{"C6_PRCVEN",SC6->C6_PRCVEN,Nil})
								aadd(aLines,{"C6_PRUNIT",SC6->C6_PRUNIT,Nil})
								aadd(aLines,{"C6_XQTDEMB",SC6->C6_XQTDEMB,Nil})
								aadd(aLines,{"C6_TES",SC6->C6_TES,Nil})

								aadd(aItens,aLines)

					endif

					SC6->(DbSkip())

				EndDo
		
						
			Endif

			// Dados do cabeçalho se houver alteracao na quantidade
			if	len(aItens) > 0 .And. lAlter

						AAdd(aHeader, {"C5_NUM"	   ,SC5->C5_NUM,Nil})
						AAdd(aHeader, {"C5_TIPO"   , SC5->C5_TIPO, NIL})
						AAdd(aHeader, {"C5_CLIENTE", SC5->C5_CLIENTE, NIL})
						AAdd(aHeader, {"C5_LOJACLI", SC5->C5_LOJACLI, NIL})
						AAdd(aHeader, {"C5_LOJAENT", SC5->C5_LOJAENT, NIL})
						AAdd(aHeader, {"C5_CONDPAG", SC5->C5_CONDPAG, NIL})
						AAdd(aHeader, {"C5_TRANSP" , SC5->C5_TRANSP, NIL})
						AAdd(aHeader, {"C5_TPFRETE", SC5->C5_TPFRETE, NIL})


					MsExecAuto({|x, y, z| MATA410(x, y, z)}, aHeader, aItens, 4)

			Endif

::getItens_DadosPesagem()

RestArea(aArea)
return


/*/{Protheus.doc} validPedido_execFatAut
metodo para validar embarque
@author David de Oliveira - Geeker Company
@since 21/03/2023 
@version 1.0
/*/
method validPedido_execFatAut() class execFatAut


	  dbSelectArea("SC5")
      dbSetOrder(1)
      dbSeek(xFilial("SC5")+Z99->Z99_PEDIDO)

		
		if	SC5->C5_XLIBEMB !='S' 

			::cErro += CRLF +  "Pedido bloqueado para faturamento." +CRLF

		endif


return ::cErro

/*/{Protheus.doc} setAfericao_execFatAut
metodo para setar dados da afericao na SC5
@author David de Oliveira - Geeker Company
@since 21/03/2023 
@version 1.0
/*/
method setAfericao_execFatAut() class execFatAut

	  dbSelectArea("SC5")
      dbSetOrder(1)
      dbSeek(xFilial("SC5")+Z99->Z99_PEDIDO)
	  
			DbSelectArea("Z97")
			DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

			if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

				RecLock("SC5",.F.)

					SC5->C5_TRANSP  :=  Z97->Z97_TRANSP
					SC5->C5_VEICULO :=  Z97->Z97_PLACA

				SC5->(MsUnlock())

			endif



return ::cErro


/*/{Protheus.doc} setPbruto_execFatAut
metodo para setar peeso bruto/liquido na SC5
@author David de Oliveira - Geeker Company
@since 21/03/2023 
@version 1.0
/*/
method setPbruto_execFatAut() class execFatAut
local nx

		for nx:=1 to len(::aDados)

			::nVolume1	+= ::aDados[nx]:nFardo
			::nVolume2	+= ::aDados[nx]:nBag

			::nPliq		+= ::aDados[nx]:nPesoTot

			::nDesKG 	+= ::aDados[nx]:nDesKG

		next nx

			
		::nPbruto   := ::nPliq + ::nDesKG 

			if ::nVolume1 >0

				::cEspecie1 := 'FARDO'
			end

			
			if ::nVolume2 >0

				::cEspecie2 := 'BAG'
			end

			dbSelectArea("SC5")
			dbSetOrder(1)
			dbSeek(xFilial("SC5")+Z99->Z99_PEDIDO)

			
				RecLock("SC5",.F.)

					SC5->C5_PESOL  :=  ::nPliq	
					SC5->C5_PBRUTO :=  ::nPbruto
					SC5->C5_VOLUME1	:= iif(::nVolume1 = 0, ::nVolume2,::nVolume1)
					SC5->C5_VOLUME2	:= iif(::nVolume1 = 0, 0,::nVolume2)
					SC5->C5_ESPECI1 := iif(empty(::cEspecie1),::cEspecie2,::cEspecie1)
					SC5->C5_ESPECI2 := iif(empty(::cEspecie1),"",::cEspecie2)

				SC5->(MsUnlock())


return ::cErro

/*/{Protheus.doc} validEmbarque_execFatAut
metodo para validar embarque
@author David de Oliveira - Geeker Company
@since 21/03/2023 
@version 1.0
/*/
method validEmbarque_execFatAut() class execFatAut


	    DbSelectArea("Z97")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

        if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

			if empty(Z97->Z97_CODMOT)
				::cErro += CRLF + "Motorista não informado." +CRLF
			endif

			if empty(Z97->Z97_PLACA)
				::cErro += CRLF + "Placa do veículo não informada." +CRLF
			endif

			if empty(Z97->Z97_TRANSP)
				::cErro += CRLF + "Transportadora não informada." +CRLF
			endif
		else

			::cErro += CRLF + "Agendamento sem aferição de entrada." +CRLF

        endif

		if	Z99->Z99_STATUS = 'DC' 

			::cErro += CRLF +  "Agendamento com itens pendente de Carregamento ." +CRLF

		endif

		if	Z99->Z99_STATUS = 'DP' 

			::cErro += CRLF +  "Agendamento com pesagem pendentes ou não finalizadas." +CRLF

		endif

		if	alltrim(Z99->Z99_STATUS) $ 'F/NP' 

			::cErro += CRLF +  "Agendamento faturado." +CRLF

		endif


return ::cErro


/*/{Protheus.doc} validCapacidade_ExecPesagem
metodo para validar capacidade maxima

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method validCapacidade_ExecPesagem() class execFatAut
local nPesoTot := 0
local oExecPesagem := nil 
	
		oExecPesagem  := ExecPesagem():new_ExecPesagem()

		oExecPesagem:seqPesagem_ExecPesagem()

		nPesoTot:= oExecPesagem:nUltPes

        DbSelectArea("DA3")
        DbSetOrder(1)
        DA3->(DbSeek(xFilial("DA3")+Z99->Z99_PLACA))

        ::nCapaciMax := DA3->DA3_CAPACM

 

        if nPesoTot > ::nCapaciMax

                ::lCapacidade := .T.

        endif

	if ::lCapacidade

		if MsgYesNo("Pesagem ultrapassou a capacidade máxima, deseja continuar?")

				RecLock("Z99",.F.)

					Z99->Z99_CAPMAX := 'S'

				Z99->(MsUnlock())				
        else
                ::cErro := "Faturamento não concluído."
        endif
		
	endif

return

