*&---------------------------------------------------------------------*
*& Include          ZR_CRUZAMENTO_FF_F01
*&---------------------------------------------------------------------*

FORM exibicao_alv USING it_alv TYPE ANY TABLE.
  CALL METHOD cl_salv_table=>factory
*    EXPORTING
*      list_display   = if_salv_c_bool_sap=>false " ALV Displayed in List Mode
*      r_container    =                           " Abstract Container for GUI Controls
*      container_name =
    IMPORTING
      r_salv_table = go_salva                         " Basis Class Simple ALV Tables
    CHANGING
      t_table      = it_alv.
*  CATCH cx_salv_msg. " ALV: General Error Class with Message

  IF go_salva IS BOUND.
    go_salva->display( ).
  ENDIF.

ENDFORM.

FORM pega_dados.

  " dados da c100
  SELECT *
    FROM ztb_c100_ff
    INTO TABLE gt_header
    WHERE num_doc  IN s_numdc  AND
          dt_doc   IN s_data   AND
          cod_part IN s_parcro AND
          cod_mod  IN s_modelo AND
          cod_sit  IN s_sitdoc.

  " dados da c170
  SELECT *
    FROM ztb_c170_ff
    INTO TABLE gt_item
    WHERE num_doc  IN s_numdc  AND
          cfop     IN s_cfop   AND
          num_item IN s_mtrial AND
          cst_icms IN s_csticm.

ENDFORM.


FORM apenas_casados.

  CONSTANTS:
    lc_info1 TYPE string VALUE 'Casado',
    lc_msg1  TYPE string VALUE 'Header e Item correspondente: Valores dentro da tolerância definida.'.


  DATA: lt_itens_casados TYPE TABLE OF zst_compalv_i,
        lt_aux type table of zst_compalv_i.

  DATA:
    ls_header  TYPE ztb_c100_ff,
    ls_item    TYPE ztb_c170_ff,
    ls_alvres  TYPE zst_resalv_i,
    ls_alvdet  TYPE zst_compalv_i,
    ls_proximo TYPE ztb_c170_ff.

  DATA: lv_vltotal  TYPE zst_compalv_i-dif_calc.

  SORT gt_header BY num_doc.
  SORT gt_item   BY num_doc num_item.

  IF p_resu = abap_true. "se a opção de relatorio resumido esta selecionada:

    LOOP AT gt_header INTO ls_header.

      CLEAR ls_alvres.
      "dados que precisa na resumida
      ls_alvres-num_doc = ls_header-num_doc.
      ls_alvres-dt_doc = ls_header-dt_doc.
      ls_alvres-cod_part = ls_header-cod_part.
      ls_alvres-cod_mod = ls_header-cod_mod.
      ls_alvres-cod_sit = ls_header-cod_sit.
      ls_alvres-vl_total = ls_header-vl_doc.
