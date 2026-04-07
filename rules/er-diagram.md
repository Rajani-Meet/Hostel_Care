ER DIAGRAM – HostelCare
📌 Entities & Relationships (High Level)
USER ────────────┐
  │              │
  │              ▼
  │          COMPLAINT ────────── ASSIGNMENT ───────── STAFF
  │              │
  │              ▼
  └────────── NOTIFICATION

🧱 ENTITY DEFINITIONS
🧑 USER

Represents students, wardens, admins, and staff.

Attribute	Type	Description
user_id (PK)	UUID / ObjectId	Unique user ID
name	String	Full name
email	String	Login email
password_hash	String	Encrypted password
role	Enum	Student / Admin / Warden / Staff
hostel_id	String	Hostel identifier
created_at	Timestamp	Account creation time
📝 COMPLAINT

Stores all complaints raised by students.

Attribute	Type	Description
complaint_id (PK)	UUID / ObjectId	Unique complaint ID
user_id (FK)	UUID	Student who created complaint
title	String	Complaint title
description	Text	Full description
category	String	Complaint category
location	String	Hostel location/room
priority	Enum	Low / Medium / High
status	Enum	Open / Assigned / InProgress / Resolved / Closed
created_at	Timestamp	Created time
updated_at	Timestamp	Last update time
🔔 NOTIFICATION

Used to notify users of complaint updates.

Attribute	Type	Description
notification_id (PK)	UUID	Notification ID
user_id (FK)	UUID	Receiver
complaint_id (FK)	UUID	Related complaint
message	String	Notification text
is_read	Boolean	Read status
created_at	Timestamp	Sent time
📌 ASSIGNMENT

Tracks complaint assignments to staff.

Attribute	Type	Description
assignment_id (PK)	UUID	Assignment ID
complaint_id (FK)	UUID	Assigned complaint
staff_id (FK)	UUID	Assigned staff
assigned_by (FK)	UUID	Admin/Warden
assigned_at	Timestamp	Assignment time
👷 STAFF

(Optional separate entity or role-based user)

Attribute	Type	Description
staff_id (PK)	UUID	Staff ID
name	String	Staff name
role	String	Electrician / Plumber
contact	String	Phone number

👉 NOTE:
In most systems, STAFF is a USER with role = "Staff"
So STAFF table can be merged into USER.

🔗 RELATIONSHIPS
Relationship	Type
USER → COMPLAINT	One-to-Many
COMPLAINT → NOTIFICATION	One-to-Many
USER → NOTIFICATION	One-to-Many
COMPLAINT → ASSIGNMENT	One-to-One
USER (Staff) → ASSIGNMENT	One-to-Many
USER (Admin) → ASSIGNMENT	One-to-Many
📐 RELATIONAL SCHEMA (SQL STYLE)
USER(user_id PK)

COMPLAINT(complaint_id PK, user_id FK)

NOTIFICATION(notification_id PK, user_id FK, complaint_id FK)

ASSIGNMENT(assignment_id PK, complaint_id FK, staff_id FK, assigned_by FK)

🧠 DESIGN DECISIONS (IMPORTANT)

✔ One complaint belongs to one student
✔ One complaint can have multiple notifications
✔ One complaint is assigned to one staff at a time
✔ Admin/Warden performs assignment
✔ Staff is a role, not a separate login system
✔ Scalable for multiple hostels

🧪 MongoDB Collection Mapping (If Using MongoDB)
users
complaints
notifications
assignments


With ObjectId references.

🖼️ Visual ER Diagram (Mermaid – Optional)

You can paste this into Markdown or Mermaid Live Editor:

erDiagram
    USER ||--o{ COMPLAINT : raises
    COMPLAINT ||--o{ NOTIFICATION : generates
    USER ||--o{ NOTIFICATION : receives
    COMPLAINT ||--|| ASSIGNMENT : assigned_to
    USER ||--o{ ASSIGNMENT : handles

✅ READY FOR:

✔ Backend schema creation
✔ API development
✔ Flutter model classes
✔ Database migrations
✔ Admin dashboards

🚀 NEXT STEP OPTIONS

Say one: