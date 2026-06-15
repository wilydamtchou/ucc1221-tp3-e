# Digi Bank – Workshop 3: Monolithic Spring Boot Architecture (WAR Deployed on WildFly)

## 📌 Context

This workshop consists of rebuilding the Digi Bank platform using **Spring Boot**, while keeping:

- a **modular monolithic architecture**
- a **Maven multi-module project**
- **PostgreSQL** for persistence
- a **WAR packaging**
- a **deployment on WildFly** as an external server

The goal is to show that the same banking system can be implemented with two different tech stacks (Jakarta EE vs Spring Boot) while maintaining the same architecture requirements, modularity, and software quality standards.

---

## 🎯 Learning Objectives

- **A3.1** : Set up a Java 17 + Spring Boot + Maven + PostgreSQL + WildFly environment
- **A3.2** : Create a Spring Boot Maven multi-module project
- **A3.3** : Structure Digi Bank around the following modules:  
  `shared`, `customer`, `account`, `transaction`, `compliance`, `index`, `app`
- **A3.4** : Configure PostgreSQL + WildFly datasource
- **A3.5** : Develop JPA entities, Spring Data repositories, services, and REST controllers
- **A3.6** : Produce a Spring Boot WAR via `SpringBootServletInitializer`
- **A3.7** : Write and run JUnit unit tests
- **A3.8** : Write and run BDD scenarios with Cucumber
- **A3.9** : Deploy the application on WildFly and validate its operation

---

## Project Description

Cloud Architecture

Practical Work: Red Thread Project

Professional Bachelor's Degree in Cloud Computing
Université des Montagnes

By Ing. Willy Damtchou

June 2026

### General Overview

As part of this course, the practical work is based on a red thread project called Digi Bank, corresponding to the implementation of the core banking system of a new digital bank called Digi Bank. This project serves as a common foundation for all workshops, enabling students to progressively build a coherent vision of a cloud architecture applied to a real, critical, and scalable system. The goal is not only to manipulate theoretical concepts, but to apply them to a modern banking platform that faces strong requirements for modularity, security, availability, compliance, and scalability.

Digi Bank is a digital bank in its launch phase. It aims to offer individual and professional clients a fully digitalized banking experience, accessible via web and mobile, with a seamless, secure, and continuously available service. To achieve this, it must implement a Digital Core Banking System — a centralized and digitized platform capable of managing essential banking operations and orchestrating the bank's main services.

### Definition of the Digi Bank System

Digi Bank is the central banking system of Digi Bank. It forms the application core that handles the bank's critical operations, including customer management, accounts, transactions, payments, credit products, and compliance controls. Unlike a traditional monolithic application, Digi Bank is designed as a modern, modular, and open platform capable of evolving over time, integrating with external partners, and supporting progressive business growth.

The system is built on modern cloud architecture principles. This means it must be designed to be deployed in a distributed environment, to support concurrent access, to continue functioning despite certain failures, and to integrate security from the design phase. Eventually, the platform will be able to open up to fintech partners, third-party payment services, scoring solutions, and open banking interfaces via APIs.

### Mission Assigned to Students

Students are tasked with progressively designing the target architecture of Digi Bank for Digi Bank. The goal is not to develop a complete banking system in all its technical dimensions, but to propose — workshop by workshop — a coherent, justified, and business-appropriate architecture. Each workshop will enrich the same project, evolving the understanding of the system from initial scoping to advanced structuring, robustness, and security choices.

Students must therefore think like an architecture team responsible for preparing the bank's central digital platform. They will need to analyze requirements, identify core functions, structure components, propose communication mechanisms, account for load and availability constraints, and integrate security and compliance requirements.

### Main System Functions

The Digi Bank system must cover at minimum the following functions:
- **Customer management**: creation and update of customer profiles, personal information management, customer status, and administrative history.
- **Account management**: opening, viewing, updating, and closing bank accounts.
- **Transaction and payment management**: transfers, deposits, withdrawals, payments, and transaction history.
- **Credit and loans**: recording requests, tracking installments, and managing the credit product lifecycle.
- **Compliance and security**: integration of KYC and AML mechanisms, access control, logging, and traceability.
- **Open banking and API management**: controlled exposure of certain functions to external partners or authorized third-party services.

These functions should not be seen as mere technical modules, but as business domains that will guide architectural decisions across successive workshops.

### Project Constraints and Requirements

