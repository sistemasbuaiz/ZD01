*&---------------------------------------------------------------------*
*&  Include           ZBUSDI_HIST_PERFORMS
*&---------------------------------------------------------------------*
***************************************************************************
* Data       | Solicitante/     | Descrição da alteração                  *
* Request    | Responsável      |                                         *
*-------------------------------------------------------------------------*
* 23.06.2009 | Wilson Cândido   | - Alterar processo de seleção das ordens*
* DERK902136 |                  |  de venda de 10 p/ os últimos 15 pedidos*
* DERK902262 |                  | - Alterar cálculo de valor do pedido    *
* DERK902264 |                  | - Alterar leitura de VBFA               *
* DERK902266 |                  |                                         *
* DERK902268 |                  |                                         *
* DERK902296 |                  |                                         *
*            |                  |                                         *
* 29.06.2009 | Adilson Alencar  | - Ajuste no formato das datas           *
* DERK902536 | Wilson Cândido   | - Incoterms sem concatenação            *
***************************************************************************
*&---------------------------------------------------------------------*
*&      Form  SELECIONA_DADOS
*&---------------------------------------------------------------------*

FORM seleciona_dados .
  DATA: htype      LIKE dd01v-datatype,
        numc_value LIKE sval-value.

  DATA: tl_kna1 LIKE kna1 OCCURS 0 WITH HEADER LINE,   "DNP - 21/07/2009
        tl_knvv LIKE knvv OCCURS 0 WITH HEADER LINE.   "DNP - 21/07/2009
  RANGES: r_vkorg FOR vbak-vkorg,                      "DNP - 21/07/2009
          r_vkgrp FOR vbak-vkgrp,                      "DNP - 23/07/2009
          r_auart FOR vbak-auart,                      "DNP - 01/09/2009
          r_augru FOR vbak-augru.                      "DNP - 02/02/2010
  DATA: vl_data  LIKE sy-datum,                         "DNP - 21/07/2009
        vl_tabix LIKE sy-tabix.                        "DNP - 21/07/2009
  CLEAR: r_vkorg[], r_auart[].
  r_vkorg-sign   = r_auart-sign   = r_augru-sign = 'I'.
  r_vkorg-option = r_auart-option =  'EQ'.
  r_augru-option = 'BT'.
  r_vkorg-low = '1101'. APPEND r_vkorg.
  r_vkorg-low = '1102'. APPEND r_vkorg.
*** DNP - 01/09/2009 - Inclusão 1103
  r_vkorg-low = '1103'. APPEND r_vkorg.
*** DNP - 01/09/2009 - Range de AUART
  r_auart-low = 'ZBUA'. APPEND r_auart.
  r_auart-low = 'ZBON'. APPEND r_auart.
  r_auart-low = 'ZDBU'. APPEND r_auart.
  r_auart-low = 'ZDRB'. APPEND r_auart.
  r_auart-low = 'ZDDE'. APPEND r_auart.              "DNP - 09/12/2009
*** DNP - 01/09/2009 - iNCLUÍ ABAIXO
*** Distribuidora
  r_auart-low = 'ZVAR'. APPEND r_auart.
  r_auart-low = 'ZDIS'. APPEND r_auart.
***   Café
  r_auart-low = 'ZBCF'. APPEND r_auart.
  r_auart-low = 'ZDCF'. APPEND r_auart.
* Eletrônica
  r_auart-low = 'ZDBE'. APPEND r_auart.
  r_auart-low = 'ZDCE'. APPEND r_auart.
* DNP - 02/02/2010 - r_augru
  r_augru-low = 'Z61'. r_augru-high = 'Z64'. APPEND r_augru.
  r_augru-low = '272'. r_augru-high = '279'. APPEND r_augru.

  vl_data = sy-datum - 100. "ajuste Dorian 28/05/24 - De 185 dias para 100 dias
*<DERK902466>
  DATA: l_netwr LIKE vbak-netwr.
* Auxiliares de cálculo - os campos do arquivo são texto (sem separador de milhar)
  DATA: lv_qtde_vendida  TYPE p LENGTH 8 DECIMALS 2,
        lv_qtde_cortada  TYPE p LENGTH 8 DECIMALS 2,
        lv_desc_aplicado TYPE p LENGTH 8 DECIMALS 2.
*</DERK902466>

* PRIMEIRO ARQUIVO A SER GERADO

*<DERK902264>
  SELECT vbeln erdat audat vbtyp auart netwr vkorg
         vtweg spart                                  "DNP - 21/07/2009
         vkgrp vdatu kunnr knumv augru
    INTO TABLE ti_vbak
    FROM vbak
*** DNP - 21/07/2009 - Cláusula WHERE
    WHERE vkorg IN r_vkorg
      AND auart IN r_auart
      AND erdat >= vl_data.