*      ls_alvres-quant
*      ls_alvres-soma_it
*      ls_alvres-dif_calc
*      ls_alvres-status_rel
*      ls_alvres-obs


      READ TABLE gt_item TRANSPORTING NO FIELDS
      WITH KEY num_doc = ls_header-num_doc
      BINARY SEARCH.

      IF sy-subrc = 0.
        LOOP AT gt_item INTO ls_item WHERE num_doc = ls_header-num_doc.
          ls_alvres-quant = ls_alvres-quant + 1. "tipo o ++
          ls_alvres-soma_it = ls_alvres-soma_it + ls_item-vl_item. "p soma dos itens
        ENDLOOP.
        ls_alvres-dif_calc = ls_alvres-vl_total  - ls_alvres-soma_it.

        IF ls_alvres-dif_calc < 0.
          ls_alvres-dif_calc = ls_alvres-dif_calc * ( - 1 ). "pq pode dar negativo ai arruma o sinal

        ENDIF.


        IF ls_alvres-dif_calc <= p_toler. "casado *****
          ls_alvres-status_rel = lc_info1.
          ls_alvres-obs = lc_msg1.
          APPEND ls_alvres TO gt_alv_h.
        ENDIF.
      ENDIF.

    ENDLOOP.

    PERFORM exibicao_alv USING gt_alv_h.

  ELSE.  " relatorio completo


    DATA: lv_tabix TYPE sy-tabix.
    LOOP AT gt_item INTO ls_item.

      lv_tabix = sy-tabix.
      CLEAR ls_alvdet.

      ls_alvdet = CORRESPONDING #( ls_item ). "isso faz igual o dos de baixo só q melhor, tipo, já pega os igual
      ls_alvdet-quant = ls_item-qtd.
      ls_alvdet-unidade = ls_item-unid.

      lv_vltotal += ls_alvdet-vl_item.

      READ TABLE gt_header INTO ls_header
      WITH KEY num_doc = ls_item-num_doc
      BINARY SEARCH.
      IF sy-subrc = 0. "se ele é 0 ele pega oq ele precisa (dados do header)
        ls_alvdet-cod_mod = ls_header-cod_mod.
        ls_alvdet-cod_part = ls_header-cod_part.
        ls_alvdet-cod_sit = ls_header-cod_sit.
        ls_alvdet-dt_doc = ls_header-dt_doc.
        ls_alvdet-vl_header = ls_header-vl_doc.
      ENDIF.

      READ TABLE gt_item INTO ls_proximo INDEX lv_tabix + 1.

      IF ls_proximo-num_doc <> ls_item-num_doc OR sy-subrc <> 0.
        ls_alvdet-soma_it = lv_vltotal.
        APPEND ls_alvdet TO lt_aux.
        " jogar pra auxiliar e zerar a variavel
        CLEAR lv_vltotal.
      ENDIF.

      APPEND ls_alvdet TO gt_alv_i.

      CLEAR ls_item.

    ENDLOOP.


    LOOP AT lt_aux ASSIGNING FIELD-SYMBOL(<fs_aux>).
      LOOP AT gt_alv_i ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE num_doc = <fs_aux>-num_doc.
        <fs_item>-soma_it = <fs_aux>-soma_it.
        <fs_item>-dif_calc = <fs_item>-vl_header - <fs_item>-soma_it.
        IF <fs_item>-dif_calc < 0.
          <fs_item>-dif_calc = <fs_item>-dif_calc * -1.
        ENDIF.
        IF <fs_item>-dif_calc < p_toler.
           <fs_item>-status_rel = lc_info1.
           <fs_item>-obs = lc_msg1.

          APPEND <fs_item> to lt_itens_casados.

        ENDIF.



      ENDLOOP.
    ENDLOOP.

    PERFORM exibicao_alv USING lt_itens_casados.

  ENDIF.


ENDFORM.


FORM apenas_divergentes.

   CONSTANTS:
    lc_info2 TYPE string VALUE 'Divergente',
    lc_msg2  TYPE string VALUE 'Header e Item correspondente: Valor total H diferente da soma de I, considerândo tolerância.'.


  DATA: lt_itens_diverg TYPE TABLE OF zst_compalv_i,
        lt_aux type table of zst_compalv_i.

  DATA:
    ls_header  TYPE ztb_c100_ff,
    ls_item    TYPE ztb_c170_ff,
    ls_alvres  TYPE zst_resalv_i,
    ls_alvdet  TYPE zst_compalv_i,
    ls_proximo TYPE ztb_c170_ff.

  DATA: lv_vltotal  TYPE zst_compalv_i-dif_calc.

  SORT gt_header BY num_doc.
  SORT gt_item   BY num_doc num_item.

  IF p_resu = abap_true. "se a opção de relatorio resumido esta selecionada:

    LOOP AT gt_header INTO ls_header.

      CLEAR ls_alvres.
      "dados que precisa na resumida
      ls_alvres-num_doc = ls_header-num_doc.
      ls_alvres-dt_doc = ls_header-dt_doc.
      ls_alvres-cod_part = ls_header-cod_part.
      ls_alvres-cod_mod = ls_header-cod_mod.
      ls_alvres-cod_sit = ls_header-cod_sit.
      ls_alvres-vl_total = ls_header-vl_doc.
