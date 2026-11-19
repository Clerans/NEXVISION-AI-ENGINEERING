# API Specification & Endpoint Contracts

> **Document Status:** SKELETON / READY FOR CONTRACT DEFINITION  
> **Last Updated:** [TODO: Date]  
> **Base URL:** `/api/v1`  
> **Auth Scheme:** Bearer Token (JWT) / Session Cookie  

---

## 1. Global API Standards

* **Content-Type:** `application/json; charset=utf-8`
* **Error Response Envelope:**
  ```json
  {
    "error": {
      "code": "VALIDATION_FAILED",
      "message": "Human-readable description of error",
      "details": []
    }
  }
  ```
* **Success Response Envelope:**
  ```json
  {
    "data": {},
    "meta": {
      "timestamp": "2026-11-19T18:00:00Z"
    }
  }
  ```

---

## 2. Core Endpoint Specifications

### 2.1 Health Probe
* **Method:** `GET`
* **Route:** `/api/health`
* **Auth:** None (Public)
* **Response (200 OK):**
  ```json
  { "status": "healthy", "uptime": 12450 }
  ```

### 2.2 List Resources
* **Method:** `GET`
* **Route:** `/api/v1/projects`
* **Auth:** Required (`Bearer <token>`)
* **Query Parameters:** `page` (int, default 1), `limit` (int, default 20)
* **Response (200 OK):**
  ```json
  {
    "data": [
      { "id": "uuid", "title": "Project Alpha", "createdAt": "2026-11-19T18:00:00Z" }
    ],
    "meta": { "total": 1, "page": 1, "limit": 20 }
  }
  ```

### 2.3 Create Resource
* **Method:** `POST`
* **Route:** `/api/v1/projects`
* **Auth:** Required
* **Request Body:**
  ```json
  { "title": "New Project" }
  ```
* **Response (201 Created):**
  ```json
  { "data": { "id": "uuid", "title": "New Project" } }
  ```
* **Error (422 Unprocessable Entity):**
  ```json
  {
    "error": {
      "code": "VALIDATION_ERROR",
      "message": "Title must be at least 3 characters."
    }
  }
  ```

---

## 3. Rate Limiting & Throttling

* **Public Endpoints:** 60 requests per minute per IP address.
* **Authenticated Endpoints:** 600 requests per minute per user ID.
* **Headers Emitted:** `X-RateLimit-Limit`, `X-RateLimit-Remaining`, `Retry-After`.

