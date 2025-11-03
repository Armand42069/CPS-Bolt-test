# Request Access Flow with Email Notifications

## Complete User Journey

### Step 1: User Submits Request Access Form

**Location**: `RequestAccessScreen`

User fills out the form with:
- First Name
- Last Name
- Email (@cprotections.co.za)
- Phone Number
- 4-digit PIN
- Confirm PIN

**What Happens**:
```
User clicks "Submit Request"
    ↓
Form validation (client-side)
    ↓
UserRequestService.createUserRequest() called
    ↓
Request stored in user_requests table with status = "pending"
    ↓
Admin users receive in-app notification
    ↓
Success message shown to user
    ↓
User redirected to login screen after 3 seconds
```

**Database Entry**:
```sql
INSERT INTO user_requests (
  first_name, last_name, email, phone, pin, 
  request_date, status
) VALUES (
  'John', 'Doe', 'john@cprotections.co.za', '0123456789', '1234',
  NOW(), 'pending'
);
```

---

### Step 2: Admin Reviews Request

**Location**: `AdminScreen` → `UserRequestsScreen`

Admin sees:
- List of pending requests
- User name, email, phone
- Request date
- Approve/Reject buttons

**Admin Actions**:
- Click "Approve" → User account created + Email sent
- Click "Reject" → Request rejected + Email sent

---

### Step 3: Admin Approves Request

**Location**: `UserRequestsScreen._approveRequest()`

**What Happens**:
```
Admin clicks "Approve"
    ↓
UserRequestService.approveUserRequest() called
    ↓
Verify admin has permission
    ↓
Update request status to "approved"
    ↓
Create user account in users table
    ↓
EmailService.sendApprovalEmail() called
    ↓
Edge Function sends professional HTML email
    ↓
User receives approval email
    ↓
Success notification shown to admin
```

**Database Changes**:
```sql
-- Update request status
UPDATE user_requests 
SET status = 'approved' 
WHERE id = 'request-id';

-- Create user account
INSERT INTO users (
  first_name, last_name, email, pin, phone,
  is_admin, failed_attempts, locked_until, is_locked
) VALUES (
  'John', 'Doe', 'john@cprotections.co.za', '1234', '0123456789',
  false, 0, NULL, false
);
```

---

### Step 4: User Receives Approval Email

**Email Details**:

**Subject**: "Your CPS Smart Central App Access Has Been Approved"

**Email Content** (Professional HTML):
```
┌─────────────────────────────────────────┐
│  🎉 Access Approved!                    │
│  (Orange gradient header)               │
├─────────────────────────────────────────┤
│                                         │
│  Hello John,                            │
│                                         │
│  Great news! Your request to access    │
│  the CPS Smart Central app has been    │
│  APPROVED.                              │
│                                         │
│  ┌─────────────────────────────────┐   │
│  │ You can now login to CPS Smart  │   │
│  │ Central and start improving     │   │
│  │ your everyday work-related      │   │
│  │ tasks!                          │   │
│  └─────────────────────────────────┘   │
│                                         │
│  Key Features:                          │
│  ✓ Create and manage quotes            │
│  ✓ Generate invoices with ease         │
│  ✓ Track clients and projects          │
│  ✓ Manage inventory and items          │
│  ✓ Access across all devices           │
│                                         │
│  [Login to CPS Smart Central]           │
│                                         │
│  Login Details:                         │
│  • Email: john@cprotections.co.za      │
│  • Use your 4-digit PIN                │
│                                         │
│  Welcome to the CPS Smart Central      │
│  family!                                │
│                                         │
│  Best regards,                          │
│  The CPS Smart Central Team            │
│                                         │
├─────────────────────────────────────────┤
│  © 2025 CPS Smart Central               │
│  This is an automated message           │
└─────────────────────────────────────────┘
```

---

### Step 5: User Logs In

**Location**: `ModernLoginScreenNew`

**What Happens**:
```
User enters name and PIN
    ↓
AuthService.verifyUserPin() called
    ↓
User found in users table
    ↓
PIN verified
    ↓
SupabaseAuthService.signInWithPin() called
    ↓
User authenticated with Supabase Auth
    ↓
JWT token generated
    ↓
User logged in successfully
    ↓
Home screen displayed
```

