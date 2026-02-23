create or replace PROCEDURE PRCD_GERA_LOTE IS
BEGIN

   INSERT INTO cnpj_lote (cnpj, status)
   SELECT DISTINCT
          REGEXP_REPLACE(cnpj, '[^0-9]'),
          'PENDENTE'
   FROM stg_cnpj_excel s
   WHERE s.cnpj IS NOT NULL
   AND NOT EXISTS (
       SELECT 1
       FROM cnpj_lote l
       WHERE l.cnpj = REGEXP_REPLACE(s.cnpj, '[^0-9]')
   );

   COMMIT;

END;
/