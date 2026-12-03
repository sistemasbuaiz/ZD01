*&---------------------------------------------------------------------*
*&  Include           ZBUSDI_HIST_DECLARACOES_MBF
*&---------------------------------------------------------------------*
*******************************************************************************
* Data       | Solicitante/         | Descrição da alteração                  *
* Request    | Responsável          |                                         *
*-----------------------------------------------------------------------------*
* 23.06.2009 | Wilson Cândido       | - Alterar processo de seleção das ordens*
* DERK902136 |                      |  de venda de 10 p/ os últimos 15 pedidos*
* DERK902264 |                      | - Alterar cálculo de valor do pedido    *
* DERK902268 |                      | - Alterar a definição da data do pedido *
* DERK902466 |                      |                                         *
*            |                      |                                         *
* 29.06.2009 | Wilson Cândido       | . Alterar formato da data               *
* DERK902562 |                      |                                         *
*******************************************************************************

TABLES: vbak, vbkd, vbuk, vbfa, rlgrap.
TYPE-POOLS : truxs.


************************************************************************
* TIPOS
************************************************************************
TYPES:  BEGIN OF ty_vbak,
          vbeln   TYPE vbak-vbeln,
          erdat   TYPE vbak-erdat,
*<DERK902264>
          audat   TYPE vbak-audat,
*</DERK902264>
          vbtyp   TYPE vbak-vbtyp,
          auart   TYPE vbak-auart,
          netwr   TYPE vbak-netwr,
          vkorg   TYPE vbak-vkorg,
          vtweg   TYPE vbak-vtweg,
          spart   TYPE vbak-spart,
          vkgrp   TYPE vbak-vkgrp,
          vdatu   TYPE vbak-vdatu,
          kunnr   TYPE vbak-kunnr,
          knumv   TYPE vbak-knumv,
          augru   TYPE vbak-augru,       "DNP - 02/02/2010
        END OF ty_vbak.

TYPES:  BEGIN OF ty_vbap,
          vbeln   TYPE vbap-vbeln,
          posnr   TYPE vbap-posnr,
          werks   TYPE vbap-werks,
          matnr   TYPE vbap-matnr,
          arktx   TYPE vbap-arktx,
          kwmeng  TYPE vbap-kwmeng,
          netwr   TYPE vbap-netwr,
*<DERK902136>
          mwsbp   TYPE vbap-mwsbp,
*</DERK902136>
        END OF ty_vbap.


TYPES:  BEGIN OF ty_vbkd,
          vbeln   TYPE vbkd-vbeln,
          posnr   TYPE vbkd-posnr,
          inco1   TYPE vbkd-inco1,
          inco2   TYPE vbkd-inco2,
          zterm   TYPE vbkd-zterm,
          bstdk   TYPE vbkd-bstdk,
          bstkd_e TYPE vbkd-bstkd_e,
        END OF ty_vbkd.

TYPES:  BEGIN OF ty_vbuk,
          vbeln   TYPE vbuk-vbeln,
          gbstk   TYPE vbuk-gbstk,
        END OF ty_vbuk.

TYPES:  BEGIN OF ty_vbfa,
          vbelv   TYPE vbfa-vbelv,
          vbtyp_n TYPE vbfa-vbtyp_n,
          rfwrt   TYPE vbfa-rfwrt,
        END OF ty_vbfa.

TYPES:  BEGIN OF ty_tvakt,
          spras   TYPE tvakt-spras,
          auart   TYPE tvakt-auart,
          bezei   TYPE tvakt-bezei,
        END OF ty_tvakt.

TYPES: BEGIN OF ty_konv,
          knumv   TYPE konv-knumv,
          kposn   TYPE konv-kposn,
          stunr   TYPE konv-stunr,
          zaehk   TYPE konv-zaehk,
          kschl   TYPE konv-kschl,
          kbetr   TYPE konv-kbetr,
      END OF ty_konv.

TYPES:  BEGIN OF ty_vbep,
          vbeln   TYPE vbep-vbeln,
          posnr   TYPE vbep-posnr,
          etenr   TYPE vbep-etenr,
          edatu   TYPE vbep-edatu,
        END OF ty_vbep.

TYPES:  BEGIN OF ty_arq01,
          vbeln   TYPE c LENGTH 30,
          bstkd_e TYPE c LENGTH 30,
          kunnr   TYPE c LENGTH 20,
          gbstk   TYPE c LENGTH 30,
*<DERK902466/DERK902562>
          netwr   TYPE c LENGTH 30,
          rfwrt   TYPE vbfa-rfwrt, "valor faturado
          bstdk   TYPE c LENGTH 8,  "vbkd-bstdk,
          vdatu   TYPE c LENGTH 8,  " vbak-vdatu,
*</DERK902466/DERK902562>
          oriped  TYPE c LENGTH 30, "origem do pedido *nulo
          auart   TYPE c LENGTH 10,
          zterm   TYPE c LENGTH 10,
          incos   TYPE c LENGTH 100, "soma inco1 + inco2
          werks   TYPE c LENGTH 10,
          vkgrp   TYPE vbak-vkgrp,
        END OF ty_arq01.

