% --- Exemplo de Uso da Função consultarCurvasMotor ---

clear; clc;

% Ponto de operação 1
rpm1 = 4000;
fprintf('Consultando dados para %.0f RPM...\n', rpm1);
resultados1 = performance_curves(rpm1);

% Exibe os resultados de forma organizada
fprintf('Resultados para %.0f RPM:\n', rpm1);
disp(resultados1);


% Ponto de operação 2 (Note que a mensagem de inicialização não aparecerá de novo)
rpm2 = 5250;
fprintf('\nConsultando dados para %.0f RPM...\n', rpm2);
resultados2 = performance_curves(rpm2);

% Acessando um valor específico da struct de saída
torque_rpm2 = resultados2.Torque;
potencia_rpm2 = resultados2.Potencia_Maxima;

fprintf('Resultados para %.0f RPM:\n', rpm2);
fprintf('  -> Torque específico: %.2f Nm\n', torque_rpm2);
fprintf('  -> Potência específica: %.2f kW\n', potencia_rpm2);