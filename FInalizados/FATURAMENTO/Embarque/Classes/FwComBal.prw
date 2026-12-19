#Include "Protheus.ch"
#Include "TopConn.ch"
#Include "TbiConn.ch"
#Include "TbiCode.ch"
#Include "Font.CH"
#Include "Parmtype.ch"
#Include "msserial.ch"
#Include "Fileio.ch"

// Opções do MessageBox
#define MB_OK                       0
#define MB_OKCANCEL                 1
#define MB_YESNO                    4
#define MB_ICONHAND                 16
#define MB_ICONQUESTION             32
#define MB_ICONEXCLAMATION          48
#define MB_ICONASTERISK             64

// Retornos possíveis do MessageBox
#define IDOK			    1
#define IDCANCEL		    2
#define IDYES			    6
#define IDNO			    7

Static HAB_TST := .F.

//Exemplo de Passagem de Parametro "COM9:9600,n,7,1"

/*/{Protheus.doc} FwComBal
Classe de conexão com a Balança
@type class
@version 1.0
@author Geeker Company
@author2 Ademar Fernandes Jr.
@since 20/03/2023
/*/
Class FwComBal

    //-Atributos:
    Data cError     as String
    Data nHdlePorta as Interger
    Data cDevice    as String
    Data nBaudRate  as Interger
    Data cParity    as String
    Data nDataBits  as Interger
    Data nStopBits  as Interger

    Data cPortCom   as String
    Data nHDLBal    as Interger
    Data cPesoBal   as String
    Data nTimeout   as Interger

    Method Read_FwComBal(cDev,nBaud,nPari,nDtBit,NStBit) Constructor
    Method Connect1_FwComBal()  //-COM4:|4800|N|8|2
    Method Connect2_FwComBal()  //-Teste 2
    Method BuscaPeso_FwComBal()

EndClass

/*
*/
Method Read_FwComBal(cDev,nBaud,nPari,nDtBit,NStBit) Class FwComBal
    Default cDev    := "COM4"   //-"COM1:" nao pode ter os ":"
    Default nBaud   := 4800     //-9600
    Default nPari   := 0        //Modificado para Numero
    Default nDtBit  := 8        //-7
    Default nStBit  := 0        //-1

    Self:cError     := ""
    Self:nHdlePorta := .F.

    Self:cDevice   := cDev
    Self:nBaudRate := nBaud
    Self:cParity   := nPari
    Self:nDataBits :=nDtBit
    Self:nStopBits := nStBit

    Self:cPortCom := ""
    Self:nHDLBal  := -1
    Self:cPesoBal := ""
    Self:nTimeout := 100 // 1 segundo

Return

/*
*/
Method Connect1_FwComBal() Class FwComBal
    Local nLoop   := 1  //--0 ***
    Local nVezes  := 5  //

    If !Empty(::cDevice) .And. ::nBaudRate > 0 .And. !Empty(::cParity) .And. ::nDataBits > 0
        //-cBaudRate, cParity, cData, cStop, cTime
        ::cPortCom := Alltrim(cValToChar(::nBaudRate))+","
        ::cPortCom += Alltrim(cValToChar(::cParity))+","
        ::cPortCom += Alltrim(cValToChar(::nDataBits))+","
        ::cPortCom += Alltrim(cValToChar(::nStopBits))
        //::cPortCom += StrZero(::nTimeout,6,0)
        nLoop := 1  //--0 ***
    Else
        nLoop := 999
    Endif

    If HAB_TST
        //Tela de teste de Conexao
        FwTstCom()
    Else
        lCont := .T.
        While nLoop <= nVezes

            IF !Empty(::cPortCom) 
                //-fOpenPort(cPorta, nBaudRate, cParidade, cDataBits, cStopBits, nTimeout)
                // nHdlePorta := fOpenPort( "COM4:", "4800,N,8,2,1000" )   //-4 ***

               // ::nHdlePorta := fOpenPort( ::cDevice, ::cPortCom, 2 )
               ::nHdlePorta := MSOpenPort(0,::cDevice+::cPortCom)//(Porta:Velocidade,Paridade,Bits,Stop)

                If ::nHdlePorta == .F. //.OR. FERROR() <> 0
                    //FClose( ::nHdlePorta )
                    MSClosePort(0,::cDevice+::cPortCom)

                   MSOpenPort(0,::cDevice+::cPortCom)

                    If ::nHdlePorta == .F. //.OR. FERROR() <> 0
                    
                       MSClosePort(0,::cDevice+::cPortCom)

                    Else
                        ::nHdlePorta := lOk
                        Exit
                    endif
                Else
                    Exit
                Endif
            Endif
            nLoop ++
        Enddo
        If ::nHdlePorta == .F.
            ::cError := "Não foi possível conectar a porta especificada."+chr(13)+"Verifique se o cabo da balança está conectado"+chr(13)
            MessageBox(::cError+Self:cDevice+","+Self:cPortCom, "Balanca", MB_ICONQUESTION)
            nLoop := 999
        Endif
    Endif