*      ls_alvres-quant
*      ls_alvres-soma_it
*      ls_alvres-dif_calc
*      ls_alvres-status_rel
*      ls_alvres-obs


      READ TABLE gt_item TRANSPORTING NO FIELDS
      WITH KEY num_doc = ls_header-num_doc
      BINARY SEARCH.

      IF sy-subrc = 0.
        LOOP AT gt_item INTO ls_item WHERE num_doc = ls_header-num_doc.
          ls_alvres-quant = ls_alvres-quant + 1. "tipo o ++
          ls_alvres-soma_it = ls_alvres-soma_it + ls_item-vl_item. "p soma dos itens
        ENDLOOP.
        ls_alvres-dif_calc = ls_alvres-vl_total  - ls_alvres-soma_it.

        IF ls_alvres-dif_calc < 0.
          ls_alvres-dif_calc = ls_alvres-dif_calc * ( - 1 ). "pq pode dar negativo ai arruma o sinal

        ENDIF.


        IF ls_alvres-dif_calc > p_toler. "diverg *****
          ls_alvres-status_rel = lc_info2.
          ls_alvres-obs = lc_msg2.
          APPEND ls_alvres TO gt_alv_h.
        ENDIF.
      ENDIF.

    ENDLOOP.

    PERFORM exibicao_alv USING gt_alv_h.

  ELSE.  " relatorio completo


    DATA: lv_tabix TYPE sy-tabix.
    LOOP AT gt_item INTO ls_item.

      lv_tabix = sy-tabix.
      CLEAR ls_alvdet.

      ls_alvdet = CORRESPONDING #( ls_item ). "isso faz igual o dos de baixo só q melhor, tipo, já pega os igual
      ls_alvdet-quant = ls_item-qtd.
      ls_alvdet-unidade = ls_item-unid.

      lv_vltotal += ls_alvdet-vl_item.

      READ TABLE gt_header INTO ls_header
      WITH KEY num_doc = ls_item-num_doc
      BINARY SEARCH.
      IF sy-subrc = 0. "se ele é 0 ele pega oq ele precisa (dados do header)
        ls_alvdet-cod_mod = ls_header-cod_mod.
        ls_alvdet-cod_part = ls_header-cod_part.
        ls_alvdet-cod_sit = ls_header-cod_sit.
        ls_alvdet-dt_doc = ls_header-dt_doc.
        ls_alvdet-vl_header = ls_header-vl_doc.
        ELSE.
          CLEAR lv_vltotal.
          CONTINUE.
      ENDIF.

      READ TABLE gt_item INTO ls_proximo INDEX lv_tabix + 1.

      IF ls_proximo-num_doc <> ls_item-num_doc OR sy-subrc <> 0.
        ls_alvdet-soma_it = lv_vltotal.
        APPEND ls_alvdet TO lt_aux.
        " jogar pra auxiliar e zerar a variavel
        CLEAR lv_vltotal.
      ENDIF.

      APPEND ls_alvdet TO gt_alv_i.

      CLEAR ls_item.

    ENDLOOP.


    LOOP AT lt_aux ASSIGNING FIELD-SYMBOL(<fs_aux>).
      LOOP AT gt_alv_i ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE num_doc = <fs_aux>-num_doc.
        <fs_item>-soma_it = <fs_aux>-soma_it.
        <fs_item>-dif_calc = <fs_item>-vl_header - <fs_item>-soma_it.
        IF <fs_item>-dif_calc < 0.
          <fs_item>-dif_calc = <fs_item>-dif_calc * -1.
        ENDIF.
        IF <fs_item>-dif_calc > p_toler.
           <fs_item>-status_rel = lc_info2.
           <fs_item>-obs = lc_msg2.

          APPEND <fs_item> to lt_itens_diverg.

        ENDIF.



      ENDLOOP.
    ENDLOOP.

    PERFORM exibicao_alv USING lt_itens_diverg.

  ENDIF.