*</DERK902264>

  IF sy-subrc EQ 0.
*** DNP - 01/09/2009 - Substituí no select
*    DELETE TI_VBAK
*           WHERE AUART NE 'ZBUA' AND
*                 AUART NE 'ZBON' AND
*                 AUART NE 'ZDBU' AND
*                 AUART NE 'ZDBP' AND
*                 AUART NE 'ZDRB'.
*** DNP - 21/07/2009 - Restringe KTOKD e VKGRP - Início
*    "Gerfferson Santos
*    DELETE TI_VBAK
*     WHERE VKGRP EQ '900'.
    IF NOT ti_vbak[] IS INITIAL.
* DNP - 02/02/2010 - Apaga registros devolução sem motivos do Acácia
      LOOP AT ti_vbak INTO wa_vbak WHERE auart EQ 'ZDDE'.
        IF NOT wa_vbak-augru IN r_augru.
          DELETE ti_vbak INDEX sy-tabix.
        ENDIF.
      ENDLOOP.
*** DNP - Chamado 8000000488 - Inclue Clientes intercompany - DNP
*      SELECT * INTO TABLE TL_KNA1 FROM KNA1
*               FOR ALL ENTRIES IN TI_VBAK
*               WHERE KUNNR EQ TI_VBAK-KUNNR
*                 AND KTOKD EQ 'YBAC'.
*      IF SY-SUBRC EQ 0.
*        SORT TL_KNA1 BY KUNNR.
*        DELETE ADJACENT DUPLICATES FROM TL_KNA1 COMPARING KUNNR.
*      ENDIF.
      r_vkgrp-sign = 'I'.
      r_vkgrp-option = 'EQ'.
      r_vkgrp-low = '900'. APPEND r_vkgrp.
      r_vkgrp-low = '990'. APPEND r_vkgrp.
      r_vkgrp-low = '298'. APPEND r_vkgrp.
      r_vkgrp-low = '299'. APPEND r_vkgrp.
      r_vkgrp-low = '398'. APPEND r_vkgrp.
      r_vkgrp-low = '399'. APPEND r_vkgrp.
      r_vkgrp-low = '498'. APPEND r_vkgrp.
      r_vkgrp-low = '499'. APPEND r_vkgrp.
      r_vkgrp-low = '798'. APPEND r_vkgrp.
      r_vkgrp-low = '799'. APPEND r_vkgrp.
      r_vkgrp-low = '898'. APPEND r_vkgrp.
      r_vkgrp-low = '899'. APPEND r_vkgrp.
      SELECT * INTO TABLE tl_knvv
        FROM knvv
        FOR ALL ENTRIES IN ti_vbak
        WHERE kunnr EQ ti_vbak-kunnr
          AND vkorg EQ ti_vbak-vkorg
          AND vtweg EQ ti_vbak-vtweg
          AND spart EQ ti_vbak-spart
          AND vkgrp IN r_vkgrp.
*                 AND VKGRP EQ '900'.
      IF sy-subrc EQ 0.
        SORT tl_knvv BY kunnr vkorg vtweg spart.
        DELETE tl_knvv WHERE vtweg EQ '30'.   "DNP - Chamado 8000000488
        DELETE ADJACENT DUPLICATES FROM tl_knvv.
      ENDIF.
      LOOP AT ti_vbak INTO wa_vbak.
        vl_tabix = sy-tabix.
*        READ TABLE TL_KNA1 WITH KEY KUNNR = WA_VBAK-KUNNR BINARY SEARCH.
*        IF SY-SUBRC EQ 0.
*          DELETE TI_VBAK INDEX VL_TABIX.
*          CONTINUE.
*        ENDIF.
        READ TABLE tl_knvv WITH KEY kunnr = wa_vbak-kunnr
                                    vkorg = wa_vbak-vkorg
                                    vtweg = wa_vbak-vtweg
                                    spart = wa_vbak-spart
                                    BINARY SEARCH.
        IF sy-subrc EQ 0.
          DELETE ti_vbak INDEX vl_tabix.
        ENDIF.
      ENDLOOP.
      FREE: tl_kna1, tl_knvv.
    ENDIF.
*** DNP - 21/07/2009 - Restringe KTOKD e VKGRP - Fim
  ENDIF.

  ti_vbak_aux[] = ti_vbak[].

  IF ti_vbak_aux[] IS NOT INITIAL.
    SORT ti_vbak_aux BY kunnr DESCENDING erdat DESCENDING.
  ENDIF.

