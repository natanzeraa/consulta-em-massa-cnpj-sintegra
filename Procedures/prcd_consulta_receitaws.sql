create or replace PROCEDURE prcd_consulta_receitaws (
    p_cnpjs IN SYS.ODCIVARCHAR2LIST
) IS

    l_receita   CLOB;

    -- ESTABELECIMENTO
    V_CNPJ                        VARCHAR2(4000);
    V_RAZAO_SOCIAL                VARCHAR2(4000);
    V_PORTE_CODIGO                VARCHAR2(4000);
    V_PORTE                       VARCHAR2(4000);
    V_CAPITAL_SOCIAL              VARCHAR2(4000);
    V_NATUREZA_JURIDICA_CODIGO    VARCHAR2(4000);
    V_NATUREZA_JURIDICA           VARCHAR2(4000);
    V_ENTE_FEDERATIVO             VARCHAR2(4000);
    V_TIPO_ESTABELECIMENTO        VARCHAR2(4000);
    V_DATA_ABERTURA               VARCHAR2(4000);
    V_LOGRADOURO                  VARCHAR2(4000);
    V_NUMERO                      VARCHAR2(4000);
    V_COMPLEMENTO                 VARCHAR2(4000);
    V_BAIRRO                      VARCHAR2(4000);
    V_CIDADE                      VARCHAR2(4000);
    V_ESTADO                      VARCHAR2(4000);
    V_CEP                         VARCHAR2(4000);
    V_PAIS_CODIGO                 VARCHAR2(4000);
    V_PAIS                        VARCHAR2(4000);
    V_CNAE_PRINCIPAL_CODIGO       VARCHAR2(4000);
    V_CNAE_PRINCIPAL_DESCRICAO    VARCHAR2(4000);
    V_ULTIMA_ATUALIZACAO          VARCHAR2(4000);
    V_DATA_CARGA                  VARCHAR2(4000);

    -- ATIVIDADE
    V_PRINCIPAL                   VARCHAR2(4000);
    V_CNAE_CODIGO                 VARCHAR2(4000);
    V_CNAE_DESCRICAO              VARCHAR2(4000);

    -- SOCIO
    V_DATA_ENTRADA                  VARCHAR2(4000);
    V_TIPO                          VARCHAR2(4000);
    V_NOME                          VARCHAR2(4000);
    V_CPF_CNPJ                      VARCHAR2(4000);
    V_FAIXA_ETARIA                  VARCHAR2(4000);
    V_QUALIFICACAO_CODIGO           VARCHAR2(4000);
    V_QUALIFICACAO                  VARCHAR2(4000);
    V_REPRESENTANTE_NOME            VARCHAR2(4000);
    V_REPRESENTANTE_CPF             VARCHAR2(4000);
    V_REPRESENTANTE_QUALIF_CODIGO   VARCHAR2(4000);
    V_REPRESENTANTE_QUALIFICACAO    VARCHAR2(4000);

