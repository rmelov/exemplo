CREATE OR REPLACE FUNCTION fn_ValidarRA(
    p_instituicao_id UUID,
    p_ra TEXT
) RETURNS VOID AS $$
DECLARE
    v_mascara TEXT;
    v_min INT;
    v_max INT;
BEGIN

    IF p_ra IS NULL OR length(trim(p_ra)) = 0 THEN
        RAISE EXCEPTION 'RA não pode estar vazio.';
    END IF;

    IF length(trim(p_ra)) > 100 THEN
        RAISE EXCEPTION 'Caracteres excedidos em RA.';
    END IF;


    SELECT 
        RA_MASCARA, 
        RA_QUANTIDADE_MIN_CARACTERES, 
        RA_QUANTIDADE_MAX_CARACTERES
    INTO 
        v_mascara, v_min, v_max
    FROM 
        INSTITUICAO
    WHERE 
        ID_INSTITUICAO = p_instituicao_id;


    IF v_mascara IS NOT NULL AND p_ra !~ v_mascara THEN
        RAISE EXCEPTION 'Revise o formato do RA para sua instituição.';
    END IF;


    IF length(p_ra) NOT BETWEEN COALESCE(v_min, 0) AND COALESCE(v_max, 99) THEN
        RAISE EXCEPTION 'Houve um equívoco de caracteres em RA.';
    END IF;


    IF EXISTS(
        SELECT
            1 
        FROM
            DISCENTE_CURSO_INSTITUICAO dci
        JOIN
            CURSO_INSTITUICAO ci
        ON
            dci.ID_CURSO_INSTITUICAO = ci.ID_CURSO_INSTITUICAO
        WHERE
            dci.RA_DISCENTE = p_ra 
        AND
            ci.ID_INSTITUICAO = p_instituicao_id
    ) THEN
        RAISE EXCEPTION 'RA já cadastrado anteriormente nesta Instituição.';
    END IF;
END;
$$ LANGUAGE plpgsql STABLE;