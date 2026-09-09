# Upload e Cruzamento de Dados - 4HubX Trainne

Projeto desenvolvido para estudo de **upload, processamento, validação e cruzamento de dados em ABAP**, utilizando informações dos registros C100 e C170.

## Sobre o projeto

Este projeto foi desenvolvido como **atividade de estudo durante o período como trainee na 4HubX Consulting**, com o objetivo de praticar conceitos de **ABAP, manipulação de arquivos e apresentação de dados em ALV**.

O projeto é dividido em duas etapas principais. A primeira realiza o **upload de arquivos CSV**, permitindo ao usuário selecionar o arquivo, processar seus registros e validar os dados antes de armazená-los nas tabelas **ZTB_C100_FF** e **ZTB_C170_FF**. Durante o processamento, são realizadas validações de campos, datas e conversões, além da geração de **logs de sucesso e erro**.

A segunda etapa realiza o **cruzamento entre os registros C100 e C170**, permitindo comparar os documentos e seus respectivos itens. O relatório possibilita visualizar os dados de forma **resumida ou detalhada**, além de filtrar registros casados, divergentes ou sem relação entre as tabelas.

Os resultados são apresentados utilizando **ALV**, incluindo informações sobre diferenças de valores, status do relacionamento e observações sobre possíveis inconsistências.

## Tecnologias

* ABAP
* SAP
* ALV (ABAP List Viewer)
* CSV
* SAP GUI
* abapGit

## Como executar

Este projeto depende de um ambiente **SAP com suporte a ABAP e SAP GUI**.

Os objetos podem ser importados para o ambiente SAP utilizando o **abapGit**. Após a importação, as tabelas e demais objetos necessários devem estar disponíveis e ativos no sistema.

## Autora

Fernanda Walther Fernandes
