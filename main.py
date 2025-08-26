import pandas as pd
import numpy as np
from scipy.interpolate import interp1d
import os
from typing import Callable, Dict

def criar_funcao_interpoladora_de_csv(
    caminho_csv: str,
    coluna_x: str,
    coluna_y: str
) -> Callable[[float], float]:
    """
    Lê um arquivo CSV, extrai os dados de duas colunas e retorna uma função de interpolação.
    (Versão robusta com limpeza de nomes de coluna)
    """
    print(f"Processando o arquivo: {caminho_csv}...")
    
    if not os.path.exists(caminho_csv):
        print(f"  ERRO: Arquivo não encontrado em '{caminho_csv}'")
        return None

    try:
        df = pd.read_csv(caminho_csv)
        
        # --- MELHORIA 1: Limpeza automática dos nomes das colunas ---
        # Remove espaços em branco do início e do fim dos nomes das colunas
        df.columns = df.columns.str.strip()
        
        # --- MELHORIA 2: Impressão de depuração ---
        # Mostra as colunas exatas que foram encontradas no arquivo
        print(f"  Colunas detectadas: {df.columns.tolist()}")

        x = df[coluna_x].values
        y = df[coluna_y].values
        indices_ordenados = np.argsort(x)
        x_ordenado = x[indices_ordenados]
        y_ordenado = y[indices_ordenados]
        funcao_interpoladora = interp1d(x_ordenado, y_ordenado, kind='cubic', fill_value="extrapolate")
        
        print(f"  SUCESSO: Função de interpolação para '{coluna_y}' criada.")
        return funcao_interpoladora

    except KeyError as e:
        print(f"  ERRO: A coluna esperada {e} não foi encontrada após a limpeza. Verifique o nome da coluna na configuração do script.")
        return None
    except Exception as e:
        print(f"  ERRO: Falha ao processar o arquivo '{caminho_csv}'. Detalhe: {e}")
        return None

def main():
    """
    Função principal que configura, carrega os dados e inicia o loop interativo.
    """
    print("--- Ferramenta de Interpolação de Curvas de Performance de Motor ---")
    
    # A configuração permanece a mesma, pois a limpeza de colunas resolve a discrepância
    config_curvas = {
        "Torque": {
            "arquivo": "torque_curve.csv",
            "x": "rpm",
            "y": "torque"
        },
        "Potência Máxima": {
            "arquivo": "max_engine_output_curve.csv",
            "x": "rpm",
            "y": "max_engine_output"
        },
        "Potência Hélice": {
            "arquivo": "power_requirement_of_propeller_curve.csv",
            "x": "rpm",
            "y": "power_requirement"
        },
        "Consumo de Combustível": {
            "arquivo": "fuel_comsuption_rpm.csv",
            "x": "rpm",
            "y": "fuel_consumption"
        },
        "Pressão do Manifold": {
            "arquivo": "manifold_pressure_rpm.csv",
            "x": "rpm",
            "y": "manifold_pressure"
        }
    }

    funcoes_motor: Dict[str, Callable[[float], float]] = {}

    for nome_curva, config in config_curvas.items():
        funcao = criar_funcao_interpoladora_de_csv(
            caminho_csv=config["arquivo"],
            coluna_x=config["x"],
            coluna_y=config["y"]
        )
        if funcao:
            funcoes_motor[nome_curva] = funcao

    if not funcoes_motor:
        print("\nNenhuma função de interpolação foi criada. Verifique os erros acima e os arquivos CSV.")
        return

    print("\n--- Consulta de Dados ---")
    print("Ambiente pronto. Digite um valor de RPM para consultar ou 'sair' para terminar.")

    while True:
        try:
            entrada_usuario = input("\nDigite o RPM desejado: ").strip().lower()

            if entrada_usuario in ['sair', 'exit', 'quit']:
                print("Encerrando o programa.")
                break

            rpm_desejado = float(entrada_usuario)

            print(f"\nResultados para {rpm_desejado:.0f} RPM:")
            print("-" * 40)
            for nome_curva, funcao in funcoes_motor.items():
                valor_calculado = funcao(rpm_desejado)
                unidade = ""
                if "Torque" in nome_curva: unidade = "Nm"
                elif "Potência" in nome_curva: unidade = "kW"
                elif "Consumo" in nome_curva: unidade = "kg/h (estimado)"
                elif "Pressão" in nome_curva: unidade = "inHg (estimado)"
                
                print(f"  -> {nome_curva}: {valor_calculado:.2f} {unidade}")
            print("-" * 40)

        except ValueError:
            print("Entrada inválida. Por favor, digite um número ou 'sair'.")
        except Exception as e:
            print(f"Ocorreu um erro inesperado: {e}")

if __name__ == "__main__":
    main()