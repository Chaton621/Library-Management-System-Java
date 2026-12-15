# Library Management System

A comprehensive library management system built with Java, featuring a JavaFX desktop client and a Socket-based server. The system provides complete book management, borrowing operations, user management, AI-powered recommendations, and real-time chat functionality.

## Features

- **Book Management**: Add, update, delete, and search books with ISBN, title, author, category
- **Borrowing System**: Borrow and return books with automatic due date tracking
- **User Management**: Support for both regular users and administrators
- **AI Recommendations**: Intelligent book recommendations based on user preferences and reading history
- **Real-time Chat**: User-to-user messaging system
- **Fine Management**: Automatic fine calculation with configurable rate tiers
- **Statistics Dashboard**: Comprehensive statistics for administrators
- **Trending Books**: Display popular books based on borrowing frequency

## Prerequisites

- **Java**: JDK 17 or higher
- **Maven**: 3.6 or higher
- **PostgreSQL**: 12 or higher
- **pgvector Extension** (optional): For enhanced AI recommendation features

## Installation

### 1. Database Setup

1. Install PostgreSQL and create a database:
```sql
CREATE DATABASE library_db;
```

2. Initialize the empty database with `psql`. The bootstrap script loads the base schema and the migrations for fines, rate tiers, and chat:
```bash
psql -U postgres -d library_db -f database/bootstrap.sql
```

3. Import demo data (optional):
```bash
psql -U postgres -d library_db -f database/import_demo_data.sql
```

### 2. Configuration

Set `LIBRARY_DB_PASSWORD` in the terminal that will start the server. Optionally set `LIBRARY_DB_USER` and `LIBRARY_DB_URL` to override the default user (`postgres`) and JDBC URL (`jdbc:postgresql://localhost:5432/library_db`). In PowerShell:

```powershell
$dbPassword = Read-Host "PostgreSQL password" -AsSecureString
$env:LIBRARY_DB_PASSWORD = [System.Net.NetworkCredential]::new("", $dbPassword).Password
```

`application.properties` supplies the connection pool settings. Keep database credentials in the local environment. On the first startup, also set `LIBRARY_ADMIN_PASSWORD` to a new password for the `admin` account.

### 3. Build and install the Maven modules

```bash
mvn clean install
```

Run the command at the repository root so the shared `common` module is available when starting the server and client separately.
On Windows, `完整部署.bat` runs the same build. It expects you to initialize the database first.

## Usage

### Starting the Server

**Option 1: Using batch script (Windows)**
```bash
start-server.bat
```

**Option 2: Using Maven**
```bash
mvn -pl server compile exec:java -Dexec.mainClass="com.library.server.ServerMain" -Dexec.args="9090"
```

The server listens on port 9090 by default. The launch command can pass a different port as its first argument.

### Starting the Client

**Option 1: Using batch script (Windows)**
```bash
start-client.bat
```

**Option 2: Using Maven**
```bash
mvn -pl client compile javafx:run
```

### Default Accounts

On an empty database, the server creates the `admin` account using `LIBRARY_ADMIN_PASSWORD`. Existing databases keep their current accounts. `create_demo_users.sql` is available for a disposable demo database.

### User Operations

**Regular Users can:**
- Search and browse books
- Borrow and return books
- View borrowing history
- Receive AI-powered book recommendations
- Chat with other users
- View personal fines

**Administrators can:**
- Manage books (add, update, delete, import from CSV)
- View all borrowing records
- Manage users (freeze/unfreeze accounts)
- Configure fine rate tiers
- View system statistics
- Send reminders to users
- Manage all user fines

## Project Structure

```
library-system/
├── client/                 # JavaFX client application
│   ├── src/main/java/     # Client source code
│   └── src/main/resources/ # UI resources (CSS, images)
├── server/                 # Socket server application
│   ├── src/main/java/     # Server source code
│   └── src/main/resources/ # Configuration files
├── common/                 # Shared code between client and server
│   └── src/main/java/     # Common protocols and utilities
├── database/               # SQL scripts
│   ├── schema.sql         # Main database schema
│   ├── init_admin.sql     # Admin user initialization
│   └── *.sql              # Additional migration scripts
└── pom.xml                 # Maven parent POM
```

## Technical Details