The Digi Bank system must meet several structural requirements, directly related to the sensitive nature of a banking system:
- **High availability**: essential functions must remain accessible with minimal interruption.
- **Transaction reliability**: critical operations must be processed consistently and traceably.
- **Strong security**: access, data, and exchanges must be protected from the design phase.
- **Scalability**: the system must support progressive growth in the number of clients and operations.
- **Resilience**: the platform must limit the impact of partial failures and continue to operate acceptably.
- **Compliance**: certain functions must adhere to regulatory constraints related to identity, fraud prevention, and data protection.
- **Openness and integration**: the system must be able to interact with external services via controlled APIs.

These constraints explain why the Digi Bank project is particularly well-suited to a cloud architecture course: it forces students to connect business needs with the most important non-functional requirements of modern systems.

### Why Is This Workshop Important?

In Workshop 2, you built Digi Bank with **Jakarta EE**.  
In this workshop, you will rebuild **the exact same system**, but with **Spring Boot**.

👉 This allows you to compare two different technical approaches  
👉 … while keeping the same architecture and the same business requirements  
👉 … just as a real software architecture team would do

---

## UCC 122-1 Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Digi Bank Application                         │
│                      (digibank-app WAR)                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐  │
│  │   Customer      │  │    Account       │  │   Transaction    │  │
│  │    Module       │  │     Module       │  │     Module       │  │
│  ├─────────────────┤  ├─────────────────┤  ├─────────────────┤  │
│  │ • Entity        │  │ • Entity        │  │ • Entity        │  │
│  │ • Repository    │  │ • Service       │  │ • Service       │  │
│  │ • Service       │  │ • REST Resource │  │ • REST Resource │  │
│  │ • REST Resource │  │                 │  │                 │  │
│  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘  │
│           │                    │                    │             │
│  ┌────────────────────────────────────────────────┐              │
│  │         Compliance Module  │   Index Module   │              │
│  ├────────────────────────────────────────────────┤              │
│  │ • Service         │ • REST Resource            │              │
│  │ • REST Resource   │                            │              │
│  └────────────────────────────────────────────────┘              │
│           │                                                      │
│  ┌────────▼────────────────────────────────────────────────┐    │
│  │              Shared Module (digibank-shared)            │    │
│  ├─────────────────────────────────────────────────────────┤    │
│  │  • BaseEntity (JPA @MappedSuperclass)                   │    │
│  │  • ApiResponse (common DTO)                             │    │
│  └─────────────────────────────────────────────────────────┘    │
│           │                                                      │
│  ┌────────▼──────────────────────────────────────┐              │
│  │      JAX-RS / DigiBankApplication             │              │
│  │      @ApplicationPath("/api")                 │              │
│  └────────┬───────────────────────────────────────┘              │
│           │                                                      │
│  ┌────────▼──────────────────────────────────────┐              │
│  │   JPA Persistence Unit (digibankPU)           │              │
│  │   + Hibernate ORM + Infinispan Cache          │              │
│  └────────┬───────────────────────────────────────┘              │
│           │                                                      │
├─────────────────────────────────────────────────────────────────┤
│  WildFly 33.0.2.Final Application Server                         │
├─────────────────────────────────────────────────────────────────┤
│           │                                                      │
│  ┌────────▼──────────────────────────────────────┐              │
│  │     JDBC DataSource (java:/jdbc/DigiBankDS)   │              │
│  │     PostgreSQL Driver Module                  │              │
│  └────────┬───────────────────────────────────────┘              │
│           │                                                      │
├─────────────────────────────────────────────────────────────────┤
│                      PostgreSQL Database                         │
│                    (digibank_db / digibank_user)                │
└─────────────────────────────────────────────────────────────────┘
```

---

## Maven Multi-Module Project Structure

```
digibank-parent/
├── pom.xml (parent – manages versions and shared dependencies)
│
├── digibank-shared/              (Shared infrastructure)
│   ├── pom.xml
│   └── src/main/java/com/digibank/shared/
│       └── model/
│           └── BaseEntity.java
│       └── dto/
│           └── ApiResponse.java
│
├── digibank-customer/            (Customer management)
│   ├── pom.xml
│   └── src/main/java/com/digibank/customer/
│       ├── model/
│       │   └── Customer.java
│       ├── repository/
│       │   └── CustomerRepository.java
│       ├── service/
│       │   └── CustomerService.java
│       └── api/
│           └── CustomerController.java
│
├── digibank-account/             (Account management)
│   ├── pom.xml
│   └── src/main/java/com/digibank/account/
│       ├── model/
│       │   └── Account.java
│       ├── service/
│       │   └── AccountService.java
│       └── api/
│           └── AccountController.java
│
├── digibank-transaction/         (Transaction management)
│   ├── pom.xml
│   └── src/main/java/com/digibank/transaction/
│       ├── model/
│       │   └── Transaction.java
│       ├── service/
│       │   └── TransactionService.java
│       └── api/
│           └── TransactionController.java
│
├── digibank-compliance/          (Compliance checks)
│   ├── pom.xml
│   └── src/main/java/com/digibank/compliance/
│       ├── service/
│       │   └── ComplianceService.java
│       └── api/
│           └── ComplianceController.java
│   └── src/test/java/com/digibank/compliance/
│       ├── service/
│       │   └── ComplianceServiceTest.java
│       ├── steps/
│       │   └── ComplianceSteps.java
│       └── RunCucumberTest.java
│   └── src/test/resources/
│       └── features/
│           └── compliance.feature
│
├── digibank-index/               (API entry point)
│   ├── pom.xml
│   └── src/main/java/com/digibank/index/
│       └── web/
│           └── IndexController.java
│   └── src/main/resources/templates/
│       └── index.html
│
└── digibank-app/                 (Assembly module – WAR)
    ├── pom.xml (finalName: digibank-app)
    └── src/main/
        ├── java/com/digibank/app/
        │   └── DigiBankApplication.java
        └── resources/
            └── application.properties
