# Job Tracker API Reference

Complete list of Flask REST API endpoints used by the mobile app.

## Base URL

```
http://192.168.88.253:5000/api
```

## Applications Endpoints

### GET /api/applications
Get all applications with optional status filter.

**Query Parameters:**
- `status` (optional): Filter by status (e.g., "Applied", "Rejected")

**Response:**
```json
[
  {
    "id": 1,
    "application_type": "linkedin",
    "company_name": "Google",
    "position_offered": "Software Engineer",
    "status": "Applied",
    "application_date": "2025-10-15",
    "salary_offered": "$120,000",
    "notification_count": 2,
    "has_overdue": false,
    "created_at": "2025-10-15 10:30:00"
  }
]
```

### GET /api/applications/:id
Get single application by ID.

**Response:**
```json
{
  "id": 1,
  "application_type": "linkedin",
  "company_name": "Google",
  "position_offered": "Software Engineer",
  "status": "Applied",
  ...
}
```

### POST /api/applications
Create new application.

**Request Body:**
```json
{
  "application_type": "linkedin",
  "company_name": "Google",
  "position_offered": "Software Engineer",
  "application_date": "2025-10-18",
  "status": "Applied",
  "salary_offered": "$120,000",
  "job_description": "Full stack development...",
  "contact_name": "John Doe",
  "contact_number": "+1234567890"
}
```

**Response:**
```json
{
  "id": 5,
  "message": "Application created successfully"
}
```

### PUT /api/applications/:id
Update existing application.

**Request Body:**
```json
{
  "company_name": "Google Inc.",
  "position_offered": "Senior Software Engineer",
  "salary_offered": "$140,000"
}
```

**Response:**
```json
{
  "message": "Application updated successfully"
}
```

### DELETE /api/applications/:id
Delete application.

**Response:**
```json
{
  "message": "Application deleted successfully"
}
```

### PUT /api/applications/:id/status
Update application status with workflow validation.

**Request Body:**
```json
{
  "status": "Interview Scheduled"
}
```

**Response (Success):**
```json
{
  "message": "Status updated successfully",
  "old_status": "Applied",
  "new_status": "Interview Scheduled"
}
```

**Response (Error - Invalid Transition):**
```json
{
  "error": "Invalid transition from Accepted to Applied"
}
```

## Notifications Endpoints

### GET /api/notifications
Get notifications with filters.

**Query Parameters:**
- `tab`: "upcoming" | "expired" | "removed" (default: "upcoming")
- `days`: Filter upcoming by days (3, 5, 7, etc.)

**Example:**
```
GET /api/notifications?tab=upcoming&days=7
```

**Response:**
```json
[
  {
    "id": 1,
    "application_id": 5,
    "message": "Follow up on Google application",
    "scheduled_date": "2025-10-25",
    "priority": "medium",
    "status": "pending",
    "company_name": "Google",
    "position_offered": "Software Engineer"
  }
]
```

### GET /api/notifications/:id
Get single notification.

**Response:**
```json
{
  "id": 1,
  "application_id": 5,
  "message": "Follow up on Google application",
  "scheduled_date": "2025-10-25",
  "priority": "medium",
  "status": "pending",
  "company_name": "Google",
  "position_offered": "Software Engineer",
  "application_type": "linkedin"
}
```

### POST /api/notifications/:id/dismiss
Dismiss a notification.

**Request Body:**
```json
{
  "reason": "Already followed up via email"
}
```

**Response:**
```json
{
  "message": "Notification dismissed successfully"
}
```

### POST /api/notifications/:id/snooze
Snooze notification for X days.

**Request Body:**
```json
{
  "days": 3
}
```

**Response:**
```json
{
  "message": "Notification snoozed for 3 days"
}
```

### POST /api/notifications/:id/mark-done
Mark notification as completed.

**Response:**
```json
{
  "message": "Notification marked as done"
}
```

### GET /api/notifications/counts
Get counts for all notification tabs.

**Response:**
```json
{
  "upcoming": 5,
  "expired": 2,
  "removed": 10,
  "total": 17
}
```

## Dashboard Endpoint

### GET /api/dashboard/stats
Get dashboard statistics.

**Response:**
```json
{
  "total_applied": 25,
  "total_pipeline": 10,
  "status_counts": [
    {"status": "Applied", "count": 10},
    {"status": "Interview Scheduled", "count": 5},
    {"status": "Rejected", "count": 8}
  ],
  "platform_counts": [
    {"application_type": "linkedin", "count": 15},
    {"application_type": "indeed", "count": 7}
  ],
  "monthly_counts": [
    {"month": "2025-10", "count": 12},
    {"month": "2025-09", "count": 8}
  ],
  "recent_apps": [...],
  "notification_counts": {...},
  "upcoming_notifications": [...]
}
```

## Configuration Endpoints

### GET /api/config/statuses
Get all available statuses from YAML config.

**Response:**
```json
[
  {
    "name": "Applied",
    "color": "#3498db",
    "icon": "📝",
    "category": "initial"
  },
  {
    "name": "Interview Scheduled",
    "color": "#e67e22",
    "icon": "📅",
    "category": "interview"
  }
]
```

### GET /api/config/stages
Get pipeline stages.

**Response:**
```json
[
  {
    "id": "prospective",
    "name": "Job Pipeline",
    "description": "Applications you're considering"
  },
  {
    "id": "applied",
    "name": "Applied",
    "description": "Submitted applications"
  }
]
```

## Prospective Applications Endpoints

### GET /api/prospective
Get all prospective applications.

**Response:**
```json
[
  {
    "id": 1,
    "application_type": "linkedin",
    "name_of_application": "Microsoft",
    "job_offered": "Cloud Engineer",
    "benefits": "Remote work, health insurance",
    "created_at": "2025-10-10 14:20:00"
  }
]
```

### POST /api/prospective/:id/convert
Convert prospective application to submitted application.

**Response:**
```json
{
  "message": "Prospective application converted successfully",
  "application_id": 26
}
```

## Error Responses

All endpoints return standard error responses:

**400 Bad Request:**
```json
{
  "error": "No data provided"
}
```

**404 Not Found:**
```json
{
  "error": "Application not found"
}
```

**500 Internal Server Error:**
```json
{
  "error": "Internal server error message"
}
```

## Testing with curl

```bash
# Test connection
curl http://192.168.88.253:5000/api/config/statuses

# Get all applications
curl http://192.168.88.253:5000/api/applications

# Get upcoming notifications
curl http://192.168.88.253:5000/api/notifications?tab=upcoming&days=7

# Create application
curl -X POST http://192.168.88.253:5000/api/applications \
  -H "Content-Type: application/json" \
  -d '{
    "application_type": "linkedin",
    "company_name": "Test Company",
    "position_offered": "Developer",
    "application_date": "2025-10-18",
    "status": "Applied"
  }'

# Update status
curl -X PUT http://192.168.88.253:5000/api/applications/1/status \
  -H "Content-Type: application/json" \
  -d '{"status": "Interview Scheduled"}'

# Delete application
curl -X DELETE http://192.168.88.253:5000/api/applications/1
```

## Rate Limiting

Currently no rate limiting is implemented. Consider adding rate limiting for production use.

## Authentication

Currently no authentication is required. This is a single-user local application. For multi-user or production deployment, implement authentication (JWT tokens, OAuth, etc.).