TYPES: BEGIN OF ty_arq02,
          vbeln         TYPE c LENGTH 30,
          matnr         TYPE c LENGTH 30,
          arktx         TYPE c LENGTH 100,
          qtde_vendida  TYPE p LENGTH 8 DECIMALS 2,
*<DERK902268>
          qtde_bonif    TYPE c,
*</DERK902268>
          qtde_cortada  TYPE p LENGTH 8 DECIMALS 2,
          desc_aplicado TYPE p LENGTH 8 DECIMALS 2,
          valor_venda   TYPE c LENGTH 30,
          cod_pgto      TYPE c,
          data_entrega  TYPE rv45a-etdat,
       END OF ty_arq02.

TYPES: BEGIN OF ty_tline.
        INCLUDE STRUCTURE tline.
TYPES: END OF ty_tline.

************************************************************************
* TABELAS
************************************************************************
DATA: ti_vbak       TYPE STANDARD TABLE OF ty_vbak,
      ti_vbak_aux   TYPE STANDARD TABLE OF ty_vbak,
      ti_vbap       TYPE STANDARD TABLE OF ty_vbap,
      ti_vbkd       TYPE STANDARD TABLE OF ty_vbkd,
      ti_vbuk       TYPE STANDARD TABLE OF ty_vbuk,
      ti_vbfa       TYPE STANDARD TABLE OF ty_vbfa,
      ti_vbfa_aux   TYPE STANDARD TABLE OF ty_vbfa,
      ti_tvakt      TYPE STANDARD TABLE OF ty_tvakt,
      ti_konv       TYPE STANDARD TABLE OF ty_konv,
      ti_vbep       TYPE STANDARD TABLE OF ty_vbep,
      ti_arq01      TYPE STANDARD TABLE OF ty_arq01,
      ti_arq02      TYPE STANDARD TABLE OF ty_arq02,
      ti_tline      TYPE STANDARD TABLE OF ty_tline,
      ti_saida      TYPE truxs_t_text_data.
DATA: t_zsdt004 LIKE zsdt004 OCCURS 0 WITH HEADER LINE."DNP - 01/08/2009

************************************************************************
* WORK AREAS
************************************************************************
DATA: wa_vbak   LIKE LINE OF ti_vbak,
      wa_vbap   LIKE LINE OF ti_vbap,
      wa_vbkd   LIKE LINE OF ti_vbkd,
      wa_vbuk   LIKE LINE OF ti_vbuk,
      wa_vbfa   LIKE LINE OF ti_vbfa,
      wa_tvakt  LIKE LINE OF ti_tvakt,
      wa_konv   LIKE LINE OF ti_konv,
      wa_vbep   LIKE LINE OF ti_vbep,
      wa_arq01  LIKE LINE OF ti_arq01,
      wa_arq02  LIKE LINE OF ti_arq02,
      wa_tline  LIKE LINE OF ti_tline,
      wa_saida  LIKE LINE OF ti_saida.

************************************************************************
* VARIÁVEIS
************************************************************************
DATA: v_cont      TYPE n LENGTH 2 VALUE 1,
      v_kunnr     LIKE vbak-kunnr,
      v_id        LIKE thead-tdid,
      v_language  LIKE thead-tdspras,
      v_name      LIKE thead-tdname,
      v_object    LIKE thead-tdobject,
      v_tline     TYPE c LENGTH 132,
      v_zpr0      LIKE konv-kbetr,
      v_zpr1      LIKE konv-kbetr,
      v_zfob      LIKE konv-kbetr,
      v_zpgt      LIKE konv-kbetr,
      v_desc_a    LIKE konv-kbetr,
      v_desc_b    LIKE konv-kbetr,
      v_desc_c    LIKE konv-kbetr,

      v_arq              TYPE string,
      v_arq_itens        TYPE string,
      p_filename         TYPE string,
      p_filename_itens   TYPE string,

      v_datum            TYPE sy-datum,
      v_uzeit            TYPE sy-uzeit.

*      v_delimil          TYPE c length 1,
*      v_delimis          TYPE c length 2.

************************************************************************
* CONSTANTES
************************************************************************
CONSTANTS : c_nonarq        TYPE c LENGTH 10 VALUE 'HistPedido',
            c_nonarq_itens  TYPE c LENGTH 15 VALUE 'HistPedItens',
            c_local         TYPE string VALUE 'c:\',
            c_server        TYPE string VALUE '\\BUAIZ-CR01\AcaciaArquivos$\ImpInterno\',
            c_ext           TYPE c LENGTH 4  VALUE '.txt'.

************************************************************************
* TELA DE SELECAO
************************************************************************
SELECTION-SCREEN BEGIN OF BLOCK bl1 WITH FRAME TITLE text-i01.
PARAMETERS: p_serv   RADIOBUTTON GROUP arq DEFAULT 'X' USER-COMMAND udes,
            p_local  RADIOBUTTON GROUP arq.

PARAMETERS : p_file TYPE rlgrap-filename.
PARAMETERS : p_file_2 TYPE rlgrap-filename.

SELECTION-SCREEN END OF BLOCK bl1.

SELECTION-SCREEN BEGIN OF BLOCK b12 WITH FRAME TITLE text-I07.
*
SELECT-OPTIONS: s_vkgrp  FOR vbak-vkgrp.
*
SELECTION-SCREEN END OF BLOCK b12.