---

## Email Service Architecture

### Components

1. **EmailService** (`lib/services/email_service.dart`)
   - Sends HTTP requests to Edge Function
   - Builds professional HTML email templates
   - Handles approval and rejection emails

2. **Supabase Edge Function** (`supabase/functions/send-email/index.ts`)
   - Receives email request
   - Connects to SMTP server
   - Sends email via SMTP
   - Returns success/error response

3. **SMTP Server** (Gmail, SendGrid, AWS SES, etc.)
   - Actual email delivery
   - Handles bounces and delivery tracking

### Flow Diagram

```
Flutter App
    │
    ├─ EmailService.sendApprovalEmail()
    │
    └─→ HTTP POST to Edge Function
        │
        ├─ supabase/functions/send-email
        │
        └─→ SMTP Server (Gmail, SendGrid, etc.)
            │
            └─→ User Email Inbox
```

---

## Error Handling

### If Email Fails to Send

**Current Behavior**:
- Email failure does NOT block user account creation
- Admin sees success message (account created)
- User can still login
- Warning logged in console

**Rationale**:
- User account creation is more important than email
- User can still access the app
- Email can be resent manually if needed

### If User Request Approval Fails

**Current Behavior**:
- Error message shown to admin
- Request status NOT updated
- User account NOT created
- Admin can retry

---

## Admin Rejection Flow

### Step 1: Admin Rejects Request

**What Happens**:
```
Admin clicks "Reject"
    ↓
UserRequestService.rejectUserRequest() called
    ↓
Verify admin has permission
    ↓
Update request status to "rejected"
    ↓
EmailService.sendRejectionEmail() called
    ↓
Edge Function sends rejection email
    ↓
User receives rejection email
    ↓
Success notification shown to admin
```

### Step 2: User Receives Rejection Email

**Subject**: "CPS Smart Central App Access Request"

**Email Content**:
- Thank you message
- Explanation that request was not approved
- Contact information for support
- Professional tone

---

## Configuration Required

### 1. Supabase Edge Function

Deploy the email function:
```bash
supabase functions deploy send-email
```

### 2. Environment Variables

Set in Supabase dashboard:
```
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
FROM_EMAIL=your-email@gmail.com
FROM_NAME=CPS Smart Central
```

### 3. Email Provider

Choose and configure:
- Gmail (free, easy)
- SendGrid (professional)
- AWS SES (scalable)
- Your own SMTP server

See `docs/EMAIL_SERVICE_SETUP.md` for detailed setup instructions.

---

## Testing

### Test Approval Email

1. Go to Admin Screen
2. Navigate to User Requests tab
3. Find a pending request
4. Click "Approve"
5. Check email inbox for approval email

### Test Rejection Email

1. Go to Admin Screen
2. Navigate to User Requests tab
3. Find a pending request
4. Click "Reject"
5. Check email inbox for rejection email

### Manual Testing

Use curl to test the Edge Function:
```bash
curl -X POST https://aseadzelqcuqtyywtevw.supabase.co/functions/v1/send-email \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "test@example.com",
    "subject": "Test Email",
    "html": "<h1>Hello</h1>",
    "type": "approval"
  }'
```

---

## Files Modified/Created

### Modified Files
- `lib/services/user_request_service.dart` - Added email sending
- `lib/services/auth_service.dart` - Added Supabase Auth integration

### New Files
- `lib/services/email_service.dart` - Email service implementation
- `supabase/functions/send-email/index.ts` - Edge Function for sending emails
- `docs/EMAIL_SERVICE_SETUP.md` - Setup guide
- `docs/REQUEST_ACCESS_FLOW_WITH_EMAIL.md` - This file

---

## Next Steps

1. **Set up email provider** (Gmail, SendGrid, etc.)
2. **Deploy Edge Function** to Supabase
3. **Configure environment variables** in Supabase
4. **Test the flow** with a test user request
5. **Customize email templates** if needed
6. **Monitor email delivery** in production

