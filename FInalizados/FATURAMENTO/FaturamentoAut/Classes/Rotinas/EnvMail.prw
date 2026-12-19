#include "protheus.ch"
#include "ap5mail.ch"
#include "tbiconn.ch"

/**
 * Classe		:	EnvMail
 * Data			:	12/10/2018
 * Descricao	:	Classe p/ara Envio de Email
 */    
 
user function _EnvMail(); return
class EnvMail
	
	data cServer						// Servidor de Email SMTP
	data cAccount	    				// Conta de Usuario
	data cPassword						// Senha de Usuario
	data cError							// Mensagem de Erro
	data cFrom							// Remetente do Email
	data lAuthenticate					// Indica se o Servidor requer Autenticação
	data nPort				 			// Porta 
	data lConnected						// Indica se o Objeto esta conectado ao Servidor de Email
	data lTls				
	data oMail							// Objeto do TMailManager
	
	method getServer()						// Coleta o Servidor de Email
	method setServer()						// Define o Servidor de Email
	method getAccount()						// Coleta a Conta de Usuario
	method setAccount()						// Define a Conta de Usuario
	method getPassword()					// Coleta a Senha de Usuario
	method setPassword()					// Define a Senha de Usuario
	method getError()						// Coleta a Mensagem de Erro
	method setError()						// Define a Mensagem de Erro
	method getFrom()						// Coleta o Remetente do Email
	method getPort()						//
	method getTls()
	method setFrom()						// Define o Remetente do Email
	method isAuthenticate()                 // Indica se o Servidor requer Autenticação
	method setAuthenticate()			    // Define se o Servidor requer Autenticação 
	method isConnected()	                // Indica se o Objeto esta conectado ao Servidor de Email
	method setConnected()				    // Define se o Objeto esta conectado ao Servidor de Email
	method setPort()						// 
	method setTls()							//

	
	method newEnvMail()	constructor		// Construtor
	method connect()						// Conecta ao Servidor SMTP
	method send()							// Envia o Email
	method disconnect()						// Desconecta do Servidor SMTP			
	
endClass

/**
 * Metodo		:	getServer                                             
 * Data			:	27/05/11
 * Descricao	:	Coleta o Servidor
 */
method getServer() class EnvMail
return ::cServer

/**
 * Metodo		:	setServer
 * Data			:	27/05/11
 * Descricao	:	Define o Servidor
 */
method setServer(cServer) class EnvMail
	::cServer := cServer
return 

/**
 * Metodo		:	getAccount
 * Data			:	27/05/11
 * Descricao	:	Coleta a Conta de Usuario
 */
method getAccount() class EnvMail
return ::cAccount

/**
 * Metodo		:	setAccount
 * Data			:	27/05/11
 * Descricao	:	Define a Conta de Usuario
 */
method setAccount(cAccount) class EnvMail
	::cAccount := cAccount
return 

/**
 * Metodo		:	getPassword
 * Data			:	27/05/11
 * Descricao	:	Coleta a Senha de Usuario
 */
method getPassword() class EnvMail
return ::cPassword

/**
 * Metodo		:	setPassword
 * Data			:	27/05/11
 * Descricao	:	Define a Senha de Usuario
 */
method setPassword(cPassword) class EnvMail
	::cPassword := cPassword
return      

/**
 * Metodo		:	getError
 * Data			:	27/05/11
 * Descricao	:	Coleta a Mensagem de Erro
 */
method getError() class EnvMail
return ::cError

/**
 * Metodo		:	setError
 * Data			:	27/05/11
 * Descricao	:	Define a Mensagem de Erro
 */
method setError(cError) class EnvMail
	::cError := cError
return

/**
 * Metodo		:	getFrom
 * Data			:	27/05/11
 * Descricao	:	Coleta o Remetente do Email
 */
method getFrom() class EnvMail
return ::cFrom

/**
 * Metodo		:	setFrom
 * Data			:	27/05/11
 * Descricao	:	Define o Remetente do Email
 */
method setFrom(cFrom) class EnvMail
	::cFrom := cFrom
return
                        
/**
 * Metodo		:	isAuthenticate
 * Data			:	27/05/11
 * Descricao	:	Indica se o Servidor requer Autenticação
 */
method isAuthenticate() class EnvMail
return ::lAuthenticate

/**
 * Metodo		:	setAuthenticate
 * Data			:	27/05/11
 * Descricao	:	Define se o Servidor requer Autenticação
 */
method setAuthenticate(lAuthenticate) class EnvMail
	::lAuthenticate := lAuthenticate
return 

/**
 * Metodo		:	isConnected
 * Data			:	27/05/11
 * Descricao	:	Indica se o Objeto esta conectado ao Servidor de Email
 */
method isConnected() class EnvMail
return ::lConnected

/**
 * Metodo		:	setConnected
 * Data			:	27/05/11
 * Descricao	:	Define se o Objeto esta conectado ao Servidor de Email
 */
method setConnected(lConnected) class EnvMail
	::lConnected := lConnected
return


/**
 * Metodo		:	getPort
 * Data			:	27/05/11
 * Descricao	:	Define se o Objeto esta conectado ao Servidor de Email
 */
method getPort() class EnvMail
return ::nPort

/**
 * Metodo		:	setPort
 * Data			:	27/05/11
 * Descricao	:	Define se o Objeto esta conectado ao Servidor de Email
 */
method setTls(lTls) class EnvMail
	::lTls := lTls
return

/**
 * Metodo		:	getPort
 * Data			:	27/05/11
 * Descricao	:	Define se o Objeto esta conectado ao Servidor de Email
 */
