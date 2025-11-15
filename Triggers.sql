CREATE TABLE funcionarios_auditoria(
    id SERIAL PRIMARY KEY,
    funcionario_id INT,
    nome VARCHAR(255),
    cargo VARCHAR(255),
    data_insercao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION audita_funcionarios()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO funcionarios_auditoria(funcionario_id, nome, cargo)
    VALUES (NEW.cod_funcionario, NEW.nome, NEW.cargo);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_audita_funcionarios
AFTER INSERT ON funcionarios
FOR EACH ROW
EXECUTE FUNCTION audita_funcionarios();


ALTER TABLE usuarios
ADD COLUMN data_atualizacao TIMESTAMP;


CREATE OR REPLACE FUNCTION atualize_data_hora_usuarios()
RETURNS TRIGGER AS $$
BEGIN
    NEW.data_atualizacao := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER atualiza_data_hora_usuarios
BEFORE UPDATE ON usuarios
FOR EACH ROW
EXECUTE FUNCTION atualize_data_hora_usuarios();

CREATE OR REPLACE FUNCTION bloquear_exclusao_pedido()
RETURNS TRIGGER AS $$
DECLARE
    qtd_itens INTEGER;
BEGIN
    SELECT COUNT(*) INTO qtd_itens
    FROM vendas
    WHERE cod_usuario = OLD.cod_usuario
      AND cod_produto = OLD.cod_produto;

    IF qtd_itens > 0 THEN
        RAISE EXCEPTION 'Não é permitido excluir a venda. Existem itens relacionados.';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_bloquear_exclusao_pedido
BEFORE DELETE ON vendas
FOR EACH ROW
EXECUTE FUNCTION bloquear_exclusao_pedido();


DELETE FROM vendas
WHERE cod_usuario = 9711 AND cod_produto = 17;
