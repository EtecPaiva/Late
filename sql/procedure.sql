DELIMITER //

CREATE PROCEDURE inserir_cliente(
    IN p_nome VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_telefone VARCHAR(15),
    IN p_endereco VARCHAR(255),
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255)
)
BEGIN
    INSERT INTO Clientes (nome, email, telefone, endereco, username, password)
    VALUES (p_nome, p_email, p_telefone, p_endereco, p_username, p_password);
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE inserir_cliente_pf(
    IN p_cliente_id INT,
    IN p_cpf VARCHAR(14),
    IN p_data_nascimento DATE
)
BEGIN
    INSERT INTO Clientes_PF (cliente_id, cpf, data_nascimento)
    VALUES (p_cliente_id, p_cpf, p_data_nascimento);
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE inserir_cliente_pj(
    IN p_cliente_id INT,
    IN p_cnpj VARCHAR(18),
    IN p_razao_social VARCHAR(100),
    IN p_data_fundacao DATE
)
BEGIN
    INSERT INTO Clientes_PJ (cliente_id, cnpj, razao_social, data_fundacao)
    VALUES (p_cliente_id, p_cnpj, p_razao_social, p_data_fundacao);
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE criar_conta(
    IN p_cliente_id INT,
    IN p_tipo_conta ENUM('corrente', 'poupanca'),
    IN p_saldo DECIMAL(15, 2),
    IN p_limite DECIMAL(15, 2),
    IN p_status ENUM('ativa', 'inativa')
)
BEGIN
    INSERT INTO Contas (cliente_id, tipo_conta, saldo, limite, status)
    VALUES (p_cliente_id, p_tipo_conta, p_saldo, p_limite, p_status);
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE depositar_conta(
    IN p_conta_id INT,
    IN p_valor DECIMAL(15, 2)
)
BEGIN
    UPDATE Contas
    SET saldo = saldo + p_valor
    WHERE id = p_conta_id;

    INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
    VALUES (p_conta_id, 'deposito', p_valor, 'Depósito realizado');
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sacar_conta(
    IN p_conta_id INT,
    IN p_valor DECIMAL(15, 2)
)
BEGIN
    DECLARE saldo_atual DECIMAL(15, 2);
    
    SELECT saldo INTO saldo_atual
    FROM Contas
    WHERE id = p_conta_id;
    
    IF saldo_atual >= p_valor THEN

        UPDATE Contas
        SET saldo = saldo - p_valor
        WHERE id = p_conta_id;
 
        INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
        VALUES (p_conta_id, 'saque', p_valor, 'Saque realizado');
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente para saque';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE transferir_conta(
    IN p_conta_origem_id INT,
    IN p_conta_destino_id INT,
    IN p_valor DECIMAL(15, 2)
)
BEGIN
    DECLARE saldo_origem DECIMAL(15, 2);
    
    SELECT saldo INTO saldo_origem
    FROM Contas
    WHERE id = p_conta_origem_id;
    
    IF saldo_origem >= p_valor THEN
   
        UPDATE Contas
        SET saldo = saldo - p_valor
        WHERE id = p_conta_origem_id;
        
        UPDATE Contas
        SET saldo = saldo + p_valor
        WHERE id = p_conta_destino_id;
        
        INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
        VALUES (p_conta_origem_id, 'transferencia', p_valor, CONCAT('Transferência para conta ', p_conta_destino_id));
        
        INSERT INTO Transacoes (conta_id, tipo, valor, descricao)
        VALUES (p_conta_destino_id, 'transferencia', p_valor, CONCAT('Transferência recebida de conta ', p_conta_origem_id));
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente para transferência';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE desativar_cliente(
    IN p_cliente_id INT
)
BEGIN
    UPDATE Contas
    SET status = 'inativa'
    WHERE cliente_id = p_cliente_id;
    
    UPDATE Clientes
    SET status = 'inativo'
    WHERE id = p_cliente_id;
END //

DELIMITER ;

