create or replace procedure PRCD_EXPORT_EXCEL_RESULTADO_CONSULTAS
IS
        l_context apex_exec.t_context; 
        l_export  apex_data_export.t_export;
BEGIN
    l_context := apex_exec.open_query_context(
        p_location    => apex_exec.c_location_local_db,
        p_sql_query   => 'select * from CNPJ_ESTABELECIMENTO' );

    l_export := apex_data_export.export (
                        p_context   => l_context,
                        p_format    => apex_data_export.c_format_xlsx,
                        p_file_name => 'CONSULTA_RECEITAWS_SINTEGRA_' || to_char(sysdate,'DDMMYYYYHH24MI'));

    apex_exec.close( l_context );

    apex_data_export.download( p_export => l_export );

    EXCEPTION
        when others THEN
            apex_exec.close( l_context );
            raise;
    END;
/