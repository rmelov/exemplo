CREATE OR REPLACE FUNCTION fn_ValidarCursoInstituicaoID(
    p_cursoInstituicaoId UUID
) RETURNS VOID AS $$
BEGIN
    IF p_cursoInstituicaoId IS NULL THEN
        RAISE EXCEPTION 'Identificação do vínculo Curso-Instituição é obrigatória.';
    END IF;

    IF NOT EXISTS (
        SELECT
            1 
        FROM
            CURSO_INSTITUICAO 
        WHERE
            ID_CURSO_INSTITUICAO = p_cursoInstituicaoId
    )
    THEN
        RAISE EXCEPTION 'Erro ao localizar vínculo Curso-Instituição (ID inexistente).';
    END IF;
END;
$$ LANGUAGE plpgsql STABLE;