* Separando apenas os 15 ultimos registros de cada cliente
  LOOP AT ti_vbak_aux INTO wa_vbak.

    IF  v_kunnr IS INITIAL.
      v_kunnr = wa_vbak-kunnr.
    ENDIF.

    IF v_kunnr NE wa_vbak-kunnr.
      v_cont = 1.
      v_kunnr = wa_vbak-kunnr.
    ENDIF.

*<DERK902136>
    IF v_cont GE 15 AND wa_vbak-kunnr EQ v_kunnr.
      DELETE ti_vbak_aux INDEX sy-tabix.
    ENDIF.
*</DERK902136>

    v_cont = v_cont + 1.

  ENDLOOP.

  IF NOT ti_vbak_aux[] IS INITIAL.
* Itens de pedido
*<DERK902136>
    SELECT vbeln posnr werks matnr arktx kwmeng netwr mwsbp
      INTO TABLE ti_vbap
        FROM vbap
        FOR ALL ENTRIES IN ti_vbak_aux
        WHERE vbeln EQ ti_vbak_aux-vbeln.
*</DERK902136>

    IF sy-subrc EQ 0.
      SORT ti_vbap BY vbeln posnr.
    ENDIF.

    IF ti_vbap[] IS NOT INITIAL.
      DELETE ADJACENT DUPLICATES FROM ti_vbap COMPARING vbeln posnr.
    ENDIF.

* Dados comerciais
    SELECT vbeln posnr inco1 inco2 zterm bstdk bstkd_e
      INTO TABLE ti_vbkd
        FROM vbkd
        FOR ALL ENTRIES IN ti_vbak_aux
        WHERE vbeln EQ ti_vbak_aux-vbeln.

    IF sy-subrc EQ 0.
      SORT ti_vbkd BY vbeln posnr.
    ENDIF.

* Status de cabeçalho e dados administrativos
    SELECT vbeln gbstk
      INTO TABLE ti_vbuk
        FROM vbuk
        FOR ALL ENTRIES IN ti_vbak_aux
        WHERE vbeln EQ ti_vbak_aux-vbeln.

    IF sy-subrc EQ 0.
      SORT ti_vbuk BY vbeln.
    ENDIF.

*Fluxo de documentos de vendas e distribuição
*<DERK902136>
    SELECT vbeln vbtyp_n rfwrt
      INTO TABLE ti_vbfa
        FROM vbfa
        FOR ALL ENTRIES IN ti_vbak_aux
        WHERE vbelv     EQ ti_vbak_aux-vbeln
          AND vbtyp_n   EQ 'M'.
*          or  VBTYP_N   eq 'C'.
*</DERK902136>

    IF sy-subrc EQ 0.
      SORT ti_vbfa BY vbelv.
    ENDIF.

* Condições (dados de operação)
    SELECT knumv kposn stunr zaehk kschl kbetr
      INTO TABLE ti_konv
        FROM konv
        FOR ALL ENTRIES IN ti_vbak_aux
        WHERE knumv EQ ti_vbak_aux-knumv.

    IF ti_konv[] IS NOT INITIAL.
      DELETE ti_konv
        WHERE kschl NE 'ZPR0' AND
              kschl NE 'ZPR1' AND
              kschl NE 'ZPR2' AND
              kschl NE 'ZFOB' AND
              kschl NE 'ZPGT'.

      SORT ti_konv BY knumv.
    ENDIF.

*Documento de venda: dados de divisão do programa de remessas
    SELECT vbeln posnr etenr edatu
      INTO TABLE ti_vbep
        FROM vbep
          FOR ALL ENTRIES IN ti_vbap
            WHERE vbeln EQ ti_vbap-vbeln AND
                  posnr EQ ti_vbap-posnr.

    IF sy-subrc EQ 0.
      SORT ti_vbep BY vbeln posnr.
    ENDIF.

  ENDIF.

*PRIMEIRO ARQUIVO A SER GERADO
* Soma dos valores do campo VBFA-RFWRT dos registros (vbeln) duplicados encontrados
  IF ti_vbfa[] IS NOT INITIAL.
    REFRESH ti_vbfa_aux.
    CLEAR wa_vbfa.
    LOOP AT ti_vbfa INTO wa_vbfa.
      COLLECT wa_vbfa INTO ti_vbfa_aux.
    ENDLOOP.
  ENDIF.

  REFRESH ti_arq01.
*<DERK902266>

  SORT ti_vbak_aux BY kunnr DESCENDING erdat DESCENDING.

  LOOP AT ti_vbak_aux INTO wa_vbak.

    CLEAR: wa_arq01, wa_vbap, wa_vbkd, wa_vbuk, wa_vbfa, wa_tvakt,
           l_netwr.                                      "DNP - 09/09/2009

