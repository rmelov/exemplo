CREATE OR REPLACE FUNCTION fn_DesmembrarCursoInstituicaoID(
    p_curso_instituicao_id UUID,
    OUT o_curso_id UUID,
    OUT o_instituicao_id UUID
) AS $$
BEGIN
    PERFORM fn_ValidarCursoInstituicaoID(p_curso_instituicao_id);

    SELECT
        ID_CURSO,
        ID_INSTITUICAO 
    INTO
        o_curso_id,
        o_instituicao_id
    FROM
        CURSO_INSTITUICAO
    WHERE
        ID_CURSO_INSTITUICAO = p_curso_instituicao_id;

    IF o_curso_id IS NULL OR o_instituicao_id IS NULL THEN
        RAISE EXCEPTION 'Houve erro ao localizar Curso e Instituição.';
    END IF;
END;
$$ LANGUAGE plpgsql STABLE;