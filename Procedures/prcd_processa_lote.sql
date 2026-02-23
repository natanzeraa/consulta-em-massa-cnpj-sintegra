create or replace PROCEDURE PRCD_PROCESSA_LOTE IS

    v_erro VARCHAR2(4000);

BEGIN

    FOR r IN (
        SELECT id, cnpj
        FROM cnpj_lote
        WHERE status = 'PENDENTE'
        ORDER BY id
    )
    LOOP

        BEGIN

            prcd_consulta_receitaws(
                SYS.ODCIVARCHAR2LIST(r.cnpj)
            );

            prcd_consulta_sintegra(
                SYS.ODCIVARCHAR2LIST(r.cnpj)
            );

            UPDATE cnpj_lote
            SET status = 'PROCESSADO',
                data_processo = SYSDATE
            WHERE id = r.id;

            COMMIT;

        EXCEPTION
            WHEN OTHERS THEN

                v_erro := SUBSTR(
                              DBMS_UTILITY.FORMAT_ERROR_STACK 
                              || ' - ' ||
                              DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                              1,
                              4000
                          );

                UPDATE cnpj_lote
                SET status = 'ERRO',
                    erro   = v_erro
                WHERE id = r.id;

                COMMIT;

        END;

        DBMS_SESSION.SLEEP(6);

    END LOOP;

END;
/