Return

/*
*/
Method BuscaPeso_FwComBal() Class FwComBal
    Local nLoop   := 1  //--0 ***
    Local nVezes  := 5  //--10 ***

    Local nTempo  := 300 //Milisendos
    Local cBuffer := Space(12)
    Local cPeso   := ""
    Local nHdle   := .F.

    //Inicializa balanÃ§a
    If ::nHdlePorta <> .F.
        //Fecho para nao Dar problema na Abertura da Leitura
        MSClosePort(0,::cDevice+":"+::cPortCom)
        //refaco o cPortCom pois nesse ponto ele nao esta Preenchido
        ::cPortCom := Alltrim(cValToChar(::nBaudRate))+","
        ::cPortCom += Alltrim(cValToChar(::cParity))+","
        ::cPortCom += Alltrim(cValToChar(::nDataBits))+","
        ::cPortCom += Alltrim(cValToChar(::nStopBits))+","
        ::cPortCom += StrZero(::nTimeout,6,0)        
    Endif

    While nLoop <= nVezes .And. Empty(cPeso)
        cPeso   := ""
        cBuffer := Space(12)

        //MsgInfo("Abriu!!!!!" +chr(13)+chr(10)+"Porta "+::cDevice+chr(13)+chr(10)+::cPortCom) 

        //nHdle := fOpenPort( ::cDevice, ::cPortCom, 2 )
        nHdle := MSOpenPort(0,::cDevice+::cPortCom)//(Porta:Velocidade,Paridade,Bits,Stop)

        // Tempo para capturar os dados
        Sleep(nTempo)
        // Capturando os dados
        //FRead(nHdle, @cBuffer, 12)

         MSRead(0,@cBuffer)
        // Fechando porta
        MSClosePort(0,::cDevice+::cPortCom)

        //remocao dos Carteres Especiais
        cBuffer := Strtran(cBuffer,chr(10),"")
        cBuffer := Strtran(cBuffer,chr(13),"")
                
        If 'EL_' $ cBuffer .And. Len(cBuffer) > 9
            cPeso := substr(cBuffer,1,6)
        Else
            cPeso := ""
        Endif

        nLoop ++
    EndDo

    ::cPesoBal := IIf(!Empty(cPeso), cPeso, "")

Return

/*
*/
User Function TelaBalanca(nOpc,cBalanca)
    Local cMsg := IIF(nOpc=1,"-Entrada","-Coleta")

    Private _lLoop := .T.
    Private _nPsMsg := 0.00

    Private oDlgToled
    Private oPsMsg

    DEFINE FONT oFONT8 NAME "Ms Sans Serif" SIZE  0, -40 BOLD
    DEFINE FONT oFONT7 NAME "Ms Sans Serif" SIZE  0, -10 BOLD

    //Deixe Somente o F6
    SetKey( VK_F6, { || KEY_F6() })

    While _lLoop

    _nPsMsg := procBalanca(cBalanca)

        DEFINE MSDIALOG oDlgToled TITLE "Pesagem Balanca"+cMsg FROM Def_C(221),Def_C(351) TO Def_C(298),Def_C(632) PIXEL
        // Cria Componentes Padroes do Sistema
        @ Def_C(002),Def_C(001) Say oPsMsg var _nPsMsg Picture "9,999,999.99 kg" Size Def_C(136),Def_C(020) COLOR CLR_GREEN PIXEL OF oDlgToled FONT oFONT8
        @ Def_C(028),Def_C(001) Say "F6-SAIR" Size Def_C(136),Def_C(006) COLOR CLR_BLACK PIXEL OF oDlgToled FONT oFONT7
        // Cria ExecBlocks dos Componentes Padroes do Sistema
        //  DEFINE TIMER oTimer INTERVAL 200 OF oDlgToled
        ACTIVATE MSDIALOG oDlgToled CENTERED //On INIT (oTimer:Activate(), procBalanca(cBalanca))
        If !_lLoop
            Exit
        Endif
    Enddo
    //Reset do F6
    SetKey( VK_F6, { || Nil  })
    If _nPsMsg < 0.00
        _nPsMsg := 0.00
    Endif
