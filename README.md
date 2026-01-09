# 🚗 Agilite App

> **Gestão Inteligente para Lava Jatos.** Um ecossistema mobile que une controle financeiro, Dashboards em Power BI e uma Assistente Virtual com IA para maximizar lucros.

![Flutter](https://img.shields.io/badge/Mobile-Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Python](https://img.shields.io/badge/Backend-Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Power BI](https://img.shields.io/badge/BI-PowerBI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![AI](https://img.shields.io/badge/AI-Virtual_Assistant-teal?style=for-the-badge&logo=openai&logoColor=white)

---

## ⚠️ Disclaimer sobre os Dados

**Nota Importante:** Todos os valores financeiros, nomes de clientes e métricas de desempenho exibidos nas imagens e exemplos deste repositório são **DADOS FICTÍCIOS (Mock Data)**.

Eles foram gerados exclusivamente para a realização de **testes de homologação e validação de funcionalidades** para a empresa cliente, não refletindo a realidade financeira ou operacional de nenhum estabelecimento real.

---

## 🎯 O Desafio

Muitos donos de lava jatos e estéticas automotivas gerenciam seus negócios de forma manual.
* **O Problema:** Falta de clareza sobre o lucro real (Faturamento - Custos Variáveis) e dificuldade em precificar serviços.
* **A Consequência:** O negócio movimenta dinheiro, mas o gestor não tem visão estratégica de crescimento ou prejuízo.

---

## 💡 A Solução: Agilite

O **Agilite** atua como um CFO (Diretor Financeiro) de bolso. O operador lança os dados no aplicativo durante o dia e o sistema oferece inteligência de negócio em duas frentes:
1.  **Visual:** Dashboards ricos no Power BI.
2.  **Conversacional:** Uma IA que atua como consultora.

### ✨ Funcionalidades Principais

* **💰 Controle de Fluxo de Caixa:** Input rápido de receitas (lavagens, polimentos) e despesas (produtos, energia).
* **📊 Integração Power BI:** Os dados de teste alimentam um dashboard externo para simular a análise de tendências.
* **🤖 Agilite AI:** Uma assistente virtual que analisa o contexto dos dados inseridos e responde perguntas como: *"Qual foi meu lucro líquido hoje?"*.

---

## 📸 Screenshots

<div align="center">
  <img src="./agilite_app/assets/images/home.png" alt="Tela de Controle Financeiro" width="250" style="margin-right: 20px;">
  <img src="./agilite_app/assets/images/ia_chat.png" alt="Chat com a Assistente Virtual" width="250" style="margin-right: 20px;">
  <img src="./agilite_app/assets/images/bi_dashboard.png" alt="Visualização Power BI Mobile" width="250">
</div>

---

## 🛠️ Arquitetura do Ecossistema

O projeto integra tecnologias móveis, backend e ferramentas de BI em um fluxo contínuo.

```mermaid
graph TD
    User((👤 Operador)) -- "Input de Teste" --> App[📱 App Flutter];
    App -- "Envia Dados" --> Backend[☁️ API Backend / Database];
    
    subgraph "Inteligência de Dados"
        Backend -- "ETL Automático" --> PBI[📊 Power BI Service];
        Backend -- "Contexto Financeiro" --> AI_Engine[🧠 AI Analysis Module];
    end
    
    AI_Engine -- "Insights Simulados" --> App;
    PBI -- "Relatórios Gráficos" --> Manager((👨‍💼 Gestor));
