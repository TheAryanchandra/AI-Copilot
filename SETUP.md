# Setup Guide - AI Engineering Knowledge Copilot

Complete step-by-step guide to set up the project locally.

## Prerequisites Installation

### 1. Install Java 21

**Windows (using Chocolatey):**
```bash
choco install openjdk21
java -version
```

**macOS (using Homebrew):**
```bash
brew install openjdk@21
# Add to PATH
echo 'export PATH="/opt/homebrew/opt/openjdk@21/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
java -version
```

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get update
sudo apt-get install openjdk-21-jdk
java -version
```

### 2. Install Maven 3.8+

**Windows:**
```bash
choco install maven
mvn -v
```

**macOS:**
```bash
brew install maven
mvn -v
```

**Linux:**
```bash
sudo apt-get install maven
mvn -v
```

### 3. Install Docker & Docker Compose

**Windows & macOS:**
- Download Docker Desktop from https://www.docker.com/products/docker-desktop
- Installation includes Docker Compose

**Linux (Ubuntu):**
```bash
sudo apt-get install docker.io docker-compose
sudo usermod -aG docker $USER
newgrp docker
```

Verify installation:
```bash
docker --version
docker-compose --version
```

### 4. Get OpenAI API Key

1. Go to https://platform.openai.com/account/api-keys
2. Create a new API key
3. Save it securely (you'll need it for embedding service)

## Project Setup

### Step 1: Clone or Download the Project

```bash
# If using git
git clone <repository-url>
cd AI\ Engineering\ Knowledge\ Copilot

# Or navigate to your project directory
cd "d:\AI Engineering Knowledge Copilot"
```

### Step 2: Start Infrastructure Services

```bash
# From project root directory
docker-compose up -d

# Verify all services started
docker-compose ps

# Expected output: 7 services running
# - postgres
# - redis
# - qdrant
# - zookeeper
# - kafka
# - kafka-ui
```

**Verify services:**
- PostgreSQL: `telnet localhost 5432`
- Redis: `redis-cli -h localhost -p 6379 PING` → PONG
- Qdrant: `curl http://localhost:6333/health`
- Kafka: http://localhost:8090 (Kafka UI)
- Zookeeper: `telnet localhost 2181`

### Step 3: Build the Project

```bash
# Clean and build all modules
mvn clean install -DskipTests

# Expected: BUILD SUCCESS

# If you see BUILD FAILURE, check:
# - Java version: mvn -version
# - Maven cache issues: rm -rf ~/.m2/repository
# - Network connectivity: ping repo1.maven.org
```

### Step 4: Start Services (5 Terminals)

**Terminal 1 - Auth Service:**
```bash
cd auth-service
mvn spring-boot:run

# Expected log: "Tomcat started on port(s): 8081"
```

**Terminal 2 - API Gateway:**
```bash
cd api-gateway
mvn spring-boot:run

# Expected log: "Tomcat started on port(s): 8080"
```

**Terminal 3 - Ingestion Service:**
```bash
cd ingestion-service
mvn spring-boot:run

# Expected log: "Tomcat started on port(s): 8082"
```

**Terminal 4 - Embedding Service:**
```bash
# Set your OpenAI API key
export OPENAI_API_KEY=sk-your-key-here

cd embedding-service
mvn spring-boot:run

# Expected log: "Tomcat started on port(s): 8083"
```

**Terminal 5 - Query Service:**
```bash
cd query-service
mvn spring-boot:run

# Expected log: "Tomcat started on port(s): 8084"
```

## Testing the Setup

### Test 1: Health Checks

```bash
# Auth Service
curl http://localhost:8081/actuator/health 2>/dev/null | jq .

# API Gateway
curl http://localhost:8080 2>/dev/null || echo "Gateway ready"

# Kafka UI
open http://localhost:8090  # or navigate in browser
```

### Test 2: Registration

```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "secure_password_123"
  }'

# Expected response:
# {
#   "status": 201,
#   "message": "User registered successfully",
#   "data": {
#     "id": 2,
#     "username": "john_doe",
#     "email": "john@example.com",
#     "role": "USER",
#     "isActive": true
#   }
# }
```

### Test 3: Login

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "password": "secure_password_123"
  }'

# Expected response includes JWT token:
# {
#   "status": 200,
#   "message": "Login successful",
#   "data": {
#     "userId": 2,
#     "username": "john_doe",
#     "email": "john@example.com",
#     "role": "USER",
#     "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
#   }
# }

# Save the token for next tests
export JWT_TOKEN="your-token-here"
```

### Test 4: Protected Endpoint

```bash
curl -X GET http://localhost:8084/api/query/status \
  -H "Authorization: Bearer $JWT_TOKEN"

# If you see 401 Unauthorized, your JWT is invalid or expired
# If you get a response, the gateway JWT validation is working!
```

## Using Makefile (Optional)

If you're on macOS/Linux, use the convenient Makefile:

```bash
# View all available commands
make help

# Quick start everything
make quick-start