Return(_nPsMsg)

/*
*/
Static Function Def_C(nTam)
    Local nHRes	:=	oMainWnd:nClientWidth	// Resolucao horizontal do monitor

    If nHRes == 640	// Resolucao 640x480 (soh o Ocean e o Classic aceitam 640)
        nTam *= 0.8
    ElseIf (nHRes == 798).Or.(nHRes == 800)	// Resolucao 800x600
        nTam *= 1
    Else	// Resolucao 1024x768 e acima
        nTam *= 1.28
    EndIf

Return Int(nTam)

/*
*/
Static Function KEY_F6()
    _lLoop := !_lLoop
    oDlgToled:End()
Return

/*
*/
Static Function procBalanca(cBalanca)
    Local _nAux := 0
    Local cPeso := ""
    Local cMens := "Deseja Repesar?"
    Local aDat  := {}
    Local cDatPar := FwGetPar() //MV_XCOMBAL := COM1:|9600|n|8|1
    Local oBalanca
    Local nVez := 1

    if empty(cBalanca)

        IF !Empty(cDatPar)
            aDat := Separa(cDatPar,"|",.F.)
        Endif
        If Len(aDat) = 5
            cDev    := Alltrim(aDat[1])
            nBaud   := Val(Alltrim(aDat[2]))
            cPari   := Alltrim(aDat[3])
            nDtBit  := Val(Alltrim(aDat[4]))
            nStBit  := Val(Alltrim(aDat[5]))
        Else
            MessageBox("Conteudo do parametro MV_XCOMBAL invalido."+chr(13)+"Verifique a configuracao junto ao Administrador"+chr(13)+"Exemplo: COM1:|9600|n|8|1 Real: "+cDatPar,"Parametro",MB_ICONQUESTION)
            _nPsMsg := 0.99
            
        //    oPsMsg:Refresh()
            _lLoop := .F.
        Endif
    else
        
        cDatPar := cBalanca

        IF !Empty(cDatPar)
            aDat := Separa(cDatPar,"|",.F.)
        Endif
           
            cDev := Alltrim(aDat[1])
            nBaud   := Val(Alltrim(aDat[2]))
            cPari   := Alltrim(aDat[3])
            nDtBit  := Val(Alltrim(aDat[4]))
            nStBit  := Val(Alltrim(aDat[5]))
    endif

    oBalanca := FwComBal():Read_FwComBal(cDev,nBaud,cPari,nDtBit,nStBit)
    
    oBalanca:Connect1_FwComBal()

    if Empty(oBalanca:cError)

            oBalanca:BuscaPeso_FwComBal()

            If !Empty(oBalanca:cPesoBal)
                cPeso := oBalanca:cPesoBal
                _nAux := 0
                _nAux := Val(SubStr(cPeso,1,6))
                //Fim
                _nPsMsg := Val(StrZero(_nAux,10,2))

            Else
                    _nPsMsg := 0.00
                    _lLoop := !_lLoop
            EndIf
    endif
Return _nPsMsg

