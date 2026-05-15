*&---------------------------------------------------------------------*
*& Report ZR_UPLOAD_EXCEL2_FF
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zr_upload_excel2_ff.

INCLUDE zr_upload_excel2_ff_top.
INCLUDE zr_upload_excel2_ff_f01.



AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_caminh. "quadradinho de ajuda de pesquisa
  PERFORM abre_janela_p_pegar_o_csv.

START-OF-SELECTION.

  PERFORM execute.
