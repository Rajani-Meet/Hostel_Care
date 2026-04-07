# API Contracts – HostelCare

## Auth
POST /auth/register  
POST /auth/login  

---

## Complaints
POST /complaints  
GET /complaints  
GET /complaints/{id}  
PUT /complaints/{id}  
DELETE /complaints/{id}

---

## Assignments
POST /assign  
GET /assign/{complaintId}

---

## Notifications
GET /notifications  
PUT /notifications/read/{id}

---

## Users
GET /users  
PUT /users/{id}

---

## Security
Authorization: Bearer <JWT_TOKEN>