/*
*/
Static Function FwGetPar()
    Local cPar  := "MV_XCOMBAL"
    Local aArea := GetArea()
    Local cConteudo := ""
    Local cIdioma	:= Upper( Left( FWRetIdiom(), 2 ) )
    Local aEstrut	:= {}
    Local nTamFilial:= FwCtbTamSXG("033",2)
    Local j := 0
    Local i := 0

    dbSelectArea("SX6")
    dbSetOrder(1)
    If !dbSeek(xFilial()+cPar)
        aEstrut:= { "X6_FIL","X6_VAR","X6_TIPO",;
                    "X6_DESCRIC","X6_DSCSPA","X6_DSCENG",;
                    "X6_DESC1","X6_DSCSPA1","X6_DSCENG1",;
                    "X6_DESC2","X6_DSCSPA2","X6_DSCENG2",;
                    "X6_CONTEUD","X6_CONTSPA","X6_CONTENG","X6_PROPRI" }

        aSX6 := {{ Space(nTamFilial),cPar,"C",;
                    "String de Comunicacao com a Balanca","String de Comunicacao com a Balanca","String de Comunicacao com a Balanca",;
                    "Ex: com1:|9600|n|8|1","Ex: com1:|9600|n|8|1","Ex: com1:|9600|n|8|1",;
                    "","","",;
                    "COM4:|4800|N|8|2","COM4:|4800|N|8|2","COM4:|4800|N|8|2","U" }}

        For i:= 1 To Len(aSX6)
            If !Empty(aSX6[i][2])
                If !MsSeek(aSX6[i,1]+aSX6[i,2])
                    lSX6	:= .T.
                    RecLock("SX6",.T.)
                    For j:=1 To Len(aSX6[i])
                        If !Empty(FieldName(FieldPos(aEstrut[j])))
                            FieldPut(FieldPos(aEstrut[j]),aSX6[i,j])
                        EndIf
                    Next j
                    
                    dbCommit()
                    MsUnLock()
                EndIf
            EndIf
        Next i   
        cConteudo := "COM4:|4800|N|8|2"
    Else    
        Do Case 
            Case cIdioma == "EN"
                cConteudo	:= Trim(X6_CONTENG)
            Case cIdioma == "ES"
                cConteudo	:= Trim(X6_CONTSPA)
            Otherwise
                cConteudo	:= Trim(X6_CONTEUD)
        EndCase
    Endif
    RestArea(aArea)

Return(cConteudo)

/*
*/
Static Function FwCtbTamSXG(cGrupo,nTamPad)
    Local nSize := 0

    DbSelectArea("SXG")
    DbSetOrder(1)
    IF DbSeek(cGrupo)
        nSize := SXG->XG_SIZE
    Else
        nSize := nTamPad
    Endif
Return nSize


//---------------------------------------------------------------//
//-Static function Saturno()
Method Connect2_FwComBal() Class FwComBal
    local oComm     := TComm():New()
    local cPorta    := "COM4" // porta serial
    local nBaudRate := 9600 // taxa de transferência
    local cDataBits := "8" // bits de dados
    local cParidade := "N" // paridade
    local cStopBits := "1" // bits de parada
    local cComando  := ""
    local nTamanhoComando := 0
    local nLidos    := 0
    local cResposta := ""

    // Configuração da porta serial
    oComm:Configure(cPorta, nBaudRate, cDataBits, cParidade, cStopBits)

    // Abrindo a porta serial
    oComm:Open()

    // Enviando comando para a balança
    cComando := "P\r\n" // comando para pegar o peso
    nTamanhoComando := Len(cComando)
    oComm:Send(cComando, nTamanhoComando)

    // Lendo resposta da balança
    cResposta := ""
    nLidos := 0
    While nLidos == 0
        cResposta := oComm:Recv()
        nLidos := Len(cResposta)
    EndDo

    // Fechando a porta serial
    oComm:Close()

// Retornando o peso lido da balança
return SubStr(cResposta, 1, nLidos - 2)