* Itens de pedido
*** DNP - 09/09/2009 - Troquei read table por Loop
*    READ TABLE TI_VBAP INTO WA_VBAP
*      WITH KEY VBELN = WA_VBAK-VBELN
*        BINARY SEARCH.
    LOOP AT ti_vbap INTO wa_vbap WHERE vbeln EQ wa_vbak-vbeln.
      l_netwr = l_netwr + ( wa_vbap-netwr + wa_vbap-mwsbp ).
    ENDLOOP.
* Dados comerciais
    READ TABLE ti_vbkd INTO wa_vbkd
      WITH KEY vbeln = wa_vbak-vbeln
        BINARY SEARCH.

* Status de cabeçalho e dados administrativos
    READ TABLE ti_vbuk INTO wa_vbuk
        WITH KEY vbeln = wa_vbak-vbeln
          BINARY SEARCH.
    IF sy-subrc EQ 0.
      PERFORM f_get_descricao_gbstk USING wa_vbuk-gbstk CHANGING wa_arq01-gbstk.
    ENDIF.

*Fluxo de documentos de vendas e distribuição
    READ TABLE ti_vbfa INTO wa_vbfa
      WITH KEY vbelv = wa_vbak-vbeln
        BINARY SEARCH.

* De/Para SAP-ACACIA
    CALL FUNCTION 'ZSDMF_ACACIA_GET_TPVENDA'
      EXPORTING
        i_auart   = wa_vbak-auart
      IMPORTING
        e_tpvenda = wa_arq01-auart.

    wa_arq01-werks   = wa_vbap-werks.
*<DERK902466>
*** DNP - 09/09/2009 - Subi o cálculo deste campo LOOP at VBAP
*    L_NETWR          = WA_VBAP-NETWR + WA_VBAP-MWSBP.
    WRITE l_netwr TO wa_arq01-netwr NO-GROUPING.
    CONDENSE wa_arq01-netwr.
*</DERK902466>
    wa_arq01-bstkd_e = wa_vbkd-bstkd_e.
    wa_arq01-zterm   = wa_vbkd-zterm.
*    CONCATENATE wa_vbkd-inco1 wa_vbkd-inco2 INTO wa_arq01-incos SEPARATED BY space.
    wa_arq01-incos   = wa_vbkd-inco1.
*    wa_arq01-rfwrt   = wa_vbfa-rfwrt.
    WRITE wa_vbfa-rfwrt TO wa_arq01-rfwrt NO-GROUPING.
    CONDENSE wa_arq01-rfwrt.
    wa_arq01-vbeln   = wa_vbak-vbeln.
    wa_arq01-kunnr   = wa_vbak-kunnr.
    CONCATENATE wa_vbak-audat+6(2) wa_vbak-audat+4(2) wa_vbak-audat+0(4) INTO wa_arq01-bstdk.
    CONCATENATE wa_vbak-vdatu+6(2) wa_vbak-vdatu+4(2) wa_vbak-vdatu+0(4) INTO wa_arq01-vdatu.
    wa_arq01-oriped  = space.
*** DNP - 13/10/2009 - VBAK-VKGRP
*    WA_ARQ01-VKGRP   = ''.
    wa_arq01-vkgrp   = wa_vbak-vkgrp.
    APPEND wa_arq01 TO ti_arq01.

  ENDLOOP.
*</DERK902266>

  SORT ti_arq01 BY vbeln.


*SEGUNDO ARQUIVO A SER GERADO

* Inicializando parametros para funcao READ_TEXT
  v_id        = 'Z001'.
  v_language  = 'PT'.
  v_object    = 'VBBP'.

  IF ti_vbak_aux[] IS NOT INITIAL.

    CLEAR: wa_tline, wa_vbak, wa_vbap,wa_konv,wa_arq02.
    REFRESH ti_tline.

    LOOP AT ti_vbak_aux INTO wa_vbak.
      LOOP AT ti_vbap INTO wa_vbap WHERE vbeln = wa_vbak-vbeln.
*      IF TI_VBAP[] IS NOT INITIAL.
*        READ TABLE TI_VBAP INTO WA_VBAP
*          WITH KEY VBELN = WA_VBAK-VBELN
*            BINARY SEARCH.

        wa_arq02-vbeln = wa_vbak-vbeln.
        wa_arq02-matnr = wa_vbap-matnr.
        wa_arq02-arktx = wa_vbap-arktx.

*<DERK902296>
* a)  Quantidade vendida
        lv_qtde_vendida = wa_vbap-kwmeng.

        CONCATENATE wa_vbap-vbeln wa_vbap-posnr INTO v_name.

        CALL FUNCTION 'READ_TEXT'
          EXPORTING
            client                  = sy-mandt
            id                      = v_id
            language                = v_language
            name                    = v_name
            object                  = v_object
            archive_handle          = 0
