# Quick Reference Card

## Project Setup Checklist

```bash
# 1. Install Prerequisites
java -version                    # Java 21+
mvn -version                     # Maven 3.8+
docker --version                 # Docker 20+
docker-compose --version         # Docker Compose 2+

# 2. Start Infrastructure (Run Once)
docker-compose up -d
docker-compose ps                # Verify 7 containers running

# 3. Build Project (Run Once)
mvn clean install -DskipTests

# 4. Start Services (5 Separate Terminals)
# Terminal 1
cd auth-service && mvn spring-boot:run

# Terminal 2
cd api-gateway && mvn spring-boot:run

# Terminal 3
cd ingestion-service && mvn spring-boot:run

# Terminal 4
export OPENAI_API_KEY=sk-your-key-here
cd embedding-service && mvn spring-boot:run

# Terminal 5
cd query-service && mvn spring-boot:run

# 5. Test Setup
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"user1","email":"user1@test.com","password":"pass123"}'

# Expected: 201 Created

curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"user1","password":"pass123"}'

# Expected: 200 OK + JWT token
```

## Service Endpoints

### Auth Service (localhost:8081)

```bash
# Register
POST /api/auth/register
{
  "username": "john",
  "email": "john@example.com",
  "password": "secure_password"
}

# Login
POST /api/auth/login
{
  "username": "john",
  "password": "secure_password"
}
# Returns: JWT token in response
```

### API Gateway (localhost:8080)

```bash
# All routes go through gateway
# Example: Access Ingestion Service
POST /api/ingestion/upload \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"

# Gateway validates JWT and forwards with X-User-Id and X-User-Role headers
```

## Docker Commands

```bash
# Start all
docker-compose up -d

# Stop all
docker-compose down

# View logs
docker-compose logs -f                # All services
docker-compose logs postgres          # Specific service
docker-compose logs -f --tail=100 kafka  # Last 100 lines

# Restart service
docker-compose restart kafka

# Remove containers and volumes
docker-compose down -v

# View running containers
docker-compose ps

# Execute command in container
docker exec ai-copilot-postgres psql -U postgres -d ai_copilot
```

## Maven Commands

```bash
# Build entire project
mvn clean install -DskipTests
mvn clean package -DskipTests

# Build specific module
mvn clean install -DskipTests -pl auth-service

# Run tests
mvn test
mvn test -Dtest=UserRepositoryTest

# Skip tests
mvn clean install -DskipTests

# View dependencies
mvn dependency:tree

# Update dependencies
mvn versions:display-updates

# Clean local cache
rm -rf ~/.m2/repository  # macOS/Linux
rmdir /S %USERPROFILE%\.m2\repository  # Windows
```

## Database Access

```bash
# PostgreSQL
psql postgresql://postgres:postgres123@localhost:5432/ai_copilot

# Common queries
\dt+                                    # List all tables
\d users.users                         # Table structure
SELECT * FROM users.users;
SELECT COUNT(*) FROM documents.documents;
SELECT * FROM query_logs.queries ORDER BY created_at DESC LIMIT 5;

# Redis
redis-cli -h localhost -p 6379
PING                                   # Test connection
KEYS *                                 # List all keys
GET <key>                              # Get value
FLUSHDB                                # Clear cache

# Qdrant
curl http://localhost:6333/health      # Health check
curl http://localhost:6333/collections # List collections
```

## Kafka Operations

```bash
# List topics
docker exec ai-copilot-kafka kafka-topics \
  --bootstrap-server kafka:29092 \
  --list

# Create topic
docker exec ai-copilot-kafka kafka-topics \
  --bootstrap-server kafka:29092 \
  --create \
  --topic document-uploaded \
  --partitions 1 \
  --replication-factor 1

# Describe topic
docker exec ai-copilot-kafka kafka-topics \
  --bootstrap-server kafka:29092 \
  --describe \
  --topic document-uploaded

# View messages (consumer)
docker exec ai-copilot-kafka kafka-console-consumer \
  --bootstrap-server kafka:29092 \
  --topic document-uploaded \
  --from-beginning

# Kafka UI
# Open browser: http://localhost:8090
```

## Useful Linux/macOS Commands

```bash
# Port management
lsof -i :8080                          # Check port 8080
kill -9 <PID>                          # Kill process

# Directory navigation
cd "d:\AI Engineering Knowledge Copilot"
pwd                                    # Current directory
ls -la                                 # List files

# Network testing
curl http://localhost:8080             # Test connection
telnet localhost 5432                  # Test PostgreSQL
nc -zv localhost 6379                  # Test Redis
```

## Windows PowerShell Equivalents

```powershell
# Port management
Get-NetTCPConnection -LocalPort 8080
Stop-Process -Id <PID> -Force

# Change directory
Set-Location "d:\AI Engineering Knowledge Copilot"
Get-Location                           # Current directory
Get-ChildItem                          # List files

# Network testing
Test-NetConnection localhost -Port 8080
Test-NetConnection localhost -Port 5432
```

