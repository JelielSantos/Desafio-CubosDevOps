# Infraestrutura Segura com Terraform + Docker

## 1. Visão Geral

Este projeto provisiona — utilizando **Terraform** — todos os recursos Docker necessários para executar um pequeno sistema containerizado, composto por:

* **Frontend**: Página HTML + JavaScript estática servida por um container **Nginx**
* **Backend**: API **Node.js**, acessível apenas pela rede interna (protegida)
* **Database**: **PostgreSQL**, acessível somente pela rede interna

O objetivo é demonstrar uma arquitetura containerizada segura com redes isoladas, garantindo que apenas o frontend tenha exposição pública, enquanto backend e banco operam em redes privadas.

---

## 2. Estrutura de Pastas

```bash
.
├── apps
│   ├── backend
│   │   ├── dockerfile
│   │   ├── index.js
│   │   └── package.json
│   ├── frontend
│   │   ├── dockerfile
│   │   ├── index.html
│   │   └── nginx.conf
│   └── postgres
│   │   ├── Dockerfile.postgres
│   │   └── init.sql
├── infra
│   ├── modules
│   │   └── docker
│   ├── .terraform
│   │   └── providers
│   ├── main.tf
│   ├── outputs.tf
│   ├── variables.tf
│   └── terraform.tfvars
└── README.md
```

---

## 3. Componentes Utilizados

| Componente         | Função                                        |
| ------------------ | --------------------------------------------- |
| Terraform (>= 1.0) | Provisiona redes, volumes e containers        |
| Docker Engine      | Host onde o Terraform orquestra os containers |
| Node.js            | Implementa API backend                        |
| PostgreSQL         | Banco de dados oficial, em rede interna       |
| Nginx              | Servidor estático do frontend e reverse proxy |

---

## 4. Pré-requisitos

Antes de executar o `terraform apply`, verifique se o host possui:

* **Docker Engine** instalado e ativo
* **Terraform** (>= 1.0)

```bash
docker version
terraform -v
```

---

## 5. Deploy da Infraestrutura

### 5.1 Iniciar o Terraform

```bash
cd infra
terraform init
```

### 5.2 Planejar e aplicar

```bash
terraform plan -var-file="./terraform.tfvars"
terraform apply -var-file="./terraform.tfvars"
```

### 5.3 Verificar containers em execução

```bash
docker ps
```

### 5.4 Destruir infraestrutura (quando necessário)

```bash
terraform destroy -var-file="./terraform.tfvars"
```

---

## 6. Arquitetura Terraform

Arquivos principais:

| Arquivo        | Descrição                                          |
| -------------- | -------------------------------------------------- |
| `providers.tf` | Configura o provider `docker`                      |
| `variables.tf` | Declara variáveis de imagens, portas e credenciais |
| `main.tf`      | Cria redes, volumes e containers                   |

### 6.1 Redes e Containers

| Recurso                           | Função                                    |
| --------------------------------- | ----------------------------------------- |
| `docker_network.external_network` | Exposição pública (frontend)              |
| `docker_network.internal_network` | Isolamento (backend + db + proxy interno) |
| `docker_volume`                   | Persistência do PostgreSQL                |

---

## 7. Variáveis

As variáveis estão expostas apenas para o desafio. Em ambientes reais, utilize um vault ou secret manager.

| Variável             | Valor     | Descrição                 |
| -------------------- | --------- | ------------------------- |
| `db_name`            | `cubosdb` | Nome do banco             |
| `db_user`            | `cubos`   | Usuário                   |
| `db_password`        | `cubos`   | Senha                     |
| `frontend_host_port` | `8080`    | Porta pública do frontend |
| `backend_port`       | `3000`    | Porta interna da API      |

---

## 8. Referências

* [https://registry.terraform.io/providers/kreuzwerker/docker/latest](https://registry.terraform.io/providers/kreuzwerker/docker/latest)
* [https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy](https://docs.nginx.com/nginx/admin-guide/web-server/reverse-proxy)
* [https://node-postgres.com/apis/pool](https://node-postgres.com/apis/pool)

---
