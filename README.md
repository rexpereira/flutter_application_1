Análise de Placas-Mãe com Visão Computacional
Este projeto é um sistema de visão computacional que identifica placas-mãe de computadores a partir de uma imagem. Ele utiliza o algoritmo ORB (Oriented FAST and Rotated BRIEF) do OpenCV para encontrar a melhor correspondência entre uma foto enviada e um banco de dados de imagens de referência.

Tecnologias
Backend: Python 3.9+ com FastAPI, Uvicorn e OpenCV

Frontend: Flutter com Dart

Pré-requisitos
Para rodar este projeto, você precisará ter o seguinte instalado em seu ambiente:

Python 3.9+: Com pip e venv (ou Conda)

Flutter SDK: Configurado e com a variável de ambiente PATH definida

OpenCV: Biblioteca de visão computacional

Câmera ou um conjunto de fotos de placas-mãe de teste

Como Começar
Siga os passos abaixo para configurar e executar a aplicação.

1. Configuração do Backend (Python)
Clone o repositório e navegue até a pasta do projeto.

Crie um ambiente virtual para gerenciar as dependências do Python.

python3 -m venv venv
source venv/bin/activate  # No Windows, use `venv\Scripts\activate`

Instale as bibliotecas necessárias listadas no arquivo requirements.txt.

pip install -r requirements.txt

Crie a estrutura de pastas e arquivos de referência.

Crie uma pasta chamada plates na raiz do projeto.

Dentro da pasta plates, adicione as imagens de referência das placas-mãe que você deseja identificar (ex: plate_1.jpeg, plate_2.jpeg, etc.).

Na pasta principal do projeto (a mesma do main.py), adicione o arquivo info.json com os metadados das suas imagens.

O arquivo info.json deve ter o seguinte formato:

{
    "plate_1.jpeg": {
        "modelo": "Nome do Modelo",
        "marca": "Nome da Marca",
        "detalhes": "Detalhes técnicos da placa."
    },
    "plate_2.jpeg": {
        "modelo": "Outro Modelo",
        "marca": "Outra Marca",
        "detalhes": "Detalhes desta placa."
    }
}

Execute o servidor:

uvicorn main:app --reload

O servidor estará rodando em http://127.0.0.1:8000.

2. Configuração do Frontend (Flutter)
Navegue para a pasta do aplicativo Flutter.

Instale as dependências do Flutter.

flutter pub get

Abra o arquivo analysis_screen.dart e mude o IP na linha final url = Uri.parse('http://192.168.15.4:8000/analyze-image/'); para o endereço IP da sua máquina.

Dica: Para encontrar o seu IP local, abra o terminal e use ipconfig (Windows) ou ifconfig/ip a (macOS/Linux).

Execute a aplicação em um emulador ou dispositivo físico.

flutter run

O aplicativo da câmera será aberto. Tire uma foto de uma das placas de referência para ver a análise!

Como Funciona
O processo de análise é feito em três etapas principais:

Extração de Características: O algoritmo ORB (Oriented FAST and Rotated BRIEF) é usado para identificar pontos de interesse únicos (chamados de keypoints e descritores) tanto na imagem enviada pelo usuário quanto nas imagens de referência.

Comparação: O algoritmo Brute-Force Matcher compara os descritores da imagem do usuário com os de cada imagem de referência. Ele calcula a "distância" entre eles para encontrar as correspondências mais próximas.

Identificação: A imagem de referência que tiver o maior número de "boas" correspondências (acima de um limite mínimo) é considerada a melhor combinação, e os metadados correspondentes são retornados para o aplicativo.