*           LOCAL_CAT               = ' '
          TABLES
            lines                   = ti_tline
          EXCEPTIONS
            id                      = 1
            language                = 2
            name                    = 3
            not_found               = 4
            object                  = 5
            reference_check         = 6
            wrong_access_to_archive = 7
            OTHERS                  = 8.

        IF sy-subrc <> 0.
        ENDIF.

        CALL FUNCTION 'NUMERIC_CHECK'
          EXPORTING
            string_in  = wa_tline-tdline
          IMPORTING
            string_out = numc_value
            htype      = htype.

        IF htype EQ 'NUMC'.
          REPLACE ',' WITH '.' INTO wa_tline-tdline.
          MOVE: wa_tline-tdline  TO lv_qtde_cortada.
        ELSE.
          REPLACE ',' WITH '.' INTO wa_tline-tdline.
          MOVE: 0                TO lv_qtde_cortada.
        ENDIF.


*        IF NOT ti_tline[] IS INITIAL.
*          READ TABLE ti_tline INTO wa_tline
*           INDEX 1.
*
*          REPLACE ',' WITH '.' INTO wa_tline-tdline.
*          MOVE: wa_tline-tdline TO wa_arq02-qtde_cortada.
*        ENDIF.

* b)  Quantidade cortada - itens de pedido
        IF lv_qtde_cortada NE lv_qtde_vendida.
          lv_qtde_cortada  = lv_qtde_cortada - lv_qtde_vendida.
          IF lv_qtde_cortada < 0.
            lv_qtde_cortada = lv_qtde_cortada * -1.
          ENDIF.
        ELSE.
          CLEAR lv_qtde_cortada.
        ENDIF.

*     Quantidade bonificada
        wa_arq02-qtde_bonif    = space.
*<DERK902296>

* c)  Desconto aplicado
        IF ti_konv[] IS NOT INITIAL.

          LOOP AT ti_konv INTO wa_konv
               WHERE knumv EQ wa_vbak-knumv AND
                     kposn EQ wa_vbap-posnr.

            CASE wa_konv-kschl .
*** DNP - 21/09/2009 - Inclusão ZPR2
*              WHEN 'ZPR0'.
              WHEN 'ZPR0' OR 'ZPR2'.
                v_zpr0 = wa_konv-kbetr.
              WHEN 'ZPR1'.
                v_zpr1 = wa_konv-kbetr.
              WHEN 'ZFOB'.
                v_zfob = wa_konv-kbetr.
              WHEN 'ZPGT'.
                v_zpgt = wa_konv-kbetr.
            ENDCASE.

          ENDLOOP.

* ZPR1 diferente de zero A = ZPR0 – ZPR1
* (se o valor for negativo, mover zeros para A).
          IF v_zpr0 NE 0.
            v_desc_a = v_zpr0 - v_zpr1.
            IF  v_desc_a LT 0.
              v_desc_a = 0.
            ENDIF.
          ELSE.
            v_desc_a = 0.
          ENDIF.

* B = ZFOB * -1 - Considerado somente se ZFOB existir
* Não encontrado as condições ZFOB considerado valor zero
          IF v_zfob IS NOT INITIAL.
            v_desc_b = v_zfob * '-1'.
          ELSE.
            v_desc_b = 0.
          ENDIF.

* C = ZPGT * -1 - Considerado somente se ZPGT existir
* Não encontrado as condições ZPGT, considerado valor zero
          IF v_zpgt IS NOT INITIAL.
            v_desc_c = v_zpgt * '-1'.
          ELSE.
            v_desc_c = 0.
          ENDIF.

        ENDIF. "ti_konv[] IS NOT INITIAL

        lv_desc_aplicado = v_desc_a + v_desc_b + v_desc_c.
* Grava quantidades e desconto sem separador de milhar
        WRITE lv_qtde_vendida  TO wa_arq02-qtde_vendida  NO-GROUPING.
        WRITE lv_qtde_cortada  TO wa_arq02-qtde_cortada  NO-GROUPING.
        WRITE lv_desc_aplicado TO wa_arq02-desc_aplicado NO-GROUPING.
        CONDENSE: wa_arq02-qtde_vendida,
                  wa_arq02-qtde_cortada,
                  wa_arq02-desc_aplicado.
*** DNP - 09/09/2009 - Inclusão de Impostos - Início
        CLEAR: l_netwr.
        l_netwr =  wa_vbap-netwr + wa_vbap-mwsbp.
*        IF WA_VBAP-NETWR < 0.
        IF l_netwr < 0.
*          WA_VBAP-NETWR = WA_VBAP-NETWR * -1.
          l_netwr = l_netwr * -1.
        ENDIF.
