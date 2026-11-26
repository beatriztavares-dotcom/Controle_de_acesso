
async function carregarDados() {
    try {
        const resposta = await fetch("../back/index.php");
        const dados = await resposta.json();

        if (dados.erro) {
            console.error(dados.erro);
            return;
        }

        // Atualiza os cartões
        document.getElementById("dentro").textContent = dados.dentro;
        document.getElementById("entradas").textContent = dados.entradas;
        document.getElementById("saidas").textContent = dados.saidas;
        document.getElementById("movimentacoes").textContent = dados.movimentacoes;

        // Atualiza a tabela
        const lista = document.getElementById("lista-acessos");

        lista.innerHTML = "";

        if (dados.acessos.length === 0) {
            lista.innerHTML = `
                <tr>
                    <td colspan="4">Nenhuma movimentação encontrada.</td>
                </tr>
            `;
            return;
        }

        dados.acessos.forEach(acesso => {
            const linha = document.createElement("tr");

            const data = new Date(acesso.data_hora.replace(" ", "T"));

            linha.innerHTML = `
                <td>${acesso.nome}</td>
                <td>${acesso.categoria}</td>
                <td>${acesso.tipo_acesso === "Saida" ? "Saída" : "Entrada"}</td>
                <td>${data.toLocaleString("pt-BR")}</td>
            `;

            lista.appendChild(linha);
        });

    } catch (erro) {
        console.error("Erro ao carregar os dados:", erro);
    }
}

// Carrega os dados ao abrir a página
carregarDados();

// Atualiza o painel a cada 10 segundos
setInterval(carregarDados, 10000);
