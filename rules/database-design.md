# Database Design – HostelCare

## Database Type
Relational or NoSQL (MongoDB recommended)

---

## Collections/Tables
- users
- complaints
- notifications
- assignments
- activity_logs

---

## Indexing
- userId
- complaintId
- status
- role

---

## Relations
User → Complaints (1:N)  
Complaint → Notifications (1:N)  
Complaint → Assignment (1:1)

---

## Data Integrity
- Foreign key references
- Cascade rules
- Soft deletes