## Development Workflow

### 1. Making Changes

```bash
# Edit service code
# Example: auth-service/src/main/java/.../AuthService.java

# Rebuild service
cd auth-service
mvn clean package -DskipTests

# If using devtools, restart application is automatic
```

### 2. Running Individual Tests

```bash
# Run all tests in module
cd auth-service
mvn test

# Run specific test class
mvn test -Dtest=AuthServiceTest

# Run specific test method
mvn test -Dtest=AuthServiceTest#testLoginSuccess
```

### 3. Debugging

```bash
# Run with debug flag
cd auth-service
mvn spring-boot:run -Dspring-boot.run.arguments="--debug"

# Then in IDE, set breakpoints and attach debugger
# IDE will connect to port 5005
```

## Common Issues & Solutions

| Issue | Solution |
|-------|----------|
| `Port 8080 already in use` | `lsof -i :8080 && kill -9 <PID>` |
| `Cannot connect to Docker daemon` | Start Docker Desktop |
| `mvn: command not found` | Install Maven or add to PATH |
| `java: command not found` | Install Java 21 and add to PATH |
| `Permission denied` | Use `sudo` for Docker commands |
| `Database connection refused` | Verify PostgreSQL container: `docker ps` |
| `Kafka broker not available` | Check Kafka logs: `docker-compose logs kafka` |

## Important Ports

| Service | Port |
|---------|------|
| API Gateway | 8080 |
| Auth Service | 8081 |
| Ingestion Service | 8082 |
| Embedding Service | 8083 |
| Query Service | 8084 |
| Kafka UI | 8090 |
| PostgreSQL | 5432 |
| Redis | 6379 |
| Qdrant Web UI | 6333 |
| Zookeeper | 2181 |

## Configuration Files

```
docker-compose.yml    ← Infrastructure setup
pom.xml              ← Parent Maven config
├── auth-service/src/main/resources/application.yml
├── api-gateway/src/main/resources/application.yml
├── ingestion-service/src/main/resources/application.yml
├── embedding-service/src/main/resources/application.yml
└── query-service/src/main/resources/application.yml
```

## JWT Token Usage

```bash
# Extract token from login response
export JWT_TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."

# Use with protected endpoints
curl -H "Authorization: Bearer $JWT_TOKEN" \
     http://localhost:8084/api/query/documents

# Decode JWT (online tool)
# https://jwt.io/
```

## Environment Variables

```bash
# Set for Embedding Service
export OPENAI_API_KEY=sk-your-key-here

# Optional Qdrant
export QDRANT_URL=http://localhost:6333
export QDRANT_API_KEY=qdrant-key-123

# Verify
echo $OPENAI_API_KEY
```

## Monitoring Dashboard Links

- **Kafka UI**: http://localhost:8090
- **Qdrant Web**: http://localhost:6333/dashboard
- **PostgreSQL**: Use `psql` client
- **Redis**: Use `redis-cli` client
- **API Gateway**: http://localhost:8080 (main entry point)

## Code Structure Quick Navigation

```
common/               ← Shared utilities
├── dto/            ← API response wrappers
├── util/           ← JWT, helpers
└── event/          ← Kafka events

auth-service/        ← User authentication
├── controller/     ← REST endpoints
├── service/        ← Business logic
├── entity/         ← JPA entities
├── repository/     ← Database access
├── dto/            ← Request/Response DTOs
└── config/         ← Spring Security config

api-gateway/         ← Request routing
├── filter/         ← JWT validation
└── config/         ← Gateway routes

[ingestion|embedding|query]-service/  ← Placeholder services
└── [ServiceName]Application.java
```

## Git Commands (Future)

```bash
# Initialize git (first time)
git init

# Stage and commit
git add .
git commit -m "Phase 1: Complete microservices setup"

# View status
git status
git log --oneline

# Create branch for Phase 2
git checkout -b feature/phase2-ingestion
```

## Performance Tuning (Phase 2)

```yaml
# In application.yml, adjust for production:

# Database
spring.jpa.properties.hibernate.jdbc.batch_size: 20
spring.jpa.properties.hibernate.order_inserts: true
spring.jpa.properties.hibernate.order_updates: true

# Kafka
spring.kafka.producer.acks: all
spring.kafka.consumer.max-poll-records: 100

# Redis
spring.data.redis.timeout: 2000ms
```

## Documentation Files

- **README.md** - Full architecture overview
- **SETUP.md** - Installation guide
- **PHASE1_COMPLETE.md** - What was created
- **QUICK_REFERENCE.md** - This file

---

**Updated**: June 2, 2026
**Author**: Aryan Chandra
**Status**: Phase 1 Complete ✅