*        WRITE WA_VBAP-NETWR TO WA_ARQ02-VALOR_VENDA NO-GROUPING.
        WRITE l_netwr TO wa_arq02-valor_venda NO-GROUPING.
        CONDENSE wa_arq02-valor_venda.
*** DNP - 09/09/2009 - Inclusão de Impostos - Fim
        READ TABLE ti_vbep INTO wa_vbep
          WITH KEY vbeln = wa_vbap-vbeln
                   posnr = wa_vbap-posnr.

        IF sy-subrc EQ 0.
          "Gerfferson Santos
          CONCATENATE wa_vbep-edatu+6(2) wa_vbep-edatu+4(2) wa_vbep-edatu+0(4)
          INTO wa_arq02-data_entrega.
        ENDIF.

        wa_arq02-cod_pgto      = space.

        APPEND wa_arq02 TO ti_arq02.

        CLEAR: wa_tline,  wa_vbap,
               wa_konv,   wa_arq02,   v_zpr0,
               v_zpr1,    v_zfob,     v_zpgt,
               v_desc_a,  v_desc_b,   v_desc_c,
               lv_qtde_vendida, lv_qtde_cortada, lv_desc_aplicado.
        REFRESH ti_tline.

*      ENDIF.
      ENDLOOP.
      CLEAR: wa_vbak.
    ENDLOOP.
  ENDIF.

  SORT ti_arq02 BY vbeln.

ENDFORM.                    " SELECIONA_DADOS
*&---------------------------------------------------------------------*
*&      Form  GERA_ARQUIVO_SAIDA
*&---------------------------------------------------------------------*
* Gera e Formata o arquivo para carga no sistema Acacia
*----------------------------------------------------------------------*
FORM gera_arquivo_saida .

* Gerando o primeiro arquivo
  REFRESH ti_saida[].

  CALL FUNCTION 'SAP_CONVERT_TO_CSV_FORMAT'
    EXPORTING
      i_field_seperator    = '|'
    TABLES
      i_tab_sap_data       = ti_arq01[]
    CHANGING
      i_tab_converted_data = ti_saida[]
    EXCEPTIONS
      conversion_failed    = 1
      OTHERS               = 2.
  IF sy-subrc <> 0.
  ENDIF.

  LOOP AT ti_saida INTO wa_saida.
    WHILE sy-subrc EQ 0.
      REPLACE ';' WITH '|' INTO wa_saida.
    ENDWHILE.

    MODIFY ti_saida INDEX sy-tabix FROM wa_saida.
  ENDLOOP.

  IF p_serv IS NOT INITIAL.
    PERFORM grava_arquivos USING: p_file.

    SELECT SINGLE * INTO @DATA(ls_zsdt004) FROM zsdt004
         WHERE interface EQ 'ACACIA_PROVIDER'
           AND tipo      EQ 'SAIDA'.
    IF sy-subrc = 0.
      CONCATENATE ls_zsdt004-path c_nonarq v_datum v_uzeit c_ext INTO v_arq.
      PERFORM grava_arquivos USING: v_arq.
    ENDIF.



  ELSE.
    PERFORM download_arquivos USING v_arq.
  ENDIF.

* Gerando segundo arquivo
  REFRESH ti_saida[].

  CALL FUNCTION 'SAP_CONVERT_TO_CSV_FORMAT'
    EXPORTING
      i_field_seperator    = '|'
    TABLES
      i_tab_sap_data       = ti_arq02[]
    CHANGING
      i_tab_converted_data = ti_saida[]
    EXCEPTIONS
      conversion_failed    = 1
      OTHERS               = 2.
  IF sy-subrc <> 0.
  ENDIF.

  LOOP AT ti_saida INTO wa_saida.
    WHILE sy-subrc EQ 0.
      REPLACE ';' WITH '|' INTO wa_saida.
    ENDWHILE.

    MODIFY ti_saida INDEX sy-tabix FROM wa_saida.
  ENDLOOP.

  IF p_serv IS NOT INITIAL.
    PERFORM grava_arquivos USING: p_file_2.

    IF ls_zsdt004-path IS NOT INITIAL.
      CONCATENATE ls_zsdt004-path c_nonarq_itens v_datum v_uzeit c_ext INTO v_arq_itens.
      PERFORM grava_arquivos USING: v_arq_itens.
    ENDIF.


  ELSE.
    PERFORM download_arquivos USING v_arq_itens.
  ENDIF.

