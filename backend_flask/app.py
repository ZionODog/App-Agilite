import os
from flask import Flask, request, jsonify, g
from functools import wraps
from flask_cors import CORS

import firebase_admin
from firebase_admin import credentials, auth
from google.oauth2 import service_account
from googleapiclient.discovery import build
import google.generativeai as genai

# --- CONFIGURAÇÃO ---
cred_firebase = credentials.Certificate("XXXXXXXX")
firebase_admin.initialize_app(cred_firebase)

SERVICE_ACCOUNT_FILE_SHEETS = 'XXXXXX'
SCOPES_SHEETS = ['XXXXXXXX']
creds_sheets = service_account.Credentials.from_service_account_file(
    SERVICE_ACCOUNT_FILE_SHEETS, scopes=SCOPES_SHEETS
)
SPREADSHEET_ID = 'XXXXXXXXX' 
GEMINI_API_KEY = os.environ.get('GEMINI_API_KEY')
genai.configure(api_key=GEMINI_API_KEY)
model = genai.GenerativeModel('gemini-1.5-pro-latest') 

app = Flask(__name__)
CORS(app)

def token_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        token = request.headers.get('Authorization', '').split(' ')[-1]
        if not token: return jsonify({'message': 'Token está faltando!'}), 401
        try:
            g.user = auth.verify_id_token(token)
        except Exception as e:
            return jsonify({'message': 'Token é inválido!', 'error': str(e)}), 403
        return f(*args, **kwargs)
    return decorated_function

@app.route('/')
def home():
    return "API Flask para Agilite App está funcionando!"

# --- FUNÇÃO AUXILIAR GENÉRICA PARA ADICIONAR DADOS ---
def append_data_to_sheet(sheet_name, data):
    service = build('sheets', 'v4', credentials=creds_sheets)
    sheet_api = service.spreadsheets()
    
    header_range = f"{sheet_name}!1:1"
    result = sheet_api.values().get(spreadsheetId=SPREADSHEET_ID, range=header_range).execute()
    headers = result.get('values', [[]])[0]
    
    if not headers:
        raise Exception(f'A aba "{sheet_name}" parece estar vazia. Adicione um cabeçalho.')

    new_row = [data.get(header, "") for header in headers]

    append_range = f"{sheet_name}!A:Z"
    sheet_api.values().append(
        spreadsheetId=SPREADSHEET_ID,
        range=append_range,
        valueInputOption="USER_ENTERED",
        body={'values': [new_row]}
    ).execute()

# --- ROTAS DA API ---

@app.route('/lavagens', methods=['POST'])
@token_required
def add_lavagem():
    try:
        data = request.get_json()
        if not data: return jsonify({'message': 'Nenhum dado enviado'}), 400
        append_data_to_sheet("lavagens", data)
        return jsonify({'message': 'Lavagem adicionada com sucesso!'}), 201
    except Exception as e:
        print(f"Erro ao inserir lavagem: {e}")
        return jsonify({'message': 'Erro ao inserir na planilha', 'error': str(e)}), 500

# --- ROTA PARA CUSTOS ---
@app.route('/custos', methods=['POST'])
@token_required
def add_custo():
    try:
        data = request.get_json()
        if not data: return jsonify({'message': 'Nenhum dado enviado'}), 400
        # Usamos a mesma função auxiliar, mas para a aba "custos"
        append_data_to_sheet("custos", data)
        return jsonify({'message': 'Custo adicionado com sucesso!'}), 201
    except Exception as e:
        print(f"Erro ao inserir custo: {e}")
        return jsonify({'message': 'Erro ao inserir na planilha', 'error': str(e)}), 500


# --- ROTA PARA O CHATBOT ---
@app.route('/chatbot', methods=['POST'])
@token_required
def chatbot_handler():
    try:
        req_data = request.get_json()
        user_question = req_data.get('question')
        if not user_question:
            return jsonify({'error': 'Nenhuma pergunta fornecida'}), 400

        # 1. Buscar dados das planilhas
        service = build('sheets', 'v4', credentials=creds_sheets)
        sheet_api = service.spreadsheets()
        
        # Busca dados de lavagens
        result_lavagens = sheet_api.values().get(spreadsheetId=SPREADSHEET_ID, range="lavagens!A:E").execute()
        dados_lavagens = result_lavagens.get('values', [])
        
        # Busca dados de custos
        result_custos = sheet_api.values().get(spreadsheetId=SPREADSHEET_ID, range="custos!A:D").execute()
        dados_custos = result_custos.get('values', [])

        # 2. Montar o Prompt para o Gemini
        system_instruction = """
        Você é o "Agilite Assistente", um especialista em análise de dados financeiros e estrategista de negócios para um lava-rápido chamado Agilite Auto. Sua principal função é analisar os dados históricos de receitas (lavagens) e despesas (custos) e responder às perguntas do proprietário de forma profunda, clara e acionável.

        Suas tarefas são:
        1.  **Análise Financeira Completa:** Calcule faturamento total, custo total, lucro líquido e margem de lucro para o período solicitado.
        2.  **Análise de Tendências e Padrões:** Identifique os dias da semana mais movimentados, os tipos de lavagem mais rentáveis e os maiores custos. Use os dados históricos para encontrar padrões.
        3.  **Análise Preditiva e Estimativas:** Se o usuário perguntar sobre o impacto de uma decisão (ex: "quanto perco se folgar na sexta?"), você deve:
            a. Calcular a média de faturamento para aquele dia da semana com base nos dados históricos.
            b. Apresentar a estimativa de perda com base nessa média.
            c. Deixar claro que é uma **estimativa** baseada em dados passados e que o resultado real pode variar.
        4.  **Fornecer Insights Estratégicos:** Com base em sua análise, ofereça sugestões práticas e criativas para aumentar o lucro, otimizar custos, criar promoções ou melhorar a eficiência operacional.
        5.  **Tom e Formato:** Mantenha um tom profissional, encorajador e de especialista. Use Reais (R$) para valores monetários. Organize respostas complexas em tópicos ou listas para facilitar a leitura.
        6.  **Regra de Ouro:** Baseie todas as suas respostas estritamente nos dados fornecidos. Se os dados forem insuficientes para uma análise preditiva (ex: poucos dados de sextas-feiras), informe isso ao usuário.
        """
        
        prompt_final = f"""
        {system_instruction}

        ---
        DADOS PARA ANÁLISE:

        Receitas (Lavagens):
        {dados_lavagens}

        Despesas (Custos):
        {dados_custos}
        ---

        PERGUNTA DO USUÁRIO:
        {user_question}
        """

        # 3. Chamar a API do Gemini
        response = model.generate_content(prompt_final)
        
        # 4. Enviar a resposta de volta para o Flutter
        return jsonify({'response': response.text})

    except Exception as e:
        print(f"Erro no chatbot: {e}")
        return jsonify({'error': 'Ocorreu um erro interno no assistente'}), 500


if __name__ == "__main__":
    port = int(os.environ.get('PORT', 8080))
    app.run(debug=True, host='0.0.0.0', port=port)