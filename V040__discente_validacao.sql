CREATE OR REPLACE FUNCTION fn_ValidarDiscente(
    p_curso_instituicao_id UUID,
    p_ra TEXT,
    p_designacao TEXT,
    p_email_institucional TEXT,
    p_slug TEXT,
    OUT o_email_validado TEXT,
    OUT o_dominio_id UUID,
    OUT o_slug_checado TEXT
) AS $$
DECLARE
    v_instituicao_id UUID;
    v_curso_id UUID;
    v_slug_aux TEXT;
    v_tentativas INT := 0;
    v_res_email RECORD;
    v_res_ids RECORD;
BEGIN

    IF p_designacao IS NULL OR length(trim(p_designacao)) = 0 THEN
        RAISE EXCEPTION 'Designação não pode estar vazia.';
    END IF;

    IF length(trim(p_designacao)) > 255 THEN
        RAISE EXCEPTION 'Quantidade de caracteres excessiva em designação.';
    END IF;


    IF p_slug IS NULL OR length(trim(p_slug)) = 0 THEN
        RAISE EXCEPTION 'Slug não pode estar vazio.';
    END IF;


    SELECT *
    INTO v_res_ids
    FROM fn_DesmembrarCursoInstituicaoID(p_curso_instituicao_id);
    v_instituicao_id := v_res_ids.o_instituicao_id;


    PERFORM fn_ValidarRA(v_instituicao_id, p_ra);


    SELECT *
    INTO v_res_email
    FROM fn_ValidarEmailInstitucional(
        v_instituicao_id,
        p_email_institucional
    );
    o_email_validado := v_res_email.o_email_validado;
    o_dominio_id := v_res_email.o_id_dominio;

    o_slug_checado := lower(trim(p_slug));
    v_slug_aux := o_slug_checado;

    WHILE EXISTS(
        SELECT
            1
        FROM
            DISCENTE
        WHERE
            SLUG_DISCENTE = o_slug_checado
    )
    LOOP
        v_tentativas := v_tentativas + 1;
        
        o_slug_checado := left(v_slug_aux, 37) || floor(random() * 9000 + 1000)::text;

        IF v_tentativas > 10 THEN
            o_slug_checado := left(v_slug_aux, 30) || floor(random() * 900000 + 100000)::text;
            EXIT;
        END IF;
    END LOOP;


    IF length(trim(o_slug_checado)) > 42 THEN
        RAISE EXCEPTION 'Quantidade de caracteres excedida em slug.';
    END IF;

END;
$$ LANGUAGE plpgsql STABLE;