# Individual commands
make docker-up          # Start infrastructure
make build              # Build all services
make run-auth           # Run auth service
make docker-logs        # View logs
```

## Troubleshooting

### Issue: Port Already in Use

```bash
# Find process using port (e.g., 8080)
lsof -i :8080  # macOS/Linux
netstat -ano | findstr :8080  # Windows

# Kill process
kill -9 <PID>  # macOS/Linux
taskkill /PID <PID> /F  # Windows
```

### Issue: Docker Container Exits Immediately

```bash
# View logs
docker-compose logs postgres  # Replace with service name
docker-compose logs kafka

# Common issues:
# - Volume permissions: sudo chown -R $USER:$USER data/
# - Disk space: docker system prune
# - Memory: Increase Docker memory allocation
```

### Issue: Maven Build Fails

```bash
# Clear cache
rm -rf ~/.m2/repository

# Rebuild
mvn clean install -DskipTests -U

# For specific errors, check:
mvn clean install -X  # Verbose output
```

### Issue: Cannot Connect to PostgreSQL

```bash
# Verify container is running
docker ps | grep postgres

# Connect directly to container
docker exec -it ai-copilot-postgres psql -U postgres -d ai_copilot

# Check if port is accessible
nc -zv localhost 5432  # macOS/Linux
Test-NetConnection localhost -Port 5432  # Windows
```

### Issue: Kafka Connection Issues

```bash
# Check Kafka logs
docker-compose logs kafka

# Verify topics
docker exec ai-copilot-kafka kafka-topics \
  --bootstrap-server kafka:29092 \
  --list

# Create test topic
docker exec ai-copilot-kafka kafka-topics \
  --bootstrap-server kafka:29092 \
  --create \
  --topic test-topic \
  --partitions 1 \
  --replication-factor 1
```

### Issue: OpenAI API Key Errors

```bash
# Verify key is set
echo $OPENAI_API_KEY

# Check embedding service logs
grep -i "openai\|401\|401" logs/embedding-service.log

# Key format should be: sk-xxxxxxxxxxxxxxxx
```

## Database Access

### PostgreSQL Admin Access

```bash
# Connect to database
psql postgresql://postgres:postgres123@localhost:5432/ai_copilot

# Common commands
\dt+                    # List tables
\d users.users         # Describe table
SELECT * FROM users.users;
\q                     # Quit
```

### Redis CLI Access

```bash
redis-cli -h localhost -p 6379

# Common commands
PING                   # Test connection
KEYS *                 # List all keys
GET <key>              # Get value
DEL <key>              # Delete key
FLUSHDB                # Clear database
EXIT                   # Quit
```

### Qdrant Web UI

- Open browser: http://localhost:6333/dashboard
- View collections and vectors

## Next Steps

1. **Create Admin User** (already seeded):
   - Username: `admin`
   - Password: `admin123`

2. **Explore Kafka UI**:
   - Visit http://localhost:8090
   - Monitor topics and messages

3. **Start Phase 2** - Implement services:
   - Document upload endpoint
   - Chunking strategy
   - Embedding pipeline
   - Query service

4. **Build React Dashboard**:
   - Real-time ingestion status
   - Query interface
   - Analytics display

## Development Tips

1. **Hot Reload** (Optional for faster development):
   ```bash
   # Add to each service pom.xml
   <dependency>
       <groupId>org.springframework.boot</groupId>
       <artifactId>spring-boot-devtools</artifactId>
       <scope>runtime</scope>
   </dependency>
   ```

2. **Check Service Dependencies**:
   ```bash
   mvn dependency:tree
   ```

3. **Format Code**:
   ```bash
   mvn spotless:apply  # If spotless plugin is configured
   ```

4. **Run Specific Tests**:
   ```bash
   mvn test -Dtest=UserRepositoryTest
   ```

## Environment File (.env)

Create `.env` file in project root:

```env
# OpenAI
OPENAI_API_KEY=sk-your-key-here

# Optional: Qdrant
QDRANT_URL=http://localhost:6333
QDRANT_API_KEY=qdrant-key-123

# Optional: Database
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres123
POSTGRES_DB=ai_copilot

# Optional: Redis
REDIS_HOST=localhost
REDIS_PORT=6379
```

Then load in terminal:
```bash
# macOS/Linux
set -a && source .env && set +a

# Windows (PowerShell)
Get-Content .env | ForEach-Object {
  $key, $value = $_ -split '=', 2
  [Environment]::SetEnvironmentVariable($key, $value)
}
```

## Success Checklist

- [ ] Java 21 installed and verified
- [ ] Maven installed and verified
- [ ] Docker Desktop running
- [ ] All 7 containers started (`docker-compose ps`)
- [ ] Build successful (`mvn clean install -DskipTests`)
- [ ] Auth service running on port 8081
- [ ] API Gateway running on port 8080
- [ ] Successfully registered a user
- [ ] Successfully logged in and got JWT token
- [ ] Gateway validates JWT for protected endpoints

## Need Help?

1. Check logs: `docker-compose logs <service>`
2. Check README.md for architecture details
3. Test individual services with curl examples
4. Verify prerequisites are installed correctly

---

**Ready?** Go to README.md for full documentation.