ENDFORM.


FORM sem_relacao.

  CONSTANTS:
    lc_info3 TYPE string VALUE 'Header sem item',
    lc_msg3  TYPE string VALUE 'Existe Header, mas sem Item correspondente.',

    lc_info4 TYPE string VALUE 'Item sem header',
    lc_msg4  TYPE string VALUE 'Existe Item, mas sem Header correspondente.'.

  DATA: lt_aux TYPE TABLE OF zst_compalv_i.

  DATA:
    ls_header  TYPE ztb_c100_ff,
    ls_item    TYPE ztb_c170_ff,
    ls_alvres  TYPE zst_resalv_i,
    ls_alvdet  TYPE zst_compalv_i,
    ls_proximo TYPE ztb_c170_ff.

  DATA: lv_vltotal  TYPE zst_compalv_i-dif_calc.

  SORT gt_header BY num_doc.
  SORT gt_item   BY num_doc num_item.

  IF p_resu = abap_true. "se a opção de relatorio resumido esta selecionada:

    LOOP AT gt_header INTO ls_header.

      CLEAR ls_alvres.
      "dados que precisa na resumida
      ls_alvres-num_doc = ls_header-num_doc.
      ls_alvres-dt_doc = ls_header-dt_doc.
      ls_alvres-cod_part = ls_header-cod_part.
      ls_alvres-cod_mod = ls_header-cod_mod.
      ls_alvres-cod_sit = ls_header-cod_sit.
      ls_alvres-vl_total = ls_header-vl_doc.
*      ls_alvres-quant
*      ls_alvres-soma_it
*      ls_alvres-dif_calc
*      ls_alvres-status_rel
*      ls_alvres-obs


      READ TABLE gt_item TRANSPORTING NO FIELDS
      WITH KEY num_doc = ls_header-num_doc
      BINARY SEARCH.

      IF sy-subrc = 0.

      ELSE.
        "header sem item *****
        ls_alvres-quant = 0.
        ls_alvres-soma_it = 0.
        ls_alvres-dif_calc = ls_alvres-vl_total.
        ls_alvres-status_rel = lc_info3.
        ls_alvres-obs = lc_msg3.

        APPEND ls_alvres TO gt_alv_h.

      ENDIF.

    ENDLOOP.

    PERFORM exibicao_alv USING gt_alv_h.

  ELSE.  " relatorio completo


    DATA: lv_tabix TYPE sy-tabix.
    LOOP AT gt_item INTO ls_item.

      lv_tabix = sy-tabix.
      CLEAR ls_alvdet.


      READ TABLE gt_header INTO ls_header
      WITH KEY num_doc = ls_item-num_doc
      BINARY SEARCH.


      IF sy-subrc <> 0.

        ls_alvdet = CORRESPONDING #( ls_item ). "isso faz igual o dos de baixo só q melhor, tipo, já pega os igual
        ls_alvdet-quant = ls_item-qtd.
        ls_alvdet-unidade = ls_item-unid.

        lv_vltotal += ls_alvdet-vl_item.


        ls_alvdet-vl_header = 0.
        ls_alvdet-status_rel = lc_info4.
        ls_alvdet-obs = lc_msg4.
      ELSE.
        CONTINUE.
      ENDIF.

      READ TABLE gt_item INTO ls_proximo INDEX lv_tabix + 1.

      IF ls_proximo-num_doc <> ls_item-num_doc OR sy-subrc <> 0.
        ls_alvdet-soma_it = lv_vltotal.
        APPEND ls_alvdet TO lt_aux.
        " jogar pra auxiliar e zerar a variavel
        CLEAR lv_vltotal.
      ENDIF.

      APPEND ls_alvdet TO gt_alv_i.

      CLEAR ls_item.

    ENDLOOP.


    LOOP AT lt_aux ASSIGNING FIELD-SYMBOL(<fs_aux>).
      LOOP AT gt_alv_i ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE num_doc = <fs_aux>-num_doc.
        <fs_item>-soma_it = <fs_aux>-soma_it.


        <fs_item>-dif_calc = <fs_item>-vl_header - <fs_item>-soma_it.

        IF <fs_item>-dif_calc < 0.
          <fs_item>-dif_calc = <fs_item>-dif_calc * -1.
        ENDIF.

      ENDLOOP.
    ENDLOOP.

    PERFORM exibicao_alv USING gt_alv_i.

  ENDIF.

