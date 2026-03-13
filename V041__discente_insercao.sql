CREATE OR REPLACE FUNCTION fn_InserirDiscente(
    p_curso_instituicao_id UUID,
    p_ra TEXT,
    p_designacao TEXT,
    p_email_institucional TEXT,
    p_slug TEXT
) RETURNS UUID AS $$
DECLARE
    v_status_id UUID;
    v_email_validado TEXT;
    v_dominio_id UUID;
    v_slug_final TEXT;
    v_discente_id UUID;
    v_email_id UUID;
    v_res RECORD;
BEGIN

    SELECT
        ID_STATUS_DISCENTE
    INTO
        v_status_id
    FROM
        PARAMETRO_HIERARQUIA
    WHERE
        DESIGNACAO_PARAMETRO = 'STATUS_DISCENTE_INICIAL';

    IF v_status_id IS NULL THEN
        RAISE EXCEPTION 'Status inicial não configurado na base de dados.';
    END IF;


    SELECT * INTO v_res FROM fn_ValidarDiscente(
        p_curso_instituicao_id, 
        p_ra, 
        p_designacao, 
        p_email_institucional, 
        p_slug
    );

    v_email_validado := v_res.o_email_validado;
    v_dominio_id := v_res.o_dominio_id;
    v_slug_final := v_res.o_slug_checado;


    SELECT
        ID_DISCENTE
    INTO
        v_discente_id 
    FROM
        DISCENTE 
    WHERE
        SLUG_DISCENTE = v_slug_final;

    IF v_discente_id IS NULL THEN
        
        INSERT INTO DISCENTE(
            DESIGNACAO_DISCENTE,
            SLUG_DISCENTE,
            ID_STATUS_DISCENTE
        )
        VALUES(
            p_designacao,
            v_slug_final,
            v_status_id
        )
        RETURNING ID_DISCENTE INTO v_discente_id;

        INSERT INTO DISCENTE_CURSO_INSTITUICAO(
            ID_DISCENTE,
            ID_CURSO_INSTITUICAO,
            RA_DISCENTE
        )
        VALUES(
            v_discente_id,
            p_curso_instituicao_id,
            p_ra
        );


        SELECT
            ID_EMAIL_INSTITUCIONAL
        INTO
            v_email_id 
        FROM
            EMAIL_INSTITUCIONAL 
        WHERE
            ENDERECO_EMAIL_INSTITUCIONAL = v_email_validado;

        IF v_email_id IS NULL THEN
            INSERT INTO EMAIL_INSTITUCIONAL(
                ENDERECO_EMAIL_INSTITUCIONAL,
                ID_DOMINIO_INSTITUCIONAL
            )
            VALUES(
                v_email_validado,
                v_dominio_id
            )
            RETURNING ID_EMAIL_INSTITUCIONAL INTO v_email_id;
        END IF;


        INSERT INTO EMAIL_INSTITUCIONAL_DISCENTE(
            ID_DISCENTE,
            ID_EMAIL_INSTITUCIONAL
        )
        VALUES(
            v_discente_id,
            v_email_id
        );

    END IF;

    RETURN v_discente_id;

END;
$$ LANGUAGE plpgsql;