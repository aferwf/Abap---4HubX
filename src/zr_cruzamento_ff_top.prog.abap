*&---------------------------------------------------------------------*
*& Include          ZR_CRUZAMENTO_FF_TOP
*&---------------------------------------------------------------------*
TABLES: ztb_c100_ff,
        ztb_c170_ff.

DATA: go_salva TYPE REF TO cl_salv_table.

DATA: gt_header TYPE TABLE OF ztb_c100_ff,
      gt_item   TYPE TABLE OF ztb_c170_ff,
      gt_alv_h  TYPE TABLE OF zst_resalv_i,
      gt_alv_i  TYPE TABLE OF zst_compalv_i.



SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-001. "modo do relatorio
  PARAMETERS: p_resu RADIOBUTTON GROUP gr1 DEFAULT 'X',
              p_detl RADIOBUTTON GROUP gr1.
SELECTION-SCREEN END OF BLOCK b01.
"for mais ou menos q nem o type

*tipos de arquivos mostrados na alv
SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE TEXT-002. "geral
  SELECT-OPTIONS: s_numdc FOR ztb_c100_ff-num_doc.
       PARAMETERS: p_toler type ztb_c100_ff-vl_doc DEFAULT 100.

       PARAMETERS: p_geral RADIOBUTTON GROUP gr2 DEFAULT 'X',
                   p_casad RADIOBUTTON GROUP gr2,
                   p_diver RADIOBUTTON GROUP gr2,
                   p_s_rel RADIOBUTTON GROUP gr2.
SELECTION-SCREEN END OF BLOCK b02.

*oq é da header
SELECTION-SCREEN BEGIN OF BLOCK b03 WITH FRAME TITLE TEXT-003. "header
  SELECT-OPTIONS:
                  s_data   FOR ztb_c100_ff-dt_doc,
                  s_parcro FOR ztb_c100_ff-cod_part,
                  s_modelo FOR ztb_c100_ff-cod_mod,
                  s_sitdoc FOR ztb_c100_ff-cod_sit.
SELECTION-SCREEN END OF BLOCK b03.

*oq é da item
SELECTION-SCREEN BEGIN OF BLOCK b04 WITH FRAME TITLE TEXT-004. "item
  SELECT-OPTIONS: s_cfop   FOR ztb_c170_ff-cfop,
                  s_mtrial FOR ztb_c170_ff-num_item,
                  s_csticm FOR ztb_c170_ff-cst_icms.
SELECTION-SCREEN END OF BLOCK b04.


*status relacionamento: dependente e tal
