
<?php

header("Content-Type: application/json; charset=UTF-8");

require_once "config.php";

$metodo = $_SERVER["REQUEST_METHOD"];

try {

    // REGISTRAR NOVO ACESSO
    if ($metodo === "POST") {

        $dados = json_decode(file_get_contents("php://input"), true);

        $id_pessoa = $dados["id_pessoa"] ?? null;
        $tipo_acesso = $dados["tipo_acesso"] ?? null;

        if (!$id_pessoa || !in_array($tipo_acesso, ["Entrada", "Saida"])) {
            http_response_code(400);
            echo json_encode(["erro" => "Dados inválidos."]);
            exit;
        }

        // Verifica se a pessoa está cadastrada
        $consulta = $con->prepare(
            "SELECT id_pessoa FROM Pessoa WHERE id_pessoa = ?"
        );

        $consulta->execute([$id_pessoa]);

        if (!$consulta->fetch()) {
            http_response_code(404);
            echo json_encode(["erro" => "Pessoa não encontrada."]);
            exit;
        }

        // Verifica o último acesso da pessoa
        $consulta = $con->prepare("
            SELECT tipo_acesso
            FROM Acesso
            WHERE id_pessoa = ?
            ORDER BY data_hora DESC, id_acesso DESC
            LIMIT 1
        ");

        $consulta->execute([$id_pessoa]);
        $ultimo = $consulta->fetchColumn();

        if (
    ($tipo_acesso === "Entrada" && $ultimo === "Entrada") ||
    ($tipo_acesso === "Saida" && $ultimo !== "Entrada")
) {
            http_response_code(400);
            echo json_encode([
                "erro" => "Acesso inválido. Verifique o último registro."
            ]);
            exit;
        }

        // Registra o novo acesso
        $sql = $con->prepare("
            INSERT INTO Acesso (id_pessoa, tipo_acesso)
            VALUES (?, ?)
        ");

        $sql->execute([$id_pessoa, $tipo_acesso]);

        echo json_encode([
            "mensagem" => "Acesso registrado com sucesso!"
        ]);

        exit;
    }

    // CONSULTAR DADOS DO PAINEL
    if ($metodo === "GET") {

        $sqlDentro = "
            SELECT COUNT(*)
            FROM Acesso a
            WHERE a.id_acesso = (
                SELECT a2.id_acesso
                FROM Acesso a2
                WHERE a2.id_pessoa = a.id_pessoa
                ORDER BY a2.data_hora DESC, a2.id_acesso DESC
                LIMIT 1
            )
            AND a.tipo_acesso = 'Entrada'
        ";

        $dentro = $con->query($sqlDentro)->fetchColumn();

        $entradas = $con->query("
            SELECT COUNT(*)
            FROM Acesso
            WHERE tipo_acesso = 'Entrada'
            AND DATE(data_hora) = CURDATE()
        ")->fetchColumn();

        $saidas = $con->query("
            SELECT COUNT(*)
            FROM Acesso
            WHERE tipo_acesso = 'Saida'
            AND DATE(data_hora) = CURDATE()
        ")->fetchColumn();

        $sqlAcessos = "
            SELECT
                Pessoa.nome,
                Acesso.tipo_acesso,
                Acesso.data_hora,
                CASE
                    WHEN Aluno.id_aluno IS NOT NULL THEN 'Aluno'
                    WHEN Funcionario.id_funcionario IS NOT NULL THEN 'Funcionário'
                    WHEN Visitante.id_visitante IS NOT NULL THEN 'Visitante'
                    ELSE 'Não identificado'
                END AS categoria
            FROM Acesso
            INNER JOIN Pessoa
                ON Acesso.id_pessoa = Pessoa.id_pessoa
            LEFT JOIN Aluno
                ON Pessoa.id_pessoa = Aluno.id_pessoa
            LEFT JOIN Funcionario
                ON Pessoa.id_pessoa = Funcionario.id_pessoa
            LEFT JOIN Visitante
                ON Pessoa.id_pessoa = Visitante.id_pessoa
            ORDER BY Acesso.data_hora DESC, Acesso.id_acesso DESC
            LIMIT 10
        ";

        $acessos = $con->query($sqlAcessos)->fetchAll(PDO::FETCH_ASSOC);

        echo json_encode([
            "dentro" => $dentro,
            "entradas" => $entradas,
            "saidas" => $saidas,
            "movimentacoes" => $entradas + $saidas,
            "acessos" => $acessos
        ]);

        exit;
    }

    http_response_code(405);

    echo json_encode(["erro" => "Método não permitido."]);

} catch (PDOException $e) {

    http_response_code(500);

    echo json_encode([
        "erro" => "Erro no banco de dados."
    ]);

}