*
ENDFORM.








FORM cruzamento.

  CONSTANTS:
    lc_info1 TYPE string VALUE 'Casado',
    lc_msg1  TYPE string VALUE 'Header e Item correspondente: Valores dentro da tolerância definida.',

    lc_info2 TYPE string VALUE 'Divergente',
    lc_msg2  TYPE string VALUE 'Header e Item correspondente: Valor total H diferente da soma de I, considerândo tolerância.',

    lc_info3 TYPE string VALUE 'Header sem item',
    lc_msg3  TYPE string VALUE 'Existe Header, mas sem Item correspondente.',

    lc_info4 TYPE string VALUE 'Item sem header',
    lc_msg4  TYPE string VALUE 'Existe Item, mas sem Header correspondente.'.

  DATA: lt_aux TYPE TABLE OF zst_compalv_i.

  DATA:
    ls_header  TYPE ztb_c100_ff,
    ls_item    TYPE ztb_c170_ff,
    ls_alvres  TYPE zst_resalv_i,
    ls_alvdet  TYPE zst_compalv_i,
    ls_proximo TYPE ztb_c170_ff.

  DATA: lv_vltotal  TYPE zst_compalv_i-dif_calc.

  SORT gt_header BY num_doc.
  SORT gt_item   BY num_doc num_item.

  IF p_resu = abap_true. "se a opção de relatorio resumido esta selecionada:

    LOOP AT gt_header INTO ls_header.

      CLEAR ls_alvres.
      "dados que precisa na resumida
      ls_alvres-num_doc = ls_header-num_doc.
      ls_alvres-dt_doc = ls_header-dt_doc.
      ls_alvres-cod_part = ls_header-cod_part.
      ls_alvres-cod_mod = ls_header-cod_mod.
      ls_alvres-cod_sit = ls_header-cod_sit.
      ls_alvres-vl_total = ls_header-vl_doc.
