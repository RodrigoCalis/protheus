#include 'protheus.ch'
#include 'topconn.ch'

/*/{Protheus.doc} ExecAfericao
gravar afericao
@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
class ExecAfericao

	data cError	
    data cEmbarque
    data cTransp		
    data cPlaca		
    data cMotorista   
    data nTara  
    data S_CARREG  
    data cCodCac
    data cTipoPesagem
    data cAliasZ97

    data oAtuStatus

	method new_ExecAfericao() constructor

    method grvDados_ExecAfericao()
    method vldAfericao_ExecAfericao()
    method manregis_ExecAfericao()
    method Status_ExecAfericao()
    method ValidCac_TAfericao()
    method ValidQtdCac_TAfericao()
    method ValidCampos_TAfericao()
    method ValidNumCac_TAfericao()
    method AfericaoAutomatica_ExecAfericao()
    method qryZ96() 
    method qryZ97()

endclass

/*/{Protheus.doc} new_ExecAfericao
Metodo construtor
@author David de Oliveira - Geeker Company
@since 01/02/2023 
@version 1.0
/*/
method new_ExecAfericao() class ExecAfericao

        ::cError        := ""

        ::S_CARREG	:= 'DC' //Disp.Carregamento
    
        ::cAliasZ97 := GetNextAlias()

return

/*/{Protheus.doc} manregis_ExecAfericao
executa metodos para gravar registros da aferição

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method manregis_ExecAfericao() class ExecAfericao
	
	if( Empty( ::cError ) )
		::vldAfericao_ExecAfericao()
	endIf

	if( Empty( ::cError ) )
		::grvDados_ExecAfericao()
	endIf

    if( Empty( ::cError ) )
		::Status_ExecAfericao()
	endIf

    
	if empty(::cError)

		MSGINFO(" incluído com sucesso!" , "Aferição concluída")
    else

        Aviso("Eco Primos - Operação inválida", ::cError, {"OK"}, 3, FunDesc())

	endif

   	
return

/*/{Protheus.doc} vldAfericao_ExecAfericao
Metodo para validar afericao

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method vldAfericao_ExecAfericao() class ExecAfericao

    if( Empty(::cError) )

        ::ValidCampos_TAfericao()

    endif

    if Z99->Z99_TPTRANSP = '1'

        if( Empty(::cError) )

            ::ValidCac_TAfericao()

        endif

        if( Empty(::cError) )

            ::ValidNumCac_TAfericao()

        endif
        
    endif

return

/*/{Protheus.doc} vldAfericao_ExecAfericao
metodo valida se cacamba é obrigatorio

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ValidCac_TAfericao() class ExecAfericao


    If Z99->Z99_QTDCAC > 0 .And. empty(::cCodCac) .AND. Z99->Z99_TPTRANSP = '1'

        ::cError += "Favor informar o número da caçamba"

    endif


return ::cError

/*/{Protheus.doc} ValidNumCac_TAfericao
metodo valida se cacamba é obrigatorio

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ValidNumCac_TAfericao() class ExecAfericao

        DbSelectArea("Z95")
        DbSetOrder(1)

        if !Z95->(DbSeek(xFilial("Z95")+::cCodCac))
        
            ::cError += "Numero da caçamba inválido"

        endif


return ::cError

/*/{Protheus.doc} vldAfericao_ExecAfericao
metodo valida quantidade de cacamba x afericoes

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ValidQtdCac_TAfericao() class ExecAfericao

        DbSelectArea("Z97")
        DbSetOrder(1)//Z97_FILIAL+Z97_COD+Z97_NUMCAC   

        if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

           While Z97->(!Eof()) .And. Z97->Z97_COD=Z99->Z99_COD


                nTotal++
                nTara := Z97->Z97_TARA

            Z97->(DbSkip())

           enddo


            if nTotal >= Z99->Z99_QTDCAC .AND. Z99->Z99_TPTRANSP = '1' .And. nTara > 0

              ::cError :=  "Não há aferições pendentes"

            endif

        endif

return ::cError