```

---

## Technical Prerequisites

- **JDK 17** or compatible with Spring Boot 3.5.15
- **Apache Maven 3.9+**
- **PostgreSQL 18+**
- **WildFly 33.0.2.Final**
- **IntelliJ IDEA** or **Visual Studio Code**
- **Git**

### Verification Commands

```bash
java -version       # Java 17.0.16
mvn -version        # Maven 3.9.11
psql --version      # PostgreSQL 18.4
```

---

## Installation and Configuration

### 1. PostgreSQL Database Configuration

```sql
CREATE DATABASE digibank_db;
CREATE USER digibank_user WITH PASSWORD 'digibank_pwd';
GRANT ALL PRIVILEGES ON DATABASE digibank_db TO digibank_user;
```

### 2. WildFly 33.0.2.Final Configuration

#### 2.1 Download and Installation

```bash
# Download WildFly 33.0.2.Final
# https://github.com/wildfly/wildfly/releases/download/33.0.2.Final/wildfly-33.0.2.Final.zip
```

#### 2.2 PostgreSQL Driver Installation

1. Create the module directory:
```bash
mkdir -p WILDFLY_HOME/modules/system/layers/base/org/postgresql/main/
```

2. Place `postgresql-42.7.11.jar` and the `module.xml` file:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<module xmlns="urn:jboss:module:1.5" name="org.postgresql">
    <resources>
        <resource-root path="postgresql-42.7.11.jar"/>
    </resources>
    <dependencies>
        <module name="javax.api"/>
        <module name="javax.transaction.api"/>
    </dependencies>
</module>
```

#### 2.3 Datasource Configuration

Edit `WILDFLY_HOME/standalone/configuration/standalone.xml`:

```xml
<datasource jndi-name="java:/jdbc/DigiBankDS" pool-name="DigiBankDS" enabled="true" use-java-context="true">
    <connection-url>jdbc:postgresql://localhost:5432/digibank_db</connection-url>
    <driver>postgresql</driver>
    <security user-name="digibank_user" password="digibank_pwd"/>
</datasource>

<driver name="postgresql" module="org.postgresql">
    <driver-class>org.postgresql.Driver</driver-class>
</driver>
```

#### 2.4 Admin User Creation

```bash
WILDFLY_HOME/bin/add-user.sh
# Management User
# username: admin
# password: admin
```

---

## Build and Deployment

### Full Compilation

```bash
cd digibank-parent-spring
mvn clean install
```

### Deployment with WildFly (start WildFly first)

#### Via Maven Plugin

```bash
mvn clean install wildfly:deploy
```

#### Via Manual Copy

```bash
cp digibank-app/target/digibank-app.war \
   WILDFLY_HOME/standalone/deployments/
```

### Starting WildFly

