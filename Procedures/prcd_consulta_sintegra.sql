create or replace PROCEDURE prcd_consulta_sintegra (
    p_cnpjs IN SYS.ODCIVARCHAR2LIST
) IS

    l_sintegra          CLOB;
    l_count             NUMBER;

    v_ie                VARCHAR2(200);
    v_uf                VARCHAR2(10);
    v_situacao          VARCHAR2(100);
    v_tipo_ie           VARCHAR(1000);
    v_situacao_ie       VARCHAR(1000);
    v_data_situacao     VARCHAR(1000);
    v_regime_icms       VARCHAR(1000);
    v_situacao_cnpj     VARCHAR(1000);
    v_data_atualiz      VARCHAR(1000);

BEGIN

    DBMS_OUTPUT.PUT_LINE(
        RPAD('CNPJ',15) ||
        RPAD('UF',6) ||
        RPAD('IE',20) ||
        'SITUACAO'
    );

    DBMS_OUTPUT.PUT_LINE(RPAD('-',80,'-'));

    FOR i IN 1 .. p_cnpjs.COUNT LOOP

        BEGIN

            l_sintegra := apex_web_service.make_rest_request(
                p_url                   => 'https://www.receitaws.com.br/v1/ccc/' 
                                           || p_cnpjs(i) 
                                           || '/days/120'
                                           ,
                p_http_method           => 'GET',
                p_credential_static_id  => 'receitaws_token',
                p_transfer_timeout      => 30
            );

            IF apex_web_service.g_status_code != 200 THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | ERRO HTTP: ' || apex_web_service.g_status_code);
                CONTINUE;
            END IF;

            apex_json.parse(l_sintegra);

            IF apex_json.get_varchar2('status') != 'OK' THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | API retornou erro');
                CONTINUE;
            END IF;

            l_count := apex_json.get_count('registros');

            IF l_count = 0 THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | Sem IE encontrada');
                CONTINUE;
            END IF;

            FOR j IN 1 .. l_count LOOP

               v_uf              := apex_json.get_varchar2('registros[%d].uf', j);
               v_ie              := apex_json.get_varchar2('registros[%d].ie', j);
               v_tipo_ie         := apex_json.get_varchar2('registros[%d].tipo_ie', j);
               v_situacao_ie     := apex_json.get_varchar2('registros[%d].situacao_ie', j);
               v_data_situacao   := apex_json.get_varchar2('registros[%d].data_situacao', j);
               v_regime_icms     := apex_json.get_varchar2('registros[%d].regime_icms', j);
               v_situacao_cnpj   := apex_json.get_varchar2('registros[%d].situacao_cnpj', j);
               v_data_atualiz    := apex_json.get_varchar2('registros[%d].data_atualizacao', j);

               MERGE INTO cnpj_ie t
               USING dual
               ON (
                    t.cnpj = p_cnpjs(i)
                AND t.uf   = v_uf
                AND t.ie   = v_ie
               )
               WHEN MATCHED THEN
                  UPDATE SET
                     t.tipo_ie          = v_tipo_ie,
                     t.situacao_ie      = v_situacao_ie,
                     t.data_situacao    = CASE 
                                             WHEN v_data_situacao IS NOT NULL 
                                             THEN TO_DATE(v_data_situacao,'DD/MM/YYYY')
                                          END,
                     t.regime_icms      = v_regime_icms,
                     t.situacao_cnpj    = v_situacao_cnpj,
                     t.data_atualizacao = CASE 
                                             WHEN v_data_atualiz IS NOT NULL 
                                             THEN TO_DATE(v_data_atualiz,'DD/MM/YYYY')
                                          END,
                     t.data_carga       = SYSDATE
               WHEN NOT MATCHED THEN
                  INSERT (
                     cnpj,
                     uf,
                     ie,
                     tipo_ie,
                     situacao_ie,
                     data_situacao,
                     regime_icms,
                     situacao_cnpj,
                     data_atualizacao,
                     data_carga
                  )
                  VALUES (
                     p_cnpjs(i),
                     v_uf,
                     v_ie,
                     v_tipo_ie,
                     v_situacao_ie,
                     CASE 
                        WHEN v_data_situacao IS NOT NULL 
                        THEN TO_DATE(v_data_situacao,'DD/MM/YYYY')
                     END,
                     v_regime_icms,
                     v_situacao_cnpj,
                     CASE 
                        WHEN v_data_atualiz IS NOT NULL 
                        THEN TO_DATE(v_data_atualiz,'DD/MM/YYYY')
                     END,
                     SYSDATE
                  );

            END LOOP;

        EXCEPTION
            WHEN UTL_HTTP.TRANSFER_TIMEOUT THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | Timeout');

            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | ERRO: ' || SQLERRM);
        END;

        -- DBMS_SESSION.SLEEP(6);

    END LOOP;

END;
/