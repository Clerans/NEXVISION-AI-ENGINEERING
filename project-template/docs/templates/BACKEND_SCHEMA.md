# Backend Database Schema & Data Models

> **Document Status:** SKELETON / READY FOR SCHEMA MODELING  
> **Last Updated:** [TODO: Date]  
> **Project Name:** [TODO: Project Name]  
> **Database Engine:** [TODO: e.g. PostgreSQL 16 on Supabase]  

---

## 1. Entity-Relationship Overview

```mermaid
erDiagram
    USERS ||--o{ PROJECTS : owns
    USERS ||--o{ SESSIONS : has
    PROJECTS ||--o{ TASKS : contains
    
    USERS {
        uuid id PK
        string email UK
        string full_name
        string role
        timestamp created_at
    }
    PROJECTS {
        uuid id PK
        uuid owner_id FK
        string name
        string status
        timestamp updated_at
    }
    TASKS {
        uuid id PK
        uuid project_id FK
        string title
        boolean completed
        timestamp created_at
    }
```

---

## 2. Table Definitions & Column Specifications

### Table: `users`
* `id`: `UUID` (Primary Key, default `gen_random_uuid()`)
* `email`: `VARCHAR(255)` (Unique, Not Null)
* `full_name`: `VARCHAR(100)` (Nullable)
* `role`: `VARCHAR(50)` (Not Null, default `'member'`)
* `created_at`: `TIMESTAMPTZ` (Not Null, default `now()`)
* `updated_at`: `TIMESTAMPTZ` (Not Null, default `now()`)

### Table: `projects`
* `id`: `UUID` (Primary Key, default `gen_random_uuid()`)
* `owner_id`: `UUID` (Foreign Key -> `users.id`, On Delete Cascade)
* `title`: `VARCHAR(200)` (Not Null)
* `metadata`: `JSONB` (Default `'{}'`)
* `created_at`: `TIMESTAMPTZ` (Not Null, default `now()`)

---

## 3. Indexes & Query Performance Optimizations

```sql
-- Indexes for frequent queries and foreign key lookups
CREATE INDEX idx_projects_owner ON projects (owner_id);
CREATE INDEX idx_tasks_project ON tasks (project_id);
CREATE INDEX idx_users_email ON users (email);
```

---

## 4. Row Level Security (RLS) & Access Policies

```sql
-- Enable Row Level Security
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;

-- Owner can read/write their own projects
CREATE POLICY "Users can manage own projects"
ON projects
FOR ALL
TO authenticated
USING (owner_id = auth.uid())
WITH CHECK (owner_id = auth.uid());
```

