# 🚀 How to Run the Proof of Concept (Docker Version)

**Prerequisites:**

- Docker engine installed

**Instructions:**

- Clone the repository to your preferred folder
- Add a following volumes with command `docker volume add`:
  - `aodb_test3-pgdata`
  - `aodb_test3-mongodata`
  - `aodb_test3-neo4jdata`
- Add a following networks with command `docker network add`:
  - `aodb_test3-network`
  - `aodb_test3-network-internal`
- Run  `docker compose up -d`
- Visit the site on  port `30100`

---

# ☕ BrewLedger: Unified Polyglot Architecture - Proof of Concept (PoC)

**Institution:** Polytechnic University of the Philippines – Open University System (PUP-OUS)  
**Program:** Master of Science in Information Technology (MSIT)  
**Course:** Advanced Database Operations (AODB)  
**Team:** Team Ikigai  
**Members:**
- **Bonete, Jan Andrian Von Barrientos**
- **Molde, Sheilla Mae Sison**
- **Caraig, Norman Regalado**
- **Pacionista, Raymond De Guzman**
- **Benibe, Kenneth**

---

## 📌 Executive Summary

This Proof of Concept (PoC) materializes the **TO-BE Data Architecture** formulated in `AODB_Group2_Phase4_Bonete_JanAndrianVon_B..docx.pdf` and maps directly to the operational specifications in `BrewLedger_Process_Module_Map.xlsx`.

BrewLedger implements **Polyglot Persistence**, using **PostgreSQL** as the authoritative ACID System of Record, complemented by specialized satellite data stores (**MongoDB**, **Redis**, **Neo4j**, and **pgvector**) to achieve zero dirty reads, high concurrency, relationship traversal, and semantic intelligence.

---

## 🗂️ Proof of Concept Artifacts

