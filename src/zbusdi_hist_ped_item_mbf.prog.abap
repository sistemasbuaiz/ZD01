***********************************************************************
* REPORT ZBUSDI_HIST_PED_ITEM_MBF                                     *
***********************************************************************
* MÓDULO     : SD                                                     *
* PROGRAMA   : Gera Histórico de Pedidos e de Pedidos Itens.          *
* TÍTULO     : ZBUSDI_HIST_PED_ITEM                                   *
* TIPO PROG  : Interface de geração de historicos                     *
* SOLICITANTE: Funcionais SD: Sahira/Adilson                          *
* AUTOR(A)   : Harlen Mauro                                           *
* DATA       : 26.05.2009                                             *
* DESCRIÇÃO  : Gera Histórico de Pedidos e de Pedidos Itens           *
***********************************************************************
* Histórico de Alterações:                                            *
***********************************************************************
* DATA                SOLICITANTE         DETALHAMENTO                *
* REQUEST             ABAP                                            *
***********************************************************************
* 26/05/2009        Sahira/Adilson        Início de desenvolvimento   *
* DERK901372        Harlen Mauro                                      *
*                                                                     *
***********************************************************************
* 21/06/2009        Sahira/Adilson        Correção/ajustes no Report  *
* DERK902136        Gerfferson Santos - gerfferson.santos@gmail.com   *
*                   27-9297-0539                                      *
***********************************************************************

REPORT  ZBUSDI_HIST_PED_ITEM_MBF.

INCLUDE ZBUSDI_HIST_DECLARACOES_MBF.
INCLUDE ZBUSDI_HIST_PERFORMS_MBF.

***********************************************************************
INITIALIZATION.
***********************************************************************
  PERFORM CAMINHOS_DEFAULT.

AT SELECTION-SCREEN ON P_FILE.
  PERFORM CAMINHO_HIS_PED CHANGING P_FILE.

AT SELECTION-SCREEN ON P_FILE_2.
  PERFORM CAMINHO_HIS_PED_ITENS CHANGING P_FILE_2.


***********************************************************************
AT SELECTION-SCREEN.
***********************************************************************

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_FILE.
  PERFORM GET_FILE_NAME USING P_FILE .

AT SELECTION-SCREEN ON VALUE-REQUEST FOR P_FILE_2.
  PERFORM GET_FILE_NAME USING P_FILE_2.


***********************************************************************
START-OF-SELECTION.
***********************************************************************
  IF NOT P_SERV IS INITIAL.
    GET TIME.
    V_DATUM = SY-DATUM.
    V_UZEIT = SY-UZEIT.
    CLEAR: T_ZSDT004, T_ZSDT004[], V_ARQ, V_ARQ_ITENS, P_FILE, P_FILE_2.
    SELECT * INTO TABLE T_ZSDT004 FROM ZSDT004
             WHERE INTERFACE EQ 'ACACIA'
               AND TIPO      EQ 'SAIDA'.
    IF SY-SUBRC EQ 0.
      READ TABLE T_ZSDT004 INDEX 1.
      IF SY-SUBRC EQ 0.
        CONCATENATE T_ZSDT004-PATH C_NONARQ V_DATUM V_UZEIT C_EXT INTO V_ARQ.
        CONCATENATE T_ZSDT004-PATH C_NONARQ_ITENS V_DATUM V_UZEIT C_EXT INTO V_ARQ_ITENS.
      ENDIF.
    ENDIF.
*  ENDIF.
    IF NOT V_ARQ IS INITIAL.
      P_FILE = V_ARQ.
    ENDIF.
    IF NOT V_ARQ_ITENS IS INITIAL.
      P_FILE_2 = V_ARQ_ITENS.
    ENDIF.
  ENDIF.
  IF P_FILE IS INITIAL.
    IF NOT SY-BATCH IS INITIAL.
      MESSAGE S398(00) WITH TEXT-001.
    ELSE.
      MESSAGE I398(00) WITH TEXT-001.
    ENDIF.
    STOP.
  ENDIF.
  IF P_FILE_2 IS INITIAL.
    IF NOT SY-BATCH IS INITIAL.
      MESSAGE S398(00) WITH TEXT-001.
    ELSE.
      MESSAGE I398(00) WITH TEXT-001.
    ENDIF.
    EXIT.
  ENDIF.
  PERFORM VALIDA_CAMINHOS.
  PERFORM SELECIONA_DADOS.


***********************************************************************
END-OF-SELECTION.
***********************************************************************
  PERFORM GERA_ARQUIVO_SAIDA.