/*/{Protheus.doc} ValidCampos_TAfericao
metodo valida quantidade de cacamba x afericoes

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method ValidCampos_TAfericao() class ExecAfericao

        if empty(::cError) .AND. Z99->Z99_TPTRANSP != '1'

                DbSelectArea("SA4")
                DbSetOrder(1)

                If !SA4->(DbSeek(xFilial("SA4")+::cTransp))

                    ::cError += "Transportadora inválida " +CRLF

                endif

                DbSelectArea("DA4")
                DbSetOrder(1)

                If !DA4->(DbSeek(xFilial("DA4")+::cMotorista))

                    ::cError += "Código do motorista inválido " +CRLF

                endif

                DbSelectArea("DA3")
                DbSetOrder(1)

                If !DA3->(DbSeek(xFilial("DA3")+::cPlaca))

                    ::cError += "Veículo inválido " +CRLF

                endif
        endif

        if empty(::cError)
        
                if valtype(::nTara) = 'C'

                        If val(::nTara) = 0

                            ::cError += "Tara não aferida " +CRLF

                        endif
                else

                        If ::nTara = 0

                            ::cError += "Tara não aferida " +CRLF

                        endif

                endif
        
        endif

return ::cError

/*/{Protheus.doc} grvDados_ExecAfericao
metodo para alterar o registro no banco

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method grvDados_ExecAfericao() class ExecAfericao

            if Z99->Z99_TPTRANSP == '1'

                Reclock("Z97",.T.)

                    Z97->Z97_FILIAL     := Z99->Z99_FILIAL
                    Z97->Z97_COD        := Z99->Z99_COD
                    Z97->Z97_TRANSP     := ::cTransp
                    Z97->Z97_DESCTR     := Posicione("SA4",1,xFilial("SA4")+::cTransp,"A4_NREDUZ")
                    Z97->Z97_CODMOT     := ::cMotorista
                    Z97->Z97_NOMMOT     := ALLTRIM(POSICIONE("DA4",1,xFilial("DA4")+::cMotorista,'DA4_NREDUZ'))
                    Z97->Z97_PLACA      := ::cPlaca
                    Z97->Z97_DECPLA     := ALLTRIM(POSICIONE("DA3",1,xFilial("DA3")+::cPlaca,'DA3_PLACA'))
                    Z97->Z97_TARA       := iif(valtype(::nTara)='N',::nTara,VAL(::nTara))
                    Z97->Z97_NUMCAC     := ::cCodCac
                    Z97->Z97_DATA       := Date()
                    Z97->Z97_HORA       := Time()
                    Z97->Z97_USRAFE	    := alltrim(UsrRetName(RetCodUsr()))
                    Z97->Z97_TPPES      := ::cTipoPesagem

                Z97->(MsUnlock())

            else
                    if Z97->(DbSeek(xFilial("Z97")+Z99->Z99_COD))

                        Reclock("Z97",.F.)

                            Z97->Z97_FILIAL     := Z99->Z99_FILIAL
                            Z97->Z97_COD        := Z99->Z99_COD
                            Z97->Z97_TRANSP     := ::cTransp
                            Z97->Z97_DESCTR     := Posicione("SA4",1,xFilial("SA4")+::cTransp,"A4_NREDUZ")
                            Z97->Z97_CODMOT     := ::cMotorista
                            Z97->Z97_NOMMOT     := ALLTRIM(POSICIONE("DA4",1,xFilial("DA4")+::cMotorista,'DA4_NREDUZ'))
                            Z97->Z97_PLACA      := ::cPlaca
                            Z97->Z97_DECPLA     := ALLTRIM(POSICIONE("DA3",1,xFilial("DA3")+::cPlaca,'DA3_PLACA'))
                            Z97->Z97_TARA       := iif(valtype(::nTara)='N',::nTara,VAL(::nTara))
                            Z97->Z97_NUMCAC     := ::cCodCac
                            Z97->Z97_DATA       := Date()
                            Z97->Z97_HORA       := Time()
                            Z97->Z97_USRAFE	    := alltrim(UsrRetName(RetCodUsr()))
                            Z97->Z97_TPPES      := ::cTipoPesagem


                        Z97->(MsUnlock())

                    else

                        Reclock("Z97",.T.)

                            Z97->Z97_FILIAL     := Z99->Z99_FILIAL
                            Z97->Z97_COD        := Z99->Z99_COD
                            Z97->Z97_TRANSP     := ::cTransp
                            Z97->Z97_DESCTR     := Posicione("SA4",1,xFilial("SA4")+::cTransp,"A4_NREDUZ")
                            Z97->Z97_CODMOT     := ::cMotorista
                            Z97->Z97_NOMMOT     := ALLTRIM(POSICIONE("DA4",1,xFilial("DA4")+::cMotorista,'DA4_NREDUZ'))
                            Z97->Z97_PLACA      := ::cPlaca
                            Z97->Z97_DECPLA     := ALLTRIM(POSICIONE("DA3",1,xFilial("DA3")+::cPlaca,'DA3_PLACA'))
                            Z97->Z97_TARA       := iif(valtype(::nTara)='N',::nTara,VAL(::nTara))
                            Z97->Z97_NUMCAC     := ::cCodCac
                            Z97->Z97_DATA       := Date()
                            Z97->Z97_HORA       := Time()
                            Z97->Z97_USRAFE	    := alltrim(UsrRetName(RetCodUsr()))
                            Z97->Z97_TPPES      := ::cTipoPesagem

                    Z97->(MsUnlock())

                    endif

            endif

            if !empty(::cPlaca)
            
                DbSelectArea("Z99") 
                DbSetOrder(1)

                if Z99->(DbSeek(xFilial("Z99")+Z99->Z99_COD))
                    
                    Reclock("Z99",.F.)

                    Z99->Z99_PLACA := ALLTRIM(POSICIONE("DA3",1,xFilial("DA3")+::cPlaca,'DA3_PLACA'))

                    Z99->(MsUnlock())

                endif

            endif

