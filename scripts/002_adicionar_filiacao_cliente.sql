-- Adiciona filiacao ao cadastro principal de clientes.
-- Os campos ficam opcionais porque pessoa juridica nao usa nome de pai e mae.

alter table CLIENTES add NOME_PAI varchar(120);

alter table CLIENTES add NOME_MAE varchar(120);
