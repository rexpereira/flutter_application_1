import cv2
import numpy as np
import os
from fastapi import FastAPI, File, UploadFile
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
import json

app = FastAPI()

# Configuração do CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Caminhos para as pastas
PLATES_FOLDER = "plates"
# --- ALTERAÇÃO: Corrigido o caminho do JSON para a pasta raiz ---
JSON_FILE = "info.json"

# Dicionário para armazenar as descrições lidas do JSON
REFERENCE_IMAGES = {}

# Carrega as descrições do JSON ao iniciar o servidor
try:
    with open(JSON_FILE, "r", encoding="utf-8") as f:
        REFERENCE_IMAGES = json.load(f)
except FileNotFoundError:
    print(f"Erro: O arquivo {JSON_FILE} não foi encontrado. Certifique-se de que ele está na mesma pasta do main.py.")
except json.JSONDecodeError:
    print(f"Erro: O arquivo {JSON_FILE} não é um JSON válido.")
except Exception as e:
    print(f"Erro ao carregar o JSON: {e}")

# Inicializa o detector ORB
orb = cv2.ORB_create()

@app.get("/")
def read_root():
    return {"message": "API de Análise de Placas-Mãe está rodando!"}

@app.post("/analyze-image/")
async def analyze_image(file: UploadFile = File(...)):
    """
    Recebe uma imagem, analisa usando o algoritmo ORB e retorna a melhor combinação.
    """
    try:
        contents = await file.read()
        nparr = np.frombuffer(contents, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

        if img is None:
            raise ValueError("Não foi possível decodificar a imagem enviada.")

        # Converte a imagem para escala de cinza
        img_gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
        
        # Encontra os keypoints (pontos de interesse) e descritores da imagem do usuário
        kp1, des1 = orb.detectAndCompute(img_gray, None)
        
        best_match = None
        max_matches = 0
        info = {"error": "Nenhuma placa-mãe compatível encontrada. Tente outra foto."}
        
        # Define o número mínimo de correspondências para ser considerado um match válido.
        # Ajuste este valor se a análise estiver muito rigorosa ou muito frouxa.
        MIN_MATCH_COUNT = 15

        # Lista de arquivos de referência para análise (apenas 5 placas)
        reference_files = [f"plate_{i}.jpeg" for i in range(1, 6)]

        # Itera sobre os arquivos de referência para análise
        for filename in reference_files:
            ref_img_path = os.path.join(PLATES_FOLDER, filename)
            
            if not os.path.exists(ref_img_path):
                print(f"Aviso: Arquivo de referência {ref_img_path} não encontrado. Pulando.")
                continue

            ref_img = cv2.imread(ref_img_path, cv2.IMREAD_GRAYSCALE)
            
            if ref_img is not None:
                # Encontra os keypoints e descritores da imagem de referência
                kp2, des2 = orb.detectAndCompute(ref_img, None)
                
                if des1 is None or des2 is None:
                    continue
                
                # Configura o Brute-Force Matcher
                bf = cv2.BFMatcher(cv2.NORM_HAMMING, crossCheck=True)
                matches = bf.match(des1, des2)
                
                # Ordena as correspondências pela distância (quanto menor, melhor)
                matches = sorted(matches, key=lambda x: x.distance)
                
                # Conta o número de "boas" correspondências
                # Definimos como "boa" as correspondências que têm uma distância pequena
                good_matches = [m for m in matches if m.distance < 75]
                
                num_matches = len(good_matches)
                print(f"Comparando com {filename}: {num_matches} correspondências encontradas.")

                if num_matches > max_matches and num_matches >= MIN_MATCH_COUNT:
                    max_matches = num_matches
                    best_match = filename
                    info = REFERENCE_IMAGES.get(filename, {"error": "Descrição não encontrada para esta placa."})
        
        return JSONResponse(content={
            "matched_image": best_match,
            "info": info,
            "match_count": int(max_matches) if max_matches > 0 else 0
        })
    except Exception as e:
        print(f"Erro no backend: {e}")
        return JSONResponse(
            status_code=500,
            content={"error": "Erro interno do servidor: " + str(e)}
        )