*      ls_alvres-quant
*      ls_alvres-soma_it
*      ls_alvres-dif_calc
*      ls_alvres-status_rel
*      ls_alvres-obs


      READ TABLE gt_item TRANSPORTING NO FIELDS
      WITH KEY num_doc = ls_header-num_doc
      BINARY SEARCH.

      IF sy-subrc = 0.
        LOOP AT gt_item INTO ls_item WHERE num_doc = ls_header-num_doc.
          ls_alvres-quant = ls_alvres-quant + 1. "tipo o ++
          ls_alvres-soma_it = ls_alvres-soma_it + ls_item-vl_item. "p soma dos itens
        ENDLOOP.
        ls_alvres-dif_calc = ls_alvres-vl_total  - ls_alvres-soma_it.

        IF ls_alvres-dif_calc < 0.
          ls_alvres-dif_calc = ls_alvres-dif_calc * ( - 1 ). "pq pode dar negativo ai arruma o sinal

        ENDIF.


        IF ls_alvres-dif_calc <= p_toler. "casado *****
          ls_alvres-status_rel = lc_info1.
          ls_alvres-obs = lc_msg1.
        ELSE."divergente (divorciado) *****
          ls_alvres-status_rel = lc_info2.
          ls_alvres-obs = lc_msg2.
        ENDIF.

      ELSE.
        "header sem item *****
        ls_alvres-quant = 0.
        ls_alvres-soma_it = 0.
        ls_alvres-dif_calc = ls_alvres-vl_total.
        ls_alvres-status_rel = lc_info3.
        ls_alvres-obs = lc_msg3.

      ENDIF.

      APPEND ls_alvres TO gt_alv_h.

    ENDLOOP.

    PERFORM exibicao_alv USING gt_alv_h.

  ELSE.  " relatorio completo


    DATA: lv_tabix TYPE sy-tabix.
    LOOP AT gt_item INTO ls_item.

      lv_tabix = sy-tabix.
      CLEAR ls_alvdet.

      ls_alvdet = CORRESPONDING #( ls_item ). "isso faz igual o dos de baixo só q melhor, tipo, já pega os igual
      ls_alvdet-quant = ls_item-qtd.
      ls_alvdet-unidade = ls_item-unid.

      lv_vltotal += ls_alvdet-vl_item.

      READ TABLE gt_header INTO ls_header
      WITH KEY num_doc = ls_item-num_doc
      BINARY SEARCH.
      IF sy-subrc = 0. "se ele é 0 ele pega oq ele precisa (dados do header)
        ls_alvdet-cod_mod = ls_header-cod_mod.
        ls_alvdet-cod_part = ls_header-cod_part.
        ls_alvdet-cod_sit = ls_header-cod_sit.
        ls_alvdet-dt_doc = ls_header-dt_doc.
        ls_alvdet-vl_header = ls_header-vl_doc.

      ELSE. "se nao. ele vai ser I sem H
        ls_alvdet-vl_header = 0.
        ls_alvdet-status_rel = lc_info4.
        ls_alvdet-obs = lc_msg4.
      ENDIF.

      READ TABLE gt_item INTO ls_proximo INDEX lv_tabix + 1.

      IF ls_proximo-num_doc <> ls_item-num_doc OR sy-subrc <> 0.
        ls_alvdet-soma_it = lv_vltotal.
        APPEND ls_alvdet TO lt_aux.
        " jogar pra auxiliar e zerar a variavel
        CLEAR lv_vltotal.
      ENDIF.

      APPEND ls_alvdet TO gt_alv_i.

      CLEAR ls_item.

    ENDLOOP.


    LOOP AT lt_aux ASSIGNING FIELD-SYMBOL(<fs_aux>).
      LOOP AT gt_alv_i ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE num_doc = <fs_aux>-num_doc.
        <fs_item>-soma_it = <fs_aux>-soma_it.


        <fs_item>-dif_calc = <fs_item>-vl_header - <fs_item>-soma_it.

        IF <fs_item>-dif_calc < 0.
          <fs_item>-dif_calc = <fs_item>-dif_calc * -1.
        ENDIF.

        IF <fs_item>-dif_calc <= p_toler AND <fs_item>-status_rel <> lc_info4. "se menor ou igual a tolerancia, casado
          <fs_item>-status_rel = lc_info1.
          <fs_item>-obs = lc_msg1.

        ELSEIF <fs_item>-status_rel <> lc_info4 . "se for maior que a tolerancia, divergente (divorciado)
          <fs_item>-status_rel = lc_info2.
          <fs_item>-obs = lc_msg2.
        ENDIF.

      ENDLOOP.
    ENDLOOP.

    PERFORM exibicao_alv USING gt_alv_i.

  ENDIF.

*
ENDFORM.


FORM execute.

  PERFORM pega_dados.
  IF p_geral = abap_true.
    PERFORM cruzamento.
  ELSEIF p_casad = abap_true.
    PERFORM apenas_casados.
  ELSEIF p_diver = abap_true.
    PERFORM apenas_divergentes.
  ELSEIF p_s_rel = abap_true.
    PERFORM sem_relacao.
  ENDIF.



ENDFORM.
