CREATE TABLE Gestores (
    id_gestor INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    departamento VARCHAR(50)
);

CREATE TABLE Funcionarios (
    id_funcionario INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50),
    data_admissao DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Skills (
    id_skill INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao TEXT
);

CREATE TABLE Funcionario_Skills (
    id_funcionario INT,
    id_skill INT,
    nivel_proficiencia INT CHECK (nivel_proficiencia BETWEEN 1 AND 5),
    PRIMARY KEY (id_funcionario, id_skill),
    FOREIGN KEY (id_funcionario) REFERENCES Funcionarios(id_funcionario) ON DELETE CASCADE,
    FOREIGN KEY (id_skill) REFERENCES Skills(id_skill) ON DELETE CASCADE
);

CREATE TABLE Tarefas (
    id_tarefa INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(100) NOT NULL,
    descricao TEXT,
    prioridade ENUM('Baixa', 'Media', 'Alta') DEFAULT 'Media',
    status ENUM('Pendente', 'Em Andamento', 'Concluida') DEFAULT 'Pendente',
    id_gestor INT,
    id_funcionario_alocado INT NULL,
    data_criacao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    prazo DATE,
    FOREIGN KEY (id_gestor) REFERENCES Gestores(id_gestor),
    FOREIGN KEY (id_funcionario_alocado) REFERENCES Funcionarios(id_funcionario)
);

CREATE TABLE Tarefa_Skills_Requeridas (
    id_tarefa INT,
    id_skill INT,
    nivel_minimo INT CHECK (nivel_minimo BETWEEN 1 AND 5),
    PRIMARY KEY (id_tarefa, id_skill),
    FOREIGN KEY (id_tarefa) REFERENCES Tarefas(id_tarefa) ON DELETE CASCADE,
    FOREIGN KEY (id_skill) REFERENCES Skills(id_skill) ON DELETE CASCADE
);

CREATE OR REPLACE VIEW vw_Sugestao_Alocacao AS
SELECT 
    t.id_tarefa,
    t.titulo AS tarefa_titulo,
    t.prioridade,
    f.id_funcionario,
    f.nome AS funcionario_nome,
    f.cargo,
    COUNT(tsr.id_skill) AS skills_atendidas,
    (SELECT COUNT(*) FROM Tarefa_Skills_Requeridas WHERE id_tarefa = t.id_tarefa) AS total_skills_exigidas
FROM 
    Tarefas t
JOIN 
    Tarefa_Skills_Requeridas tsr ON t.id_tarefa = tsr.id_tarefa
JOIN 
    Funcionario_Skills fs ON tsr.id_skill = fs.id_skill
JOIN 
    Funcionarios f ON fs.id_funcionario = f.id_funcionario
WHERE 
    t.status = 'Pendente'
    AND fs.nivel_proficiencia >= tsr.nivel_minimo
GROUP BY 
    t.id_tarefa, f.id_funcionario
HAVING 
    skills_atendidas = total_skills_exigidas;

CREATE OR REPLACE VIEW vw_Carga_Trabalho AS
SELECT 
    f.nome,
    COUNT(t.id_tarefa) AS total_tarefas_ativas,
    GROUP_CONCAT(t.titulo SEPARATOR ', ') AS titulos_tarefas
FROM 
    Funcionarios f
LEFT JOIN 
    Tarefas t ON f.id_funcionario = t.id_funcionario_alocado
WHERE 
    t.status IN ('Pendente', 'Em Enandamento') OR t.id_tarefa IS NULL
GROUP BY 
    f.id_funcionario;

INSERT INTO Skills (nome, descricao) VALUES 
('SQL', 'Domínio em consultas e modelagem de dados'),
('Python', 'Desenvolvimento de scripts e automação'),
('Design UI/UX', 'Criação de interfaces de usuário'),
('Gestão de Projetos', 'Organização e metodologias ágeis');

INSERT INTO Gestores (nome, departamento) VALUES 
('Administrador do Sistema', 'TI');
