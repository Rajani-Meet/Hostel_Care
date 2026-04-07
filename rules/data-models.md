# Data Models – Database Schema

## User
_id
name
email
passwordHash
role
hostelId
createdAt

---

## Complaint
_id
userId
title
description
category
location
priority
status
assignedTo
createdAt
updatedAt

---

## Notification
_id
userId
complaintId
message
isRead
createdAt

---

## Assignment
_id
complaintId
staffId
assignedBy
assignedAt

---

## Enums
Role: Student, Admin, Warden, Staff  
Status: Open, Assigned, InProgress, Resolved, Closed  
Priority: Low, Medium, High
