create or replace PROCEDURE PRCD_GERA_STG(
    l_file_name IN VARCHAR2
) IS
    l_file apex_application_temp_files%ROWTYPE;
BEGIN
    EXECUTE IMMEDIATE 'TRUNCATE TABLE stg_cnpj_excel';

    SELECT *
    INTO l_file
    FROM apex_application_temp_files
    WHERE name = l_file_name;

    FOR rec IN (
        SELECT *
        FROM TABLE(
            apex_data_parser.parse(
                p_content   => l_file.blob_content,
                p_file_name => l_file.filename
            )
        )
    )
    LOOP
        INSERT INTO STG_CNPJ_EXCEL (CNPJ)
        VALUES (
            REGEXP_REPLACE(rec.col001, '[^0-9]', '')
        );
    END LOOP;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Arquivo recebido: ' || l_file_name);
    apex_debug.message('Arquivo recebido: %s', l_file_name);
    apex_debug.message('Arquivo encontrado na temp table');

END;
/