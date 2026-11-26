
CREATE DATABASE IF NOT EXISTS controle_acesso;
USE controle_acesso;

-- TABELA PESSOA
CREATE TABLE Pessoa (
    id_pessoa INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    telefone VARCHAR(20),
    cpf CHAR(11) NOT NULL UNIQUE,
    data_nascimento DATE NOT NULL,
    CONSTRAINT chk_cpf CHECK (cpf REGEXP '^[0-9]{11}$')
);

-- TABELA CURSO
CREATE TABLE Curso (
    id_curso INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(255)
);

-- TABELA TURMA
CREATE TABLE Turma (
    id_turma INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL,
    horario_inicio TIME NOT NULL,
    horario_fim TIME NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    id_curso INT NOT NULL,
    FOREIGN KEY (id_curso) REFERENCES Curso(id_curso),
    CHECK (horario_fim > horario_inicio),
    CHECK (data_fim >= data_inicio)
);

-- TABELA ALUNO
CREATE TABLE Aluno (
    id_aluno INT AUTO_INCREMENT PRIMARY KEY,
    numero_matricula VARCHAR(20) NOT NULL UNIQUE,
    id_pessoa INT NOT NULL UNIQUE,
    id_turma INT NOT NULL,
    FOREIGN KEY (id_pessoa) REFERENCES Pessoa(id_pessoa),
    FOREIGN KEY (id_turma) REFERENCES Turma(id_turma)
);

-- TABELA FUNCIONARIO
CREATE TABLE Funcionario (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nif VARCHAR(20) NOT NULL UNIQUE,
    id_pessoa INT NOT NULL UNIQUE,
    FOREIGN KEY (id_pessoa) REFERENCES Pessoa(id_pessoa)
);

-- TABELA VISITANTE
CREATE TABLE Visitante (
    id_visitante INT AUTO_INCREMENT PRIMARY KEY,
    id_pessoa INT NOT NULL UNIQUE,
    FOREIGN KEY (id_pessoa) REFERENCES Pessoa(id_pessoa)
);

-- TABELA ACESSO
CREATE TABLE Acesso (
    id_acesso INT AUTO_INCREMENT PRIMARY KEY,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tipo_acesso ENUM('Entrada', 'Saida') NOT NULL,
    id_pessoa INT NOT NULL,
    FOREIGN KEY (id_pessoa) REFERENCES Pessoa(id_pessoa),
    INDEX idx_data_hora (data_hora)
);


-- INSERINDO PESSOAS
INSERT INTO Pessoa (nome, email, telefone, cpf, data_nascimento) VALUES
('Ana Silva', 'ana@email.com', '11999991111', '12345678901', '2007-05-10'),
('Pedro Santos', 'pedro@email.com', '11999992222', '12345678902', '2006-08-15'),
('Maria Oliveira', 'maria@email.com', '11999993333', '12345678903', '2007-02-20'),
('Joao Costa', 'joao@email.com', '11999994444', '12345678904', '1985-04-12'),
('Carla Souza', 'carla@email.com', '11999995555', '12345678905', '1990-09-25'),
('Lucas Mendes', 'lucas@email.com', '11999996666', '12345678906', '1995-03-18'),
('Julia Lima', 'julia@email.com', '11999997777', '12345678907', '1988-11-30');

-- INSERINDO CURSOS
INSERT INTO Curso (nome, descricao) VALUES
('Desenvolvimento de Sistemas', 'Curso tecnico de programacao'),
('Automacao Industrial', 'Curso tecnico de automacao');

-- INSERINDO TURMAS
INSERT INTO Turma (nome, horario_inicio, horario_fim, data_inicio, data_fim, id_curso) VALUES
('DS3A', '07:30:00', '12:00:00', '2026-02-01', '2026-06-30', 1),
('DS3B', '13:00:00', '17:30:00', '2026-02-01', '2026-06-30', 1),
('AUT3A', '07:30:00', '12:00:00', '2026-02-01', '2026-06-30', 2);

-- INSERINDO ALUNOS
INSERT INTO Aluno (numero_matricula, id_pessoa, id_turma) VALUES
('2026001', 1, 1),
('2026002', 2, 1),
('2026003', 3, 2);

-- INSERINDO FUNCIONARIOS
INSERT INTO Funcionario (nif, id_pessoa) VALUES
('FUNC001', 4),
('FUNC002', 5);

-- INSERINDO VISITANTES
INSERT INTO Visitante (id_pessoa) VALUES
(6),
(7);


-- INSERINDO ACESSOS
INSERT INTO Acesso (data_hora, tipo_acesso, id_pessoa) VALUES
(NOW(), 'Entrada', 1),
(NOW(), 'Entrada', 2),
(NOW(), 'Entrada', 4),
(NOW(), 'Saida', 1),
(NOW(), 'Entrada', 6),
(NOW(), 'Entrada', 7),
(NOW(), 'Saida', 7);


-- CONSULTA DE ACESSOS COM JOIN
SELECT
    Pessoa.nome AS pessoa,
    Pessoa.cpf,
    Acesso.tipo_acesso,
    Acesso.data_hora,
    Aluno.numero_matricula,
    Turma.nome AS turma,
    Curso.nome AS curso,
    Funcionario.nif
FROM Acesso
INNER JOIN Pessoa
    ON Acesso.id_pessoa = Pessoa.id_pessoa
LEFT JOIN Aluno
    ON Pessoa.id_pessoa = Aluno.id_pessoa
LEFT JOIN Turma
    ON Aluno.id_turma = Turma.id_turma
LEFT JOIN Curso
    ON Turma.id_curso = Curso.id_curso
LEFT JOIN Funcionario
    ON Pessoa.id_pessoa = Funcionario.id_pessoa
ORDER BY Acesso.data_hora DESC;


-- RF08: ESTRUTURA DAS TABELAS

SHOW CREATE TABLE Pessoa;

SHOW CREATE TABLE Aluno;

SHOW CREATE TABLE Funcionario;

SHOW CREATE TABLE Visitante;

SHOW CREATE TABLE Curso;

SHOW CREATE TABLE Turma;

SHOW CREATE TABLE Acesso;
