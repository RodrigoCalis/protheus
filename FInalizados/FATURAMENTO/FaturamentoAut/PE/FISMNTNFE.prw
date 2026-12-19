#include "totvs.ch"

#define POS_ID_NOTA 1
#define POS_SERIE   1
#define POS_NOTA    1

/*/{Protheus.doc} FISMNTNFE
Ponto de entrada localizado na função WsNFeMnt. 
Por meio deste ponto é possível obter as informações 
que serão apresentadas no monitor faixa. 
@type  Function
@author Raphael Koury Giusti
@since 06/09/2021
/*/
user function FISMNTNFE()
local cNota      := ""
local cSerie     := ""
local aParam     := ParamIXB
local aNota      := {}
local nx
    
    if FWIsInCallStack('SPEDNFE')

        /*
        if(aParam[2][1][9] == "100")

            aNota  := strtokarr(aParam[POS_ID_NOTA]," ")
            cSerie := aNota[1]
            cNota  := aNota[2]
            
            U_AtuEmbNFe(cNota,cSerie)

        endif
        */
        
            for nx:=1 to len(aParam[2])

                if aParam[2][nx][9] == "100"


                    aNota  := strtokarr(aParam[POS_ID_NOTA]," ")
                    cSerie := aNota[1]
                    cNota  := aNota[2]
                    
                    U_AtuEmbNFe(cNota,cSerie)


                endif

            next nx
            
        endif


return 