ENDFORM.                    " GERA_ARQUIVO_SAIDA
*&---------------------------------------------------------------------*
*&      Form  DOWNLOAD_ARQUIVO
*&---------------------------------------------------------------------*
*       Exporta a tabela TI_SAIDA criando um arquivo .txt
*----------------------------------------------------------------------*
*      -->P_NOME  Caminho do arquivo
*----------------------------------------------------------------------*
FORM download_arquivos  USING    p_nome TYPE string.

  CALL FUNCTION 'GUI_DOWNLOAD'
    EXPORTING
      filename                = p_nome
    TABLES
      data_tab                = ti_saida[]
    EXCEPTIONS
      file_write_error        = 1
      no_batch                = 2
      gui_refuse_filetransfer = 3
      invalid_type            = 4
      no_authority            = 5
      unknown_error           = 6
      header_not_allowed      = 7
      separator_not_allowed   = 8
      filesize_not_allowed    = 9
      header_too_long         = 10
      dp_error_create         = 11
      dp_error_send           = 12
      dp_error_write          = 13
      unknown_dp_error        = 14
      access_denied           = 15
      dp_out_of_memory        = 16
      disk_full               = 17
      dp_timeout              = 18
      file_not_found          = 19
      dataprovider_exception  = 20
      control_flush_error     = 21
      OTHERS                  = 22.

  IF sy-subrc <> 0.
  ELSE.
    MESSAGE s398(00) WITH text-s01. "Arquivo gerado com sucesso.
  ENDIF.
ENDFORM.                    " DOWNLOAD_ARQUIVO
*&---------------------------------------------------------------------*
*&      Form  GET_FILE_NAME
*&---------------------------------------------------------------------*
*  Função para abrir caixa de dialogo de pesquisa de arquivos
*----------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
FORM get_file_name  CHANGING    p_nome.

  CALL FUNCTION 'KD_GET_FILENAME_ON_F4'
    EXPORTING
      static        = 'X'
      mask          = p_nome
    CHANGING
      file_name     = p_nome
    EXCEPTIONS
      mask_too_long = 1
      OTHERS        = 2.

  IF sy-subrc <> 0.
  ELSE.

    IF p_nome NS c_ext .
      CONCATENATE p_nome sy-datum sy-uzeit c_ext INTO p_nome.
    ENDIF.

  ENDIF.

ENDFORM.                    " GET_FILE_NAME
*&---------------------------------------------------------------------*
*&      Form  GRAVA_ARQUIVOS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_FILE   caminho do primeiro arquivo
*      -->P_FILE_2 caminho do segundo arquivo
*----------------------------------------------------------------------*
FORM grava_arquivos  USING    p_path.

  IF p_path IS NOT INITIAL.

    p_filename = p_path.

    OPEN DATASET p_filename FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.

    IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    ENDIF.

    IF sy-subrc EQ 0.

      LOOP AT ti_saida INTO wa_saida.

        TRANSFER wa_saida TO p_filename.

      ENDLOOP.

      "Fechar arquivo (servidor)
      CLOSE DATASET p_filename.

      MESSAGE s398(00) WITH text-s01. "Arquivo gerado com sucesso.

    ELSE.

      MESSAGE s398(00) WITH text-e02. "Erro ao tentar criar o arquivo.

    ENDIF.

  ENDIF.


ENDFORM.                    " GRAVA_ARQUIVOS
*&---------------------------------------------------------------------*
*&      Form  VALIDA_CAMINHOS
*&---------------------------------------------------------------------*
FORM valida_caminhos .
  v_arq = p_file.
  v_arq_itens = p_file_2.

  TRANSLATE: v_arq TO UPPER CASE.
  TRANSLATE: v_arq_itens TO UPPER CASE.

  IF p_local EQ 'X'.

    IF v_arq(1) CN sy-abcde .
      MESSAGE e398(00) WITH text-i03. " Arquivo Historico de Pedidos fora do padrão local
    ENDIF.

    IF v_arq_itens(1) CN sy-abcde.
      MESSAGE e398(00) WITH text-i04. " Arquivo Historico de Pedidos de Itens fora do padrão local
    ENDIF.

  ELSE.
    IF v_arq(2) NE  '\\' .
      MESSAGE e398(00) WITH text-i05. " Arquivo Historico de Pedidos fora do padrão serv
    ENDIF.

    IF v_arq_itens(2) NE  '\\' .
      MESSAGE e398(00) WITH text-i06. " Arquivo Historico de Pedidos de Itens fora do padrão serv
    ENDIF.

  ENDIF.
ENDFORM.                    " VALIDA_CAMINHOS
*&---------------------------------------------------------------------*
*&      Form  CAMINHO_HIS_PED
*&---------------------------------------------------------------------*
FORM caminho_his_ped  CHANGING p.
  IF NOT p_local IS INITIAL.
    IF p_file IS INITIAL.
      MESSAGE e398(00) WITH text-e01. " 'O campo Caminho é Obrigatório'.
    ENDIF.
  ENDIF.