The JavaFX client sends a request with an operation code and payload over TCP. The server dispatches the request to a service, which reads or writes PostgreSQL through a DAO. The protocol models and JSON utilities live in the shared Maven module.

```text
JavaFX views → SocketClient → Request/Response (common)
                                     ↕ TCP
                               ClientHandler → RequestDispatcher
                                                      ↓
                                               Service → DAO → PostgreSQL
```

### Architecture

- **Client-Server Architecture**: Socket-based communication using TCP
- **Protocol**: Custom JSON-based protocol for request/response
- **Database**: PostgreSQL with connection pooling (HikariCP)
- **UI Framework**: JavaFX 17
- **Build Tool**: Maven 3.x

### Technology Stack

- **Backend**:
  - Java 17
  - PostgreSQL 12+
  - HikariCP (Connection Pooling)
  - Jackson (JSON Processing)
  - SLF4J + Logback (Logging)

- **Frontend**:
  - JavaFX 17
  - CSS for styling

- **AI/ML Features**:
  - Vector embeddings for book recommendations
  - Graph-based recommendation algorithms
  - pgvector extension support (optional)

### Key Components

1. **Protocol Layer** (`common/protocol/`):
   - `OpCode`: Operation codes for all system operations
   - `Request/Response`: JSON-based communication protocol
   - `ErrorCode`: Standardized error handling

2. **Server Services** (`server/service/`):
   - `UserService`: User authentication and management
   - `BookService`: Book CRUD operations
   - `BorrowService`: Borrowing and returning logic
   - `AIRecommendService`: AI-powered recommendations
   - `ChatService`: Real-time messaging
   - `FineService`: Fine calculation and management

3. **Data Access Layer** (`server/dao/`):
   - DAO pattern for database operations
   - Connection pooling with HikariCP
   - Prepared statements for SQL injection prevention

4. **Client Views** (`client/view/`):
   - `LoginView`: User authentication
   - `UserHomeView`: Regular user dashboard
   - `AdminHomeView`: Administrator dashboard
   - `ChatView`: Messaging interface
   - `ReaderDashboardView`: Reading recommendations

### Database Schema

- **users**: User accounts with roles (USER/ADMIN) and status (ACTIVE/FROZEN)
- **books**: Book information with inventory tracking
- **borrow_records**: Borrowing history and status
- **messages**: User-to-user chat messages
- **book_embeddings**: Vector embeddings for AI recommendations (optional)
- **fine_rate_config**: Configurable fine rate tiers

### Security Features

- Password hashing (stored as hash, never plain text)
- SQL injection prevention (PreparedStatement)
- User role-based access control
- Account freeze/unfreeze functionality

### Performance Optimizations

- Database connection pooling (HikariCP)
- Indexed database queries
- Thread pool for concurrent client connections
- Efficient JSON serialization (Jackson)

## Development

### Building from Source

```bash
# Clean and compile all modules
mvn clean compile

# Package as JAR files
mvn clean package

# Run tests
mvn test
```

### Running Tests

```bash
mvn test
```

### Code Style

- Follow Java naming conventions
- Use meaningful variable and method names
- Add JavaDoc comments for public APIs
- Maintain consistent indentation (4 spaces)

## Troubleshooting

### Server won't start

1. Check if port 9090 is already in use:
```bash
netstat -ano | findstr :9090
```

2. Verify the database environment variables in the server terminal

3. Ensure PostgreSQL is running and database exists

### Client can't connect to server

1. Verify server is running and listening on the correct port
2. Check firewall settings
3. Verify server address in client code (default: localhost:9090)

### Database connection errors

1. Verify PostgreSQL is running
2. Check `LIBRARY_DB_PASSWORD` and, if required, `LIBRARY_DB_USER` and `LIBRARY_DB_URL`
3. Ensure database `library_db` exists
4. Verify user has proper permissions

### Encoding issues

The project uses UTF-8 encoding. If you encounter encoding problems:
- Ensure your terminal supports UTF-8
- Check file encoding settings in your IDE
- Windows batch scripts use `chcp 65001` to set UTF-8

## License

The project's original code and documentation are available under the [MIT License](LICENSE). Third-party media and dependencies retain their own terms.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Contact

For questions or issues, please open an issue on GitHub.