```bash
# macOS / Linux
WILDFLY_HOME/bin/standalone.sh

# Windows
WILDFLY_HOME\bin\standalone.bat
```

---

## Running and Testing

### Application Access URL

```
http://localhost:8080/digibank-app
```

REST endpoints are accessible under `/api/`:

```
http://localhost:8080/digibank-app/api/
```

### REST Request Examples

#### 1. Index (welcome)
```bash
curl http://localhost:8080/digibank-app/api/index
```

**Response**: `Welcome to Digi Bank API`

#### 2. Create a customer
```bash
curl -X POST http://localhost:8080/digibank-app/api/customers \
  -H "Content-Type: application/json" \
  -d '{"firstName":"Ali","lastName":"Diallo","email":"ali.diallo@digibank.com"}'
```

#### 3. List customers
```bash
curl http://localhost:8080/digibank-app/api/customers
```

#### 4. Create an account
```bash
curl -X POST http://localhost:8080/digibank-app/api/accounts \
  -H "Content-Type: application/json" \
  -d '{"accountNumber":"ACC001","balance":5000.0}'
```

#### 5. Validate a compliance amount
```bash
curl http://localhost:8080/digibank-app/api/compliance/validate/5000
curl http://localhost:8080/digibank-app/api/compliance/validate/25000
```

### JUnit Tests

```bash
mvn test
```

Runs:
- `ComplianceServiceTest` (unit tests for the compliance service)
- Other present unit tests

### Cucumber Tests (BDD)

```bash
mvn test -pl digibank-compliance
```

Runs the BDD scenarios defined in `compliance.feature`:
- Compliant amount (≤ 10000) ✅
- Non-compliant amount (> 10000) ❌

---

## Maven Configuration – Key Points

### Parent POM (digibank-parent/pom.xml)

- **Manages versions**: JDK 17, SpringBoot 3.5.15, JUnit 5.10.2, Cucumber 7.15.0, JUnit Platform 1.10.2
- **PluginManagement**: WildFly Maven Plugin 5.0.0.Final

### App Module POM (digibank-app/pom.xml)

- **Packaging**: `war`
- **finalName**: `digibank-app` (determines the file name and URL)
- **Dependencies**: All modules (shared, customer, account, transaction, compliance, index)
- **WildFly Plugin**: to enable deployment

---

## Issues Encountered and Solutions

### 1. Artifact not found: `junit-platform-suite-api:pom:5.10.2`

**Cause**: The `junit-platform-suite-api` dependency is present but the implementation is missing.

**Solution**: Add `junit-platform-suite` to `digibank-compliance/pom.xml`:
```xml
<dependency>
    <groupId>org.junit.platform</groupId>
    <artifactId>junit-platform-suite</artifactId>
    <version>${junit.platform.version}</version>
    <scope>test</scope>
</dependency>
```

### 2. WildFly Plugin Not Found

**Cause**: Plugin not declared in `pluginManagement` at the parent level.

**Solution**: Add `<build><pluginManagement>` to the parent POM.

---

## Deployment File

### WAR Location on WildFly

Once deployed, the WAR file is located in the **content repository**:

```
WILDFLY_HOME/standalone/data/content/f3/29ba2a18abdf4a5b5d34ac79689e4bc4af4c1f/content
```

The `standalone/deployments/` directory remains empty in **managed** mode.

---

## Technologies Used

| Component      | Version      | Role |
|----------------|--------------|------|
| Java           | 17.0.16      | Programming language |
| SpringBoot     | 3.5.15       | Enterprise framework |
| Maven          | 3.9.11       | Build and dependency management |
| PostgreSQL     | 18.4         | Database |
| WildFly        | 33.0.2.Final | Application server |
| Hibernate      | 6.4.4.Final  | ORM / JPA persistence |
| JUnit          | 5.10.2       | Testing framework |
| Cucumber       | 7.15.0       | BDD framework |
| JUnit Platform | 1.10.2       | Test execution runner |

---

## Deliverables and Results

✅ A functional Spring Boot multi-module project  
✅ An operational PostgreSQL database  
✅ A WAR deployed on WildFly  
✅ Accessible REST endpoints  
✅ Runnable JUnit and Cucumber tests  
✅ A clean, clear, and professional architecture

---

## Next Steps

- Add Spring Security + JWT
- Add Swagger / OpenAPI
- Add Actuator for monitoring
- Add integration tests
- Prepare a microservices version (Workshop 4)