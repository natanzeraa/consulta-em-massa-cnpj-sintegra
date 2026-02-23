# 📦 CONSULTA DE DADOS EM MASSA - CNPJ + SINTEGRA

Sistema de carga e processamento em lote de CNPJs com integração a APIs externas (ReceitaWS e Sintegra), desenvolvido em **Oracle Database (PL/SQL)** e **Oracle APEX**, com arquitetura baseada em staging, controle de lotes e persistência normalizada.

---

# 🎯 Objetivo do Projeto

Automatizar o fluxo completo de ingestão, consulta e consolidação de dados de empresas (CNPJ), incluindo:

* 📥 Upload de arquivos XLSX/CSV
* 🧹 Normalização e validação de CNPJs
* 📦 Geração de lote de processamento
* 🌐 Consulta automática à ReceitaWS
* 🌐 Consulta automática à Sintegra
* 💾 Persistência estruturada
* 📊 Exportação consolidada para Excel
* 📈 Monitoramento de status

---

# 🏗 Arquitetura Geral

```text
Upload → Staging → Geração de Lote → Processamento → APIs → Persistência → Exportação
```

O sistema é dividido em camadas claras:

* Camada de Entrada (Upload)
* Camada de Staging
* Camada de Controle de Lote
* Camada de Integração Externa
* Camada de Persistência
* Camada de Exportação

---

# 📂 Estrutura do Repositório

```
CARGADEDADOSPLUCONSIT/
│
├── Tables/
├── Procedures/
├── Packages/
└── Indexes/
```

---

# 🗄 Camada de Dados (Tables)

| Tabela                 | Finalidade         | Responsabilidade                           | Observações                    |
| ---------------------- | ------------------ | ------------------------------------------ | ------------------------------ |
| `STG_CNPJ_EXCEL`       | Tabela de staging  | Receber CNPJs do upload                    | Limpeza via REGEXP_REPLACE     |
| `CNPJ_LOTE`            | Controle de lote   | Gerenciar status e rastreabilidade         | Permite reprocessamento        |
| `CNPJ_ESTABELECIMENTO` | Dados cadastrais   | Persistir dados principais da empresa      | Estrutura normalizada          |
| `CNPJ_ATIVIDADE`       | CNAEs              | Armazenar atividades principal/secundárias | Relacionada ao estabelecimento |
| `CNPJ_SOCIO`           | Quadro societário  | Armazenar sócios                           | Estrutura relacional           |
| `CNPJ_IE`              | Inscrição Estadual | Persistir dados Sintegra                   | Dados por UF                   |

---

# ⚙️ Camada de Procedures

| Procedure                               | Função              | Responsabilidade                        |
| --------------------------------------- | ------------------- | --------------------------------------- |
| `PRCD_GERA_STG`                         | Parsing do arquivo  | Processar XLSX/CSV via APEX_DATA_PARSER |
| `PRCD_GERA_LOTE`                        | Criação de lote     | Gerar registro de controle em CNPJ_LOTE |
| `PRCD_PROCESSA_LOTE`                    | Orquestração        | Executar processamento em loop          |
| `PRCD_CONSULTA_RECEITAWS`               | Integração REST     | Consumir API ReceitaWS                  |
| `PRCD_CONSULTA_SINTEGRA`                | Integração estadual | Consultar dados Sintegra                |
| `PRCD_EXPORT_EXCEL_RESULTADO_CONSULTAS` | Exportação          | Gerar XLSX via APEX_DATA_EXPORT         |

---

# 📦 Camada de Packages

| Package                     | Finalidade                | Observações                  |
| --------------------------- | ------------------------- | ---------------------------- |
| `PKG_BULK_PROCESS_REQUESTS` | Orquestrar fluxo completo | Centraliza execução          |
| `AS_XLSX`                   | Geração avançada de Excel | Utilizado para customizações |

---

# 🌐 Integrações Externas

## ReceitaWS

* Método: GET
* Autenticação: Bearer Token
* Endpoint:

```
https://www.receitaws.com.br/v1/cnpj/{cnpj}/days/30
```

Tecnologias:

* APEX_WEB_SERVICE
* Web Credentials
* APEX_JSON

---

## Sintegra

* Consulta estadual
* Persistência na tabela CNPJ_IE
* Tratamento de resposta estruturada
* Endpoint:

```
https://www.receitaws.com.br/v1/ccc/{cnpj}/days/30 

```

## 🔄 Fluxo Técnico

```text
┌─────────┐   ┌─────────┐   ┌─────────┐   ┌──────────────┐   ┌──────────────┐   ┌─────────────┐   ┌─────────────┐   ┌─────────────┐
│ Upload  │ → │ Parsing │ → │ Staging │ → │ Geração Lote │ → │ Processamento│ → │ Integrações │ → │ Persistência│ → │ Exportação  │
└─────────┘   └─────────┘   └─────────┘   └──────────────┘   └──────────────┘   └─────────────┘   └─────────────┘   └─────────────┘

```
---

# 🛡 Tratamento de Erros

* Validação de CNPJ inválido
* Tratamento de HTTP 400/401
* Controle de timeout
* Tratamento de ORA-12899
* Tratamento de JSON inválido
* Log via DBMS_OUTPUT e APEX_DEBUG

---

# 📈 Performance

* Índices em CNPJ
* Índices em relacionamentos
* Processamento controlado por lote
* Separação staging/dados finais

---

# 🔐 Segurança

* Uso de Web Credentials no APEX
* Token não hardcoded
* Separação de responsabilidades
* Controle de execução por lote

---

# 🖥 Ambiente

| Componente      | Versão              |
| --------------- | ------------------- |
| Oracle Database | Autonomous Database |
| Oracle APEX     | 24.x                |
| ORDS            | OCI                 |
| Região          | sa-saopaulo-1       |

---

# 🧠 Padrões e Convenções

* Prefixo `PRCD_` para procedures
* Prefixo `PKG_` para packages
* Separação por responsabilidade
* Commit seguindo Semantic Commits
* Organização por pasta (DDL separado)

---

# 🚀 Como Executar

1. Executar scripts em `Tables/`
2. Executar scripts em `Packages/`
3. Executar scripts em `Procedures/`
4. Executar scripts em `Indexes/`
5. Configurar Web Credential no APEX
6. Executar fluxo via botão da aplicação

---

# 🔮 Evoluções Futuras

* Paralelização de processamento
* Retry automático por erro HTTP
* Dashboard de monitoramento
* Controle de consumo de API
* Log estruturado em tabela
* Histórico de execução por lote