return

/*/{Protheus.doc} Status_ExecAfericao
Metodo atualizar status do agendamento

@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method Status_ExecAfericao() class ExecAfericao

        ::oAtuStatus  := AtuStatus():new_AtuStatus()

        ::oAtuStatus:execStatus_AtuStatus(::cEmbarque,::S_CARREG)
        
return


/*/{Protheus.doc} AfericaoAutomatica_ExecAfericao()
Metodo inclui nova afericao, apos finalizacao pesagem


@author David de Oliveira - Geeker Company
@since 01/02/2023
@version 1.0
/*/
method AfericaoAutomatica_ExecAfericao() class ExecAfericao
::qryZ97()

                Reclock("Z97",.T.)

                Z97->Z97_FILIAL     := (::cAliasZ97)->Z97_FILIAL 
                Z97->Z97_COD        := (::cAliasZ97)->Z97_COD
                Z97->Z97_TRANSP     := (::cAliasZ97)->Z97_TRANSP 
                Z97->Z97_DESCTR     := (::cAliasZ97)->Z97_DESCTR
                Z97->Z97_CODMOT     := (::cAliasZ97)->Z97_CODMOT
                Z97->Z97_NOMMOT     := (::cAliasZ97)->Z97_NOMMOT
                Z97->Z97_PLACA      := (::cAliasZ97)->Z97_PLACA 
                Z97->Z97_DECPLA     := (::cAliasZ97)->Z97_DECPLA 
                Z97->Z97_TARA       := ::qryZ96()
                Z97->Z97_DATA       := Date()
                Z97->Z97_HORA       := Time()
                Z97->Z97_USRAFE	    := alltrim(UsrRetName(RetCodUsr()))
                Z97->Z97_TPPES      := 'A' 

                Z97->(MsUnlock())
return

/*/{Protheus.doc} qryZ96
Funcao calcula peso total
@author David de Oliveira  - Geeker Company
@since 01/02/2023
@version 1.0
/*/

method qryZ96() class ExecAfericao
Local cAliasZ96 := GetNextAlias()
Local cQuery    := " "
Local nPeso     := 0

			cQuery :=        "													 						"
			cQuery += CRLF + " SELECT TOP 1 Z96_PESO                                        	        "
			cQuery += CRLF + " FROM "+ RetSqlName("Z96") +"	Z96 				 						"
			cQuery += CRLF + " WHERE											 						"
			cQuery += CRLF + "         Z96.Z96_COD ='"+Z99->Z99_COD+"'							 		"
            cQuery += CRLF + " AND Z96.D_E_L_E_T_  = ''       	                 						"
            cQuery += CRLF + " ORDER BY Z96_SEQPES DESC         	                 					"

			TcQuery cQuery New Alias (cAliasZ96)

            nPeso:= (cAliasZ96)->Z96_PESO

return nPeso

Method qryZ97() Class ExecAfericao
Local cQuery    := " "

			cQuery :=        "													 						        "
			cQuery += CRLF + " SELECT *                                                                         "
			cQuery += CRLF + " FROM "+ RetSqlName("Z97") +"	Z97 				 						        "
			cQuery += CRLF + " WHERE											 						        "
			cQuery += CRLF + " Z97.Z97_COD='"+Z99->Z99_COD+"'							 				        "
			cQuery += CRLF + " AND Z97.D_E_L_E_T_ = ''       	                 						        "

			TcQuery cQuery New Alias (::cAliasZ97)

return 

