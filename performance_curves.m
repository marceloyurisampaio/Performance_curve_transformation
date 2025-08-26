function resultados = performance_curves(rpm_desejado)
%Performance Curves Interpola dados de performance do motor ROTAX 912 ULS para um RPM específico.
%   resultados = performance_curves(rpm_desejado)
%
%   ENTRADA:
%     rpm_desejado - Um valor numérico de RPM para o qual os dados serão calculados.
%
%   SAÍDA:
%     resultados   - Uma struct contendo os valores interpolados para cada
%                    curva de performance (ex: resultados.Torque).
%   
%   Curvas de saída: 
%       Torque, 
%       max_engine_output, 
%       power_requirement,
%       fuel_consumption, 
%       manifold_pressure
%
%   DESCRIÇÃO:
%   Na primeira vez que esta função é executada, ela carrega os dados de
%   performance de múltiplos arquivos CSV, os processa e armazena em uma
%   variável persistente. Nas chamadas subsequentes, ela reutiliza os
%   dados em memória para calcular rapidamente os valores para o RPM de entrada.

% A variável 'persistent' é a chave para a eficiência. Seus valores são
% mantidos na memória entre as chamadas da função.
persistent dadosMotor;

% Bloco de inicialização: só é executado na PRIMEIRA chamada da função.
if isempty(dadosMotor)
    fprintf('>>> INICIALIZANDO DADOS DO MOTOR (leitura dos arquivos CSV)...\n');
    
    configCurvas = [
        struct('nome', 'Torque', 'arquivo', 'torque_curve.csv', 'x', 'rpm', 'y', 'torque'), ...
        struct('nome', 'Potencia_Maxima', 'arquivo', 'max_engine_output_curve.csv', 'x', 'rpm', 'y', 'max_engine_output'), ...
        struct('nome', 'Potencia_Helice', 'arquivo', 'power_requirement_of_propeller_curve.csv', 'x', 'rpm', 'y', 'power_requirement'), ...
        struct('nome', 'Consumo_Combustivel', 'arquivo', 'fuel_comsuption_rpm.csv', 'x', 'rpm', 'y', 'fuel_consumption'), ...
        struct('nome', 'Pressao_Manifold', 'arquivo', 'manifold_pressure_rpm.csv', 'x', 'rpm', 'y', 'manifold_pressure')
    ];
    
    dadosMotor = containers.Map('KeyType', 'char', 'ValueType', 'any');
    
    for i = 1:length(configCurvas)
        config = configCurvas(i);
        try
            T = readtable(config.arquivo);
            T.Properties.VariableNames = strtrim(T.Properties.VariableNames);
            x = T.(config.x);
            y = T.(config.y);
            validos = ~isnan(x) & ~isnan(y);
            [x_ordenado, idx_ordenados] = sort(x(validos));
            y_ordenado = y(validos);
            y_ordenado = y_ordenado(idx_ordenados);
            dados_da_curva = struct('x', x_ordenado, 'y', y_ordenado);
            dadosMotor(config.nome) = dados_da_curva;
        catch ME
            warning('Falha ao carregar dados para %s. Erro: %s', config.nome, ME.message);
        end
    end
    fprintf('>>> Inicialização concluída. Os dados estão em memória.\n\n');
end

% --- Lógica de Cálculo (executada em TODAS as chamadas) ---

% Inicializa a struct de saída
resultados = struct();

% Itera sobre os dados carregados em memória
nomesDasCurvas = dadosMotor.keys;
for i = 1:length(nomesDasCurvas)
    nome = nomesDasCurvas{i};
    dados_curva = dadosMotor(nome);
    
    % Realiza a interpolação com a função nativa 'interp1'
    valor_calculado = interp1(dados_curva.x, dados_curva.y, rpm_desejado, 'pchip', 'extrap');
    
    % Adiciona o valor à struct de saída. O nome da curva é usado como nome do campo.
    resultados.(nome) = valor_calculado;
end

end