Static Function FwTstCom()
Local oDlg
Local oPorta
Local oBaudRate
Local oParity
Local oData
Local oStop
Local cPorta    := "COM4"
Local cBaudRate := "4800"
Local cParity	 := "NoParity"
Local cData     := "8"
Local cStop     := "OneStopBit"
Local aPorta 	 := { "COM1", "COM2","COM3","COM4","COM5","COM6","COM7","COM8","COM9"}
Local aBaudRate := { "110","19200","300","38400","600","56000","1200","57600","2400","115200","4800","128000","9600","256000","14400" }
Local aParity	 := { "NoParity","OddParity","EvenParity", "MarkParity","SpaceParity" }
Local aData  	 := { "4","5","6","7","8" }
Local aStop		 := { "OneStopBit", "One5StopBits", "TwoStopBits" }
Local oAmbiente
Local nAmbiente := 2
DEFINE MSDIALOG oDlg TITLE "Teste Com Port" FROM 0,0 TO 200,200 PIXEL
@ 010, 010 MSCOMBOBOX oPorta    VAR cPorta    ITEMS aPorta    SIZE 40,09 PIXEL OF oDlg
@ 023, 010 MSCOMBOBOX oBaudRate VAR cBaudRate ITEMS aBaudRate SIZE 40,09 PIXEL OF oDlg
@ 036, 010 MSCOMBOBOX oParity   VAR cParity   ITEMS aParity   SIZE 40,09 PIXEL OF oDlg
@ 049, 010 MSCOMBOBOX oData     VAR cData     ITEMS aData     SIZE 40,09 PIXEL OF oDlg
@ 062, 010 MSCOMBOBOX oStop     VAR cStop     ITEMS aStop     SIZE 40,09 PIXEL OF oDlg
@ 075, 010 RADIO oAmbiente VAR nAmbiente ITEMS "Servidor" , "Cliente" When .F. SIZE 40,10 PIXEL OF oDlg 
@ 010, 070 BUTTON "Abrir" ACTION MyOpen( cPorta, cBaudRate, oParity:nAt-1, aData[oData:nAt], oStop:nAt-1, nAmbiente ) PIXEL OF oDlg
ACTIVATE MSDIALOG oDlg CENTER
Return()

Static Function MyOpen( cPorta, cBaudRate, nParity, cData, nStop, nAmbiente )
Local nHandle
Local cSettings := cBaudRate + "," +;
						 Alltrim(Str(nParity))+","+;
						 cData+","+;
						 Alltrim(Str(nStop))+","+;
						 "00100"
Local cResultado

If "LPT" $ cPorta
   cResultado := cPorta
Else
   cResultado := cPorta+":"+cBaudRate + ","+Subs("NOEMS",nParity+1,1)+','+cData+","
	If nStop == 0
       	cResultado+="1"
	ElseIf nStop ==1
	   cResultado+="1.5"
	ElseIf nStop ==2
       	cResultado+="2"
	EndIf
EndIf

If nAmbiente == 1
	cPorta := "SERVER"+cPorta
Endif
// O parâmetros aSettings dever ter o seguinte formato:
// aSettings := cBaudRate + "," + cParity + "," + cData + "," + cStop
// Onde:
// cBaudRate pode ser qualquer valor das constantes de velocidade
// cParity pode ser qualquer valor das contantes de paridade
// cData pode ser qualquer valor entre 4 e 8
// cStop pode ser qualquer valor das contantes de Stopbits
//OBS: Sempre searados por virgula (,) e sem espaços

//nHandle :=  IIf("LPT" $ cPorta,fopen(cPorta,2),fopenPort(cPorta,cSettings,2))

//SubStr(cBuffer,nPosIni,nPosIni+3)

If nHandle <> -1
	MsgInfo("Abriu!!!!!" +chr(13)+chr(10)+"Porta "+cPorta+chr(13)+chr(10)+cSettings ) 
    fclose(nHandle)
    nLoop := 1 
    nVezes := 10
    nTempo := 300
    cBuffer := Space(12)
    cPeso := ""
    While nLoop <= nVezes .And. Empty(cPeso)
        cBuffer := Space(12)
        // Tempo para capturar os dados
        nHandle :=  IIf("LPT" $ cPorta,fopen(cPorta,2),fopenPort(cPorta,cSettings,2))
        Sleep(nTempo) 
        //Alert("Handle => "+Alltrim(cValtoChar(nHandle)))        
        // Capturando os dados
        FRead(nHandle, @cBuffer, 12)
        // Fechando porta
        fclose(nHandle)
        cBuffer := Strtran(cBuffer,chr(10),"")
        cBuffer := Strtran(cBuffer,chr(13),"")
        Alert("Retorno do cBuffer => "+Alltrim(cBuffer)) 
        If 'EL_' $ cBuffer .And. Val(SubStr(cBuffer,1,6)) > 0
            cPeso := substr(cBuffer,1,6)
        Else
            cPeso := ""
        Endif
        nLoop ++
    EndDo
Else
	MsgStop("Não abriu !!!!!" +chr(13)+chr(10)+chr(13)+chr(10)+cResultado )   
Endif
Return Nil
