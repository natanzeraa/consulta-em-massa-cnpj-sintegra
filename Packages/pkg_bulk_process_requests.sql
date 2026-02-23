create or replace package PKG_BULK_PROCESS_REQUESTS as

    procedure executar_fluxo(p_file_name IN VARCHAR2);

end PKG_BULK_PROCESS_REQUESTS;
/