*  IF P_FILE IS INITIAL.
*    MESSAGE E398(00) WITH TEXT-007. " 'O campo Caminho é Obrigatório'.
*  ELSE.
*    IF SY-UCOMM EQ 'UDES'.
*      V_DATUM = SY-DATUM.
*      V_UZEIT = SY-UZEIT.
*      IF P_LOCAL EQ 'X'.
*        CONCATENATE C_LOCAL C_NONARQ V_DATUM V_UZEIT C_EXT INTO V_ARQ.
*      ELSE.
*        CONCATENATE C_SERVER C_NONARQ V_DATUM V_UZEIT C_EXT INTO V_ARQ.
*      ENDIF.
*      P = V_ARQ.
*    ENDIF.
*  ENDIF.
ENDFORM.                    " CAMINHO_HIS_PED
*&---------------------------------------------------------------------*
*&      Form  CAMINHO_HIS_PED_ITENS
*&---------------------------------------------------------------------*
FORM caminho_his_ped_itens  CHANGING p_2.
  IF NOT p_local IS INITIAL.
    IF p_file_2 IS INITIAL.
      MESSAGE e398(00) WITH text-e01. " 'O campo Caminho é Obrigatório'.
    ENDIF.
  ENDIF.
*  IF P_FILE IS INITIAL.
*    MESSAGE E398(00) WITH TEXT-007. " 'O campo Caminho é Obrigatório'.
*  ELSE.
*    IF SY-UCOMM EQ 'UDES'.
*      V_DATUM = SY-DATUM.
*      V_UZEIT = SY-UZEIT.
*      IF P_LOCAL EQ 'X'.
*        CONCATENATE C_LOCAL C_NONARQ_ITENS V_DATUM V_UZEIT C_EXT INTO V_ARQ_ITENS.
*      ELSE.
*        CONCATENATE C_SERVER C_NONARQ_ITENS V_DATUM V_UZEIT C_EXT INTO V_ARQ_ITENS.
*      ENDIF.
*      P_2 = V_ARQ_ITENS.
*    ENDIF.
*  ENDIF.
ENDFORM.                    " CAMINHO_HIS_PED_ITENS

*&---------------------------------------------------------------------*
*&      Form  CAMINHOS_DEFAULT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM caminhos_default .
  v_datum = sy-datum.
  v_uzeit = sy-uzeit.

  IF p_local EQ 'X'.
    CONCATENATE c_local c_nonarq v_datum v_uzeit c_ext INTO v_arq.
    CONCATENATE c_local c_nonarq_itens v_datum v_uzeit c_ext INTO v_arq_itens.
*  ELSE.
*  V_DATUM = SY-DATUM.
*  V_UZEIT = SY-UZEIT.
*    CLEAR: T_ZSDT004, T_ZSDT004[].
*    SELECT * INTO TABLE T_ZSDT004 FROM ZSDT004
*             WHERE INTERFACE EQ 'ACACIA'
*               AND TIPO      EQ 'SAIDA'.
*    IF SY-SUBRC EQ 0.
*      READ TABLE T_ZSDT004 INDEX 1.
*      IF SY-SUBRC EQ 0.
*        CONCATENATE T_ZSDT004-PATH V_DATUM V_UZEIT C_EXT INTO V_ARQ.
*        CONCATENATE T_ZSDT004-PATH C_NONARQ_ITENS V_DATUM V_UZEIT C_EXT INTO V_ARQ_ITENS.
*      ENDIF.
*    ENDIF.
*  ENDIF.
    IF NOT v_arq IS INITIAL.
      p_file = v_arq.
    ENDIF.
    IF NOT v_arq_itens IS INITIAL.
      p_file_2 = v_arq_itens.
    ENDIF.
  ENDIF.
ENDFORM.                    " CAMINHOS_DEFAULT
*&---------------------------------------------------------------------*
*&      Form  F_GET_DESCRICAO_GBSTK
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_WA_VBUK_GBSTK  text
*      <--P_WA_ARQ01_GBSTK  text
*----------------------------------------------------------------------*
FORM f_get_descricao_gbstk  USING    p_gbstk
                            CHANGING p_descricao.

  DATA: v_domvalue TYPE dd07v-domvalue_l,
        v_nome     TYPE dd07v-domname VALUE 'STATV',
        v_valor    TYPE dd07v-ddtext.

  v_domvalue = p_gbstk.

  CALL FUNCTION 'DOMAIN_VALUE_GET'
    EXPORTING
      i_domname  = v_nome
      i_domvalue = v_domvalue
    IMPORTING
      e_ddtext   = v_valor
    EXCEPTIONS
      not_exist  = 1
      OTHERS     = 2.

  CLEAR p_descricao.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    p_descricao = v_valor.
  ENDIF.


ENDFORM.                    " F_GET_DESCRICAO_GBSTK