method getTls() class EnvMail
return ::lTls

/**
 * Metodo		:	setPort
 * Data			:	27/05/11
 * Descricao	:	Define se o Objeto esta conectado ao Servidor de Email
 */
method setPort(nPort) class EnvMail
	::nPort := nPort
return


/**
 * Metodo		:	newEnvMail
 * Data			:	27/05/11
 * Descricao	:	Metodo Construtor
 */
method newEnvMail(cServer, cAccount, cPassword, cFrom, lAuthenticate, nPort,lTls) class EnvMail
	
	default cServer 		:= GetMV("MV_RELSERV")
	default cAccount    	:= SuperGetMV("MV_RELACNT", .T., "sistema@ecoprimos.com.br")
	default cPassword		:= SuperGetMV("MV_RELPSW", .T., "")
	default cFrom			:= SuperGetMV("MV_RELACNT", .T., "")
	default lAuthenticate   := GetMv("MV_RELAUTH",,.F.)//GetMV("MV_RELAUTH")
	default nPort			:= GETMV("MV_PORSMTP")
	default lTls			:= GETMV("MV_RELTLS")//IIF(nPort==587,.T.,.F.)//
	
	::setServer(cServer) 
	::setAccount(cAccount)
	::setPassword(cPassword)
	::setFrom(cFrom)
	::setAuthenticate(lAuthenticate)
	::setConnected(.F.)	
	::setPort(nPort)
	::setTls(lTls)
	::setError("")	
			             		
return

/**
 * Metodo		:	newEnvMail
 * Data			:	27/05/11
 * Descricao	:	Conecta ao Servidor de Email
 */
method connect() class EnvMail
	


	local cServer 	:= ::getServer()
	local cAccount  := ::getAccount()
	local cPassword := ::getPassword()
	Local nPorta	:= ::getPort()
	local lTls		:= ::getTls()

		
	//CONNECT SMTP SERVER cServer ACCOUNT cAccount PASSWORD cPassword RESULT lResultOk
	::oMail := TMailManager():New()
	::oMail:SetUseTLS(lTls)
	::oMail:Init('', cServer, cAccount, cPassword, 0,nPorta)

	nret := ::oMail:SmtpConnect()

	if nret == 0
		::SetConnected(.T.)
	Else
		::SetConnected(.F.)
		::SetError("Erro ao conectar SMTP: " + ::oMail:GetErrorString(nRet) )
	endif
	
	                     	
return ::isConnected()

/**
 * Metodo		:	send
 * Data			:	27/05/11
 * Descricao	:	Envia o Email
 */
method send(cTo, cSubject, cBody, aAttach, cCopia) class EnvMail
	                                                                                 
		
	local cFrom			:= ::getFrom()	
	local nRet			:= 0	
	local nX			:= 0	
	local lSendOk		:= .f.	
	local oMessage
	local xRet	
	local cFile			:= ""
	

	Local cDrive		:= ""
	Local cDiretorio	:= ""
	Local cNome			:= ""
	Local cExtensao		:= ""

	default aAttach	:= {}
	
	if !::isConnected()
		if !::connect()
			return .F.		
		endIf	
	endIf
	
	// Se exigir autenticação
	If ::isAuthenticate()
		nRet := ::oMail:SmtpAuth(::getAccount(), ::getPassword())
	EndIf
	
	If nRet <> 0
		::SetError("Erro ao autenticar: " +  ::oMail:GetErrorString(nRet))
	Else
		oMessage := TMailMessage():New()
		oMessage:Clear()
		oMessage:cFrom    := cFrom
		oMessage:cTo      := cTo
		oMessage:MsgBodyType( "text/html" )

		If !Empty(cCopia)
			oMessage:cCC  := cCopia
 		Endif

		/*If !Empty(cCCo)
			oMessage:cBCC := cCCo
		EndIf                               */
		
		For nX := 1 To Len(aAttach) 
			cFile := aAttach[nX]
			SplitPath ( cFile, cDrive, cDiretorio, cNome, cExtensao)
			If alltrim(lower(cExtensao)) $ "jpg|gif|png|jpeg"
				//oMessage:AddAttHTag( 'Content-ID: &lt;ID_siga.jpg&gt;' )
				oMessage:AddAttHTag( 'Content-ID: &lt;ID_'+cNome+cExtensao+'&gt;' )
			Endif
			xRet := oMessage:AttachFile( cFile )
			if xRet < 0
				cMsg := "Could not attach file " + cFile
				conout( cMsg )
			endif
		Next nX
					
		oMessage:cSubject := '=?iso-8859-1?B?' + Encode64(Alltrim(cSubject)) + '?='
		oMessage:cBody    := cBody
							
		nRet := oMessage:Send( ::oMail )
	
		if nRet <> 0
			conout ("Erro ao enviar e-mail :" +  ::oMail:GetErrorString(nRet))
			::SetError("Erro ao enviar e-mail : " + ::oMail:GetErrorString(nRet) )
		else
			conout ("Email enviado com sucesso")
			lSendOk	:= .T.
		Endif

		oMessage := FreeObj(oMessage)
		
	EndIf
	
	if ::isConnected()
		::disconnect()	
	endIf
			
return lSendOk

/**
 * Metodo		:	disconnect
 * Data			:	27/05/11
 * Descricao	:	Desconecta do Servidor de Email
 */
method disconnect() class EnvMail
	

	local lDisconnectOk := .F.
    
    if ::isConnected()		
	
    	::oMail:SMTPDisconnect()
    	::oMail := FreeObj(::oMail)	
	
	endIf
			
return lDisconnectOk
