# Auth Microservice (auth-ms)

An Identity Provider (IdP) built using **Spring Authorization Server (OAuth 2.1 / OpenID Connect 1.0)**, **Spring Boot**, **Spring Data JPA**, and **PostgreSQL**.

This service acts as the central authentication authority for the microservice architecture. It manages user credentials, handles authentication (login), generates RSA keys, and issues signed **JSON Web Tokens (JWTs)** to clients.

---

## Tech Stack

| Technology            | Version / Detail                      |
|-----------------------|---------------------------------------|
| Java                  | 21                                    |
| Spring Boot           | 3.4.x / 3.5.x                         |
| Identity Provider     | Spring Authorization Server (OAuth 2) |
| Database              | PostgreSQL 12+                        |
| DB Migrations         | Flyway                                |
| Password Hashing      | BCrypt                                |
| Containerisation      | Docker (multi-stage build)            |

---

## Project Structure

```
auth-ms/
├── src/main/java/com/auth/
│   ├── AuthMsApplication.java           # Spring Boot entry point
│   ├── config/
│   │   ├── JwksConfig.java              # RSA Key generation & JWKS endpoint
│   │   └── SecurityConfig.java          # OAuth2 endpoints & registered clients
│   ├── entity/
│   │   └── UserCredential.java          # Entity for usernames, passwords, and roles
│   ├── repository/
│   │   └── UserCredentialRepository.java# Spring Data JPA
│   └── service/
│       └── UserDetailsServiceImpl.java  # Loads users from DB for authentication
├── src/main/resources/
│   ├── application.properties           # Database & server config (Port 9000)
│   └── db/migration/
│       └── V1__create_credentials_table.sql # Flyway migration
├── Dockerfile                           # Docker configuration
└── pom.xml                              # Maven dependencies
```

---

## Prerequisites

1. **Java 21+**
2. **PostgreSQL 12+**
3. **Docker** (optional)

---

## Database & Default User

On startup, Flyway automatically executes `V1__create_credentials_table.sql`. It creates the `user_credentials` table in the `springboot_projects` database.

**Default User Provisioned:**
- **Username:** `admin@example.com`
- **Password:** `password` (Stored securely as BCrypt hash)
- **Roles:** `ROLE_USER,ROLE_ADMIN`

**Default Client Provisioned:**
- **Client ID:** `postman-client`
- **Client Secret:** `secret`
- **Supported Grants:** Authorization Code, Client Credentials, Refresh Token

---

## How to Run

### Locally (Maven)
```bash
mvn clean spring-boot:run
```
The Authorization Server runs on **http://localhost:9000**.

### Using Docker

```bash
# Build the Docker image
docker build -t auth-ms .

# Run the container
docker run -p 9000:9000 \
  -e SPRING_DATASOURCE_URL=jdbc:postgresql://host.docker.internal:5432/springboot_projects \
  -e SPRING_DATASOURCE_USERNAME=admin \
  -e SPRING_DATASOURCE_PASSWORD=admin \
  auth-ms
```

---

## API Endpoints (Standard OAuth 2.1)

| Endpoint | Description |
|---|---|
| `GET /oauth2/jwks` | Returns the public keys used to verify the JWTs (used by `user-ms`) |
| `POST /oauth2/token` | Token endpoint (used for Client Credentials, Refresh Token, etc.) |
| `GET /oauth2/authorize` | Authorization endpoint (Browser redirect for login) |
| `GET /login` | Spring Security standard login page |
| `GET /.well-known/openid-configuration` | OpenID Connect discovery document |

### How to get a Token (Client Credentials Grant)
```bash
curl -X POST http://localhost:9000/oauth2/token \
  -H "Content-Type: application/x-www-form-urlencoded" \
  -u "postman-client:secret" \
  -d "grant_type=client_credentials" \
  -d "scope=read"
```
