# System Design – HostelCare (Full Stack)

## Architecture
Flutter Client  
↓  
API Gateway (Auth + Business Logic)  
↓  
Database Server  

---

## Layers
### Presentation Layer
- Flutter UI
- Widgets
- Screens

### Application Layer
- Controllers
- Services
- State Management

### Backend Layer
- Auth Services
- Complaint Services
- Notification Services
- Admin Services

### Data Layer
- Database
- ORM/ODM
- Data Models

---

## Role-Based Access Control (RBAC)
- Student Role
- Admin Role
- Warden Role
- Staff Role (optional future)

---

## Complaint Lifecycle
Open → Assigned → In Progress → Resolved → Closed

---

## Data Flow Example
Student creates complaint →  
API validates request →  
Database stores complaint →  
Admin receives notification →  
Admin assigns staff →  
Status updates →  
Student notified →  
Resolution stored in DB

---

## System Properties
- Stateless APIs
- Token-based auth (JWT)
- Encrypted passwords
- Secure routes
- Audit logging