| File | Type | Description |
| :--- | :--- | :--- |
| **[`index.html`](file:///c:/Users/Leaf/Desktop/Group2/index.html)** | Interactive Web PoC | Self-contained, full-fidelity application showcasing all 6 business modules, 5 polyglot databases, and 3 architecture scenarios. |
| **[`start_poc.ps1`](file:///c:/Users/Leaf/Desktop/Group2/start_poc.ps1)** | PowerShell Script | Lightweight zero-dependency embedded HTTP server runner (`http://localhost:8080`). |
| **[`brewledger_schema.sql`](file:///c:/Users/Leaf/Desktop/Group2/brewledger_schema.sql)** | PostgreSQL DDL | Complete SQL schema for all **19 relational entities** with primary keys, foreign keys, check constraints, and indexes. |
| **[`brewledger_seed_data.sql`](file:///c:/Users/Leaf/Desktop/Group2/brewledger_seed_data.sql)** | PostgreSQL DML | Comprehensive, realistic seed records for Philippine branches (Makati, BGC, PUP Manila, QC), coffee recipes, and suppliers. |
| **[`brewledger_mongodb_catalog.json`](file:///c:/Users/Leaf/Desktop/Group2/brewledger_mongodb_catalog.json)** | MongoDB Document | Flexible catalog documents with roast profiles, merchandising badges, options/adders, and nutrition/allergens. |
| **[`brewledger_neo4j_graph.cypher`](file:///c:/Users/Leaf/Desktop/Group2/brewledger_neo4j_graph.cypher)** | Neo4j Cypher | Knowledge graph definition with nodes (`Product`, `Ingredient`, `Supplier`, `Branch`, `Recipe`) and edges (`USES`, `SUPPLIED_BY`, etc.). |
| **[`brewledger_pgvector.sql`](file:///c:/Users/Leaf/Desktop/Group2/brewledger_pgvector.sql)** | pgvector Schema | Vector embeddings table with HNSW index and cosine similarity queries for GraphRAG decision support. |

---

## 🏛️ Polyglot Persistence Mapping

As established in the Phase 4 specification:

```
+---------------------------------------------------------------------------------------+
|                                    CHANNELS                                           |
|       In-Store POS      |       Foodpanda / Grab       |       Manager Portal         |
+---------------------------------------------------------------------------------------+
                                           │
                                           ▼ (REST API Gateway)
+---------------------------------------------------------------------------------------+
|                         BREWLEDGER BUSINESS MICROSERVICES                             |
|  Sales/POS  │ Inventory  │ Procurement  │ Menu/Pricing │ Transfer │ Equipment │ Waste |
+---------------------------------------------------------------------------------------+
     │              │             │              │            │           │        │
     ▼              ▼             ▼              ▼            ▼           ▼        ▼
┌───────────────────────────────────────────────────────────────────────────────────────┐
│                      POSTGRESQL (ACID SYSTEM OF RECORD)                              │
│  - 19 Authoritative Relational Tables (BRANCH, STAFF, STOCK_BATCH, SALE_ORDER, etc.)  │
└──────────────────────────────────────┬────────────────────────────────────────────────┘
                                       │ Committed Domain Events
       ┌───────────────────────────────┼──────────────────────────────┐
       ▼                               ▼                              ▼
┌──────────────┐              ┌─────────────────┐             ┌────────────────┐
│    REDIS     │              │     NEO4J       │             │    MONGODB     │
│ In-Memory    │              │ Knowledge Graph │             │ Flexible Menu  │
│ Availability │              │  Relationships  │             │ Merchandising  │
└──────────────┘              └────────┬────────┘             └────────────────┘
                                       │ (GraphRAG)
                                       ▼
                              ┌─────────────────┐
                              │    PGVECTOR     │
                              │ Dense Semantic  │
                              │   Embeddings    │
                              └─────────────────┘
```

### Database Responsibilities:
1. **PostgreSQL (RDBMS - ACID)**:
   - System of Record for: Sales, Payments, Inventory Movements, Purchase Orders, Goods Receipts, Transfers, Suppliers, Equipment, Waste, and Audit Logs.
   - Preserves business correctness through atomic transactions (`BEGIN ... COMMIT / ROLLBACK`).
2. **MongoDB (Document Store - BASE)**:
   - Flexible menu descriptions, display content, roast profiles, merchandising badges, variant modifiers (oat milk adder, sizing), and version metadata (`v2.4.0`).
3. **Redis (In-Memory Key-Value)**:
   - Sub-millisecond operational reads: session state, menu versions, and branch availability snapshots (`avail:{branch_id}:{item_id}`).
   - Low-stock replenishment signals (`low_stock:{branch_id}:{ingredient_id}`).
4. **Neo4j (Property Graph Store)**:
   - Multi-hop relationship graph:
     - `(:Product)-[:HAS_RECIPE]->(:Recipe)-[:USES {qty, unit}]->(:Ingredient)`
     - `(:Ingredient)-[:SUPPLIED_BY]->(:Supplier)`
     - `(:Ingredient)-[:SUBSTITUTE_FOR]->(:Ingredient)`
     - `(:Product)-[:AVAILABLE_AT]->(:Branch)`
5. **pgvector (Vector Store)**:
   - 384-dimensional dense semantic embeddings for natural-language product discovery, supplier knowledge, and equipment maintenance SOPs.

---

## 💼 Demonstration of the 6 Core Business Modules

The interactive application in `index.html` implements all 6 modules mapped in Sheet 1 of `BrewLedger_Process_Module_Map.xlsx`:

| # | Business Process | BrewLedger Module | Target Data Stores | Key Capabilities in PoC |
| :-: | :--- | :--- | :--- | :--- |
| **1** | Procurement & Receiving | **Supplier Ordering** | PostgreSQL, Neo4j, pgvector | Create PO, Branch Manager approval, Goods Receipt crediting stock batches, Invoice generation. |
| **2** | Sales & Order Taking | **PoS & Checkout** | PostgreSQL, Redis, MongoDB | Multi-channel ordering (In-Store, Grab, Foodpanda), recipe stock validation, atomic sale commit, Redis cache sync. |
| **3** | Stock Transfer & Movement | **Inventory Transfer** | PostgreSQL, Redis | Inter-branch inventory dispatch and receipt, batch qty balance updates, movement audit trail. |
| **4** | Equipment Maintenance | **Equipment Care** | PostgreSQL | Branch equipment registry, warranty expiration tracking, maintenance ticket dispatch, vendor repair cost logging. |
| **5** | Menu & Pricing Management | **Menu & Pricing** | MongoDB, Neo4j, pgvector | Dynamic menu document explorer, category filters, allergen tracking, GraphRAG semantic queries. |
| **6** | Stock Count, Waste & Disposal | **Stock Count & Waste** | PostgreSQL, Redis | Discard spillage/expired stock, update batch qty on hand, log reasons to `WASTE_LOG`, trigger low-stock alerts. |

---

## 🎬 The 3 Architectural Scenarios (Phase 4 Validation)

The PoC includes a dedicated **Interactive Scenarios Engine** verifying the 3 exact architecture flows:

### Scenario 1: Sale to Inventory (Core User Journey)
1. **Customer Order**: In-Store or Delivery (Grab/Foodpanda).
2. **Validate Menu & Price**: Verified against centralized catalog.
3. **Stock Available?**: Sub-millisecond Redis read (`avail:b1:p2`).
4. **Checkout & Complete Sale**: Customer authorizes payment.
5. **PostgreSQL Atomic Write**: Atomically inserts `sale_order` and `sale_line`.
6. **Deduct Recipe Ingredients**: Batches deducted via FIFO bill-of-materials (`recipe_line`).
7. **Refresh Redis Availability**: Domain event publishes updated cache.
8. **Low Stock Alert?**: Evaluates if batch quantity falls below `reorder_level`.
9. **Manager Replenishment View**: Alerts Branch Manager dashboard for restock.

### Scenario 2: AI/ML Data Flow - Grounded Retrieval (GraphRAG)
- **Goal**: Decision support for supply chain disruptions, substitution policies, and equipment maintenance.
- **Mechanism**:
  1. **pgvector**: Retrieves semantically similar supplier or product chunks.
  2. **Neo4j**: Traverses explicit multi-hop dependencies (`Supplier -> Ingredient -> Recipe -> Product -> Branch`).
  3. **Retrieval Orchestrator**: Fuses vector match with graph path into a grounded context.
  4. **Advisory Decision**: Provides actionable recommendations to managers without directly modifying transactional tables.

### Scenario 3: Multi-Database Transaction (ACID vs. BASE Resilience)
- **Goal**: Demonstrate how PostgreSQL preserves business correctness during network or stock failures.
- **Mechanism**:
  - **Success Path**: PostgreSQL commits -> Event bus triggers Redis/Mongo/Neo4j updates.
  - **Failure Path**: PostgreSQL executes `ROLLBACK` -> **ZERO** derived store writes occur, preventing dirty reads or phantom availability.

---

## 📝 Verification Checklist

- [x] All **19 relational tables** from `BrewLedger_Process_Module_Map.xlsx` modeled with exact PK/FK relationships in `brewledger_schema.sql`.
- [x] Realistic Philippine coffee business seed data populated in `brewledger_seed_data.sql`.
- [x] MongoDB catalog documents formatted in `brewledger_mongodb_catalog.json`.
- [x] Neo4j graph model and Cypher queries implemented in `brewledger_neo4j_graph.cypher`.
- [x] pgvector embeddings table and HNSW cosine similarity search in `brewledger_pgvector.sql`.
- [x] Interactive web interface with real-time state mutations, live audit logging, and graph visualizer.
- [x] Step-by-step interactive runners for Scenarios 1, 2, and 3 from the Phase 4 specification.
