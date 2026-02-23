create or replace procedure PRCD_EXPORT_EXCEL_RESULT_REPORT
as
  v_blob BLOB;
BEGIN
  as_xlsx.clear_workbook;

  -- 🔹 Aba 1
  as_xlsx.new_sheet(
      p_sheetname => 'Estabelecimento'
  );

  as_xlsx.query2sheet(
      p_sql            => '
      SELECT 
         CE.CNPJ
        ,CE.RAZAO_SOCIAL
        ,CE.PORTE_CODIGO
        ,CE.PORTE
        ,CE.CAPITAL_SOCIAL
        ,CE.NATUREZA_JURIDICA_CODIGO
        ,CE.NATUREZA_JURIDICA
        ,CE.ENTE_FEDERATIVO
        ,CE.TIPO_ESTABELECIMENTO
        ,CE.DATA_ABERTURA
        ,CE.LOGRADOURO
        ,CE.NUMERO
        ,CE.COMPLEMENTO
        ,CE.BAIRRO
        ,CE.CIDADE
        ,CE.ESTADO
        ,CE.CEP
        ,CE.PAIS_CODIGO
        ,CE.PAIS
        ,CE.CNAE_PRINCIPAL_CODIGO
        ,CE.CNAE_PRINCIPAL_DESCRICAO
        ,CE.ULTIMA_ATUALIZACAO 
      FROM 
        CNPJ_ESTABELECIMENTO   CE
    ',
      p_column_headers => TRUE,
      p_sheet          => 1
  );
  
  -- 🔹 Aba 2
  as_xlsx.new_sheet(
      p_sheetname => 'IE'
  );

  as_xlsx.query2sheet(
      p_sql            => '
      SELECT
         CIE.CNPJ
        ,CIE.UF
        ,CIE.IE
        ,CIE.TIPO_IE
        ,CIE.SITUACAO_IE
        ,CIE.DATA_SITUACAO
        ,CIE.REGIME_ICMS
        ,CIE.SITUACAO_CNPJ
        ,CIE.DATA_ATUALIZACAO
      FROM 
         CNPJ_IE                CIE
        ,CNPJ_ESTABELECIMENTO   CES
      WHERE
        1 = 1
        AND CIE.CNPJ             = CES.CNPJ
        AND CIE.UF               = CES.ESTADO
        AND CIE.SITUACAO_IE      = ''Habilitado''
      ',
      p_column_headers => TRUE,
      p_sheet          => 2
  );

  -- 🔹 Aba 3
  as_xlsx.new_sheet(
      p_sheetname => 'Atividade'
  );

  as_xlsx.query2sheet(
      p_sql            => '
      SELECT
         CAT.CNPJ
        ,CAT.PRINCIPAL
        ,CAT.CNAE_CODIGO
        ,CAT.CNAE_DESCRICAO
        ,CAT.ULTIMA_ATUALIZACAO
      FROM
        CNPJ_ATIVIDADE CAT
      WHERE CAT.PRINCIPAL = ''S''
      ',
      p_column_headers => TRUE,
      p_sheet          => 3
  );

  -- 🔹 Aba 4
  as_xlsx.new_sheet(
      p_sheetname => 'Socio'
  );

  as_xlsx.query2sheet(
      p_sql            => '
      SELECT 
         CSO.CNPJ
        ,CSO.DATA_ENTRADA
        ,CSO.TIPO
        ,CSO.NOME
        ,CSO.CPF_CNPJ
        ,CSO.FAIXA_ETARIA
        ,CSO.PAIS_CODIGO
        ,CSO.PAIS
        ,CSO.QUALIFICACAO_CODIGO
        ,CSO.QUALIFICACAO
        ,CSO.REPRESENTANTE_NOME
        ,CSO.REPRESENTANTE_CPF
        ,CSO.REPRESENTANTE_QUALIF_CODIGO
        ,CSO.REPRESENTANTE_QUALIFICACAO
        ,CSO.ULTIMA_ATUALIZACAO
      FROM 
        CNPJ_SOCIO  CSO
      ',
      p_column_headers => TRUE,
      p_sheet          => 4
  );

  -- 🔹 Aba 5
  as_xlsx.new_sheet(
      p_sheetname => 'Lote'
  );

  as_xlsx.query2sheet(
      p_sql            => '
      SELECT 
         CLO.ID
        ,CLO.CNPJ
        ,CLO.STATUS
        ,CLO.RET_RECEITA
        ,CLO.RET_SINTEGRA
        ,CLO.ERRO
        ,CLO.DATA_PROCESSO 
      FROM 
        CNPJ_LOTE CLO
      ',
      p_column_headers => TRUE,
      p_sheet          => 5
  );

  v_blob := as_xlsx.finish;

  owa_util.mime_header(
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      FALSE
  );

  htp.p('Content-Length: ' || dbms_lob.getlength(v_blob));
  htp.p('Content-Disposition: attachment; filename="RELATORIO_CONSULTA_CNPJ_SINTEGRA_' 
                                                    || TO_CHAR(FROM_TZ(CAST(SYSDATE as timestamp), 'UTC') at time zone 'America/Sao_Paulo', 'DDMMYYYYHH24MISS') 
                                                    || '.xlsx"');
  owa_util.http_header_close;

  wpg_docload.download_file(v_blob);
  apex_application.stop_apex_engine;

END;
/