BEGIN

    FOR i IN 1 .. p_cnpjs.COUNT LOOP

        BEGIN

            l_receita := apex_web_service.make_rest_request(
                p_url                   => 'https://www.receitaws.com.br/v1/cnpj/' 
                                            || p_cnpjs(i) 
                                            || '/days/120'
                                            ,
                p_http_method           => 'GET',
                p_credential_static_id  => 'receitaws_token',
                p_transfer_timeout      => 30
            );

            IF apex_web_service.g_status_code = 429 THEN
               DBMS_OUTPUT.PUT_LINE('Rate limit atingido. Aguardando 5 segundos...');
               apex_util.pause(60);
               CONTINUE;
            END IF;

            IF apex_web_service.g_status_code = 402 THEN
                DBMS_OUTPUT.PUT_LINE('Limite de consulta excedido');
                EXIT;
            END IF;

            IF apex_web_service.g_status_code = 504 THEN
                DBMS_OUTPUT.PUT_LINE('Timeout na ReceitaWS');
                CONTINUE;
            END IF;

            IF apex_web_service.g_status_code != 200 THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | ERRO RECEITA HTTP: ' || apex_web_service.g_status_code);
                CONTINUE;
            END IF;

            apex_json.parse(l_receita);

            --------------------------------------
            -- CNPJ_ESTABELECIMENTO
            --------------------------------------
            V_CNPJ                     := REGEXP_REPLACE(apex_json.get_varchar2('cnpj'),'[^0-9]');
            V_RAZAO_SOCIAL             := apex_json.get_varchar2('nome');
            V_PORTE_CODIGO             := apex_json.get_varchar2('porte');
            V_PORTE                    := apex_json.get_varchar2('porte');
            V_CAPITAL_SOCIAL           := apex_json.get_varchar2('capital_social');
            V_NATUREZA_JURIDICA_CODIGO := apex_json.get_varchar2('natureza_juridica');
            V_NATUREZA_JURIDICA        := apex_json.get_varchar2('natureza_juridica');
            V_ENTE_FEDERATIVO          := apex_json.get_varchar2('ente_federativo_responsavel');
            V_TIPO_ESTABELECIMENTO     := apex_json.get_varchar2('tipo');
            V_DATA_ABERTURA            := apex_json.get_varchar2('abertura');
            V_LOGRADOURO               := apex_json.get_varchar2('logradouro');
            V_NUMERO                   := apex_json.get_varchar2('numero');
            V_COMPLEMENTO              := apex_json.get_varchar2('complemento');
            V_BAIRRO                   := apex_json.get_varchar2('bairro');
            V_CIDADE                   := apex_json.get_varchar2('municipio');
            V_ESTADO                   := apex_json.get_varchar2('uf');
            V_CEP                      := apex_json.get_varchar2('cep');
            V_PAIS_CODIGO              := '1058'; -- Brasil (padrão BACEN)
            V_PAIS                     := 'BRASIL';
            V_CNAE_PRINCIPAL_CODIGO    := apex_json.get_varchar2('atividade_principal[1].code');
            V_CNAE_PRINCIPAL_DESCRICAO := apex_json.get_varchar2('atividade_principal[1].text');
            V_ULTIMA_ATUALIZACAO       := apex_json.get_varchar2('ultima_atualizacao');

            MERGE INTO CNPJ_ESTABELECIMENTO T
            USING DUAL
            ON (T.CNPJ = V_CNPJ)
            WHEN MATCHED THEN
                UPDATE SET
                    T.RAZAO_SOCIAL              = V_RAZAO_SOCIAL,
                    T.PORTE_CODIGO              = V_PORTE_CODIGO,
                    T.PORTE                     = V_PORTE,
                    T.CAPITAL_SOCIAL            = TO_NUMBER(REPLACE(V_CAPITAL_SOCIAL,'.','')),
                    T.NATUREZA_JURIDICA_CODIGO  = V_NATUREZA_JURIDICA_CODIGO,
                    T.NATUREZA_JURIDICA         = V_NATUREZA_JURIDICA,
                    T.ENTE_FEDERATIVO           = V_ENTE_FEDERATIVO,
                    T.TIPO_ESTABELECIMENTO      = V_TIPO_ESTABELECIMENTO,
                    T.DATA_ABERTURA             = CASE 
                                                     WHEN V_DATA_ABERTURA IS NOT NULL 
                                                     THEN TO_DATE(V_DATA_ABERTURA,'DD/MM/YYYY')
                                                  END,
                    T.LOGRADOURO                = V_LOGRADOURO,
                    T.NUMERO                    = V_NUMERO,
                    T.COMPLEMENTO               = V_COMPLEMENTO,
                    T.BAIRRO                    = V_BAIRRO,
                    T.CIDADE                    = V_CIDADE,
                    T.ESTADO                    = V_ESTADO,
                    T.CEP                       = V_CEP,
                    T.PAIS_CODIGO               = V_PAIS_CODIGO,
                    T.PAIS                      = V_PAIS,
                    T.CNAE_PRINCIPAL_CODIGO     = V_CNAE_PRINCIPAL_CODIGO,
                    T.CNAE_PRINCIPAL_DESCRICAO  = V_CNAE_PRINCIPAL_DESCRICAO,
                    T.ULTIMA_ATUALIZACAO        = CASE 
                                                     WHEN V_ULTIMA_ATUALIZACAO IS NOT NULL 
                                                     THEN TO_DATE(SUBSTR(V_ULTIMA_ATUALIZACAO,1,10),'YYYY-MM-DD')
                                                  END,
                    T.DATA_CARGA                = SYSDATE

            WHEN NOT MATCHED THEN
                INSERT (
                    CNPJ,
                    RAZAO_SOCIAL,
                    PORTE_CODIGO,
                    PORTE,
                    CAPITAL_SOCIAL,
                    NATUREZA_JURIDICA_CODIGO,
                    NATUREZA_JURIDICA,
                    ENTE_FEDERATIVO,
                    TIPO_ESTABELECIMENTO,
                    DATA_ABERTURA,
                    LOGRADOURO,
                    NUMERO,
                    COMPLEMENTO,
                    BAIRRO,
                    CIDADE,
                    ESTADO,
                    CEP,
                    PAIS_CODIGO,
                    PAIS,
                    CNAE_PRINCIPAL_CODIGO,
                    CNAE_PRINCIPAL_DESCRICAO,
                    ULTIMA_ATUALIZACAO,
                    DATA_CARGA
                )
                VALUES (
                    V_CNPJ,
                    V_RAZAO_SOCIAL,
                    V_PORTE_CODIGO,
                    V_PORTE,
                    TO_NUMBER(REPLACE(V_CAPITAL_SOCIAL,'.','')),
                    V_NATUREZA_JURIDICA_CODIGO,
                    V_NATUREZA_JURIDICA,
                    V_ENTE_FEDERATIVO,
                    V_TIPO_ESTABELECIMENTO,
                    CASE 
                       WHEN V_DATA_ABERTURA IS NOT NULL 
                       THEN TO_DATE(V_DATA_ABERTURA,'DD/MM/YYYY')
                    END,
                    V_LOGRADOURO,
                    V_NUMERO,
                    V_COMPLEMENTO,
                    V_BAIRRO,
                    V_CIDADE,
                    V_ESTADO,
                    V_CEP,
                    V_PAIS_CODIGO,
                    V_PAIS,
                    V_CNAE_PRINCIPAL_CODIGO,
                    V_CNAE_PRINCIPAL_DESCRICAO,
                    CASE 
                       WHEN V_ULTIMA_ATUALIZACAO IS NOT NULL 
                       THEN TO_DATE(SUBSTR(V_ULTIMA_ATUALIZACAO,1,10),'YYYY-MM-DD')
                    END,
                    SYSDATE
                );

                
            --------------------------------------
            -- CNPJ_ATIVIDADE
            --------------------------------------
            DELETE FROM CNPJ_ATIVIDADE
            WHERE CNPJ = V_CNPJ;

            V_PRINCIPAL := 'S';
            V_CNAE_CODIGO := apex_json.get_varchar2('atividade_principal[1].code');
            V_CNAE_DESCRICAO := apex_json.get_varchar2('atividade_principal[1].text');

            INSERT INTO CNPJ_ATIVIDADE (
                CNPJ,
                PRINCIPAL,
                CNAE_CODIGO,
                CNAE_DESCRICAO,
                ULTIMA_ATUALIZACAO
            )
            VALUES (
                V_CNPJ,
                V_PRINCIPAL,
                V_CNAE_CODIGO,
                V_CNAE_DESCRICAO,
                CASE 
                   WHEN V_ULTIMA_ATUALIZACAO IS NOT NULL 
                   THEN TO_DATE(SUBSTR(V_ULTIMA_ATUALIZACAO,1,10),'YYYY-MM-DD')
                END
            );

            DECLARE
                l_count NUMBER;
            BEGIN
                l_count := apex_json.get_count('atividades_secundarias');

                FOR j IN 1 .. l_count LOOP

                    INSERT INTO CNPJ_ATIVIDADE (
                        CNPJ,
                        PRINCIPAL,
                        CNAE_CODIGO,
                        CNAE_DESCRICAO,
                        ULTIMA_ATUALIZACAO
                    )
                    VALUES (
                        V_CNPJ,
                        'N',
                        apex_json.get_varchar2('atividades_secundarias[%d].code', j),
                        apex_json.get_varchar2('atividades_secundarias[%d].text', j),
                        CASE 
                           WHEN V_ULTIMA_ATUALIZACAO IS NOT NULL 
                           THEN TO_DATE(SUBSTR(V_ULTIMA_ATUALIZACAO,1,10),'YYYY-MM-DD')
                        END
                    );

                END LOOP;
            END;

            --------------------------------------
            -- CNPJ_SOCIO
            --------------------------------------
            DELETE FROM CNPJ_SOCIO
            WHERE CNPJ = V_CNPJ;

            DECLARE
                l_count NUMBER;
            BEGIN
                l_count := apex_json.get_count('qsa');

                FOR j IN 1 .. l_count LOOP

                    V_DATA_ENTRADA               := apex_json.get_varchar2('qsa[%d].data_entrada_sociedade', j);
                    V_TIPO                       := apex_json.get_varchar2('qsa[%d].tipo', j);
                    V_NOME                       := apex_json.get_varchar2('qsa[%d].nome', j);
                    V_CPF_CNPJ                   := apex_json.get_varchar2('qsa[%d].cpf_cnpj_socio', j);
                    V_FAIXA_ETARIA               := apex_json.get_varchar2('qsa[%d].faixa_etaria', j);
                    V_QUALIFICACAO_CODIGO        := apex_json.get_varchar2('qsa[%d].qualificacao_socio_codigo', j);
                    V_QUALIFICACAO               := apex_json.get_varchar2('qsa[%d].qualificacao_socio', j);
                    V_REPRESENTANTE_NOME         := apex_json.get_varchar2('qsa[%d].nome_representante', j);
                    V_REPRESENTANTE_CPF          := apex_json.get_varchar2('qsa[%d].cpf_representante', j);
                    V_REPRESENTANTE_QUALIF_CODIGO:= apex_json.get_varchar2('qsa[%d].qualificacao_representante_codigo', j);
                    V_REPRESENTANTE_QUALIFICACAO := apex_json.get_varchar2('qsa[%d].qualificacao_representante', j);

                    INSERT INTO CNPJ_SOCIO (
                        CNPJ,
                        DATA_ENTRADA,
                        TIPO,
                        NOME,
                        CPF_CNPJ,
                        FAIXA_ETARIA,
                        QUALIFICACAO_CODIGO,
                        QUALIFICACAO,
                        REPRESENTANTE_NOME,
                        REPRESENTANTE_CPF,
                        REPRESENTANTE_QUALIF_CODIGO,
                        REPRESENTANTE_QUALIFICACAO,
                        ULTIMA_ATUALIZACAO
                    )
                    VALUES (
                        V_CNPJ,
                        CASE 
                           WHEN V_DATA_ENTRADA IS NOT NULL 
                           THEN TO_DATE(V_DATA_ENTRADA,'DD/MM/YYYY')
                        END,
                        V_TIPO,
                        V_NOME,
                        V_CPF_CNPJ,
                        V_FAIXA_ETARIA,
                        V_QUALIFICACAO_CODIGO,
                        V_QUALIFICACAO,
                        V_REPRESENTANTE_NOME,
                        V_REPRESENTANTE_CPF,
                        V_REPRESENTANTE_QUALIF_CODIGO,
                        V_REPRESENTANTE_QUALIFICACAO,
                        CASE 
                           WHEN V_ULTIMA_ATUALIZACAO IS NOT NULL 
                           THEN TO_DATE(SUBSTR(V_ULTIMA_ATUALIZACAO,1,10),'YYYY-MM-DD')
                        END
                    );

                END LOOP;
            END;

        EXCEPTION
            WHEN UTL_HTTP.TRANSFER_TIMEOUT THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | ERRO: Timeout de transferência');

            WHEN OTHERS THEN
                DBMS_OUTPUT.PUT_LINE(p_cnpjs(i) || ' | ERRO: ' || SQLERRM);
        END;

        -- DBMS_SESSION.SLEEP(6);

    END LOOP;

END;
/