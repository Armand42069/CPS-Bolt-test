# Email Service Setup Guide

This guide explains how to set up the email service for sending approval and rejection emails to users when their access requests are reviewed.

## Overview

The email service uses a Supabase Edge Function to send professional HTML emails via SMTP. When an admin approves or rejects a user access request, an automated email is sent to the user.

## Architecture

```
Flutter App (EmailService)
    ↓
Supabase Edge Function (send-email)
    ↓
SMTP Server (Gmail, SendGrid, etc.)
    ↓
User Email
```

## Setup Steps

### 1. Choose an Email Provider

You have several options:

#### Option A: Gmail (Recommended for Testing)
- Free
- Easy to set up
- Good for development/testing
- May have rate limits

#### Option B: SendGrid
- Professional email service
- Better deliverability
- Supports templates
- Free tier available

#### Option C: AWS SES
- Scalable
- Good for production
- Requires AWS account

#### Option D: Your Own SMTP Server
- Full control
- Requires server setup

### 2. Get SMTP Credentials

**For Gmail:**
1. Enable 2-Factor Authentication on your Google Account
2. Generate an App Password: https://myaccount.google.com/apppasswords
3. Use these credentials:
   - SMTP Host: `smtp.gmail.com`
   - SMTP Port: `587`
   - SMTP User: Your Gmail address
   - SMTP Password: The generated app password

**For SendGrid:**
1. Create a SendGrid account: https://sendgrid.com
2. Create an API key
3. Use these credentials:
   - SMTP Host: `smtp.sendgrid.net`
   - SMTP Port: `587`
   - SMTP User: `apikey`
   - SMTP Password: Your SendGrid API key

**For AWS SES:**
1. Set up AWS SES in your region
2. Verify your email address
3. Get SMTP credentials from AWS Console
4. Use these credentials:
   - SMTP Host: `email-smtp.[region].amazonaws.com`
   - SMTP Port: `587`
   - SMTP User: Your SMTP username
   - SMTP Password: Your SMTP password

### 3. Deploy the Edge Function

1. **Install Supabase CLI** (if not already installed):
   ```bash
   npm install -g supabase
   ```

2. **Link your Supabase project**:
   ```bash
   supabase link --project-ref aseadzelqcuqtyywtevw
   ```

3. **Deploy the Edge Function**:
   ```bash
   supabase functions deploy send-email
   ```

### 4. Set Environment Variables

In your Supabase project dashboard:

1. Go to **Edge Functions** → **send-email** → **Configuration**
2. Add these environment variables:

```
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
FROM_EMAIL=your-email@gmail.com
FROM_NAME=CPS Smart Central
```

### 5. Test the Email Function

You can test the function using the Supabase dashboard or with curl:

```bash
curl -X POST https://aseadzelqcuqtyywtevw.supabase.co/functions/v1/send-email \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "test@example.com",
    "subject": "Test Email",
    "html": "<h1>Hello</h1><p>This is a test email</p>",
    "type": "approval"
  }'
```

## Email Templates

### Approval Email
- **Subject**: "Your CPS Smart Central App Access Has Been Approved"
- **Content**: Professional HTML with:
  - Welcome message
  - Feature highlights
  - Login instructions
  - Call-to-action button

### Rejection Email
- **Subject**: "CPS Smart Central App Access Request"
- **Content**: Professional HTML with:
  - Thank you message
  - Explanation of rejection
  - Support contact information

## Troubleshooting

### Email Not Sending

1. **Check Edge Function Logs**:
   ```bash
   supabase functions list
   supabase functions logs send-email
   ```

2. **Verify SMTP Credentials**:
   - Test credentials with a simple SMTP client
   - Ensure credentials are correctly set in environment variables

3. **Check Email Provider**:
   - Verify email address is verified in provider
   - Check rate limits
   - Look for security alerts

### Email Going to Spam

1. **Add SPF Record**:
   ```
   v=spf1 include:sendgrid.net ~all
   ```

2. **Add DKIM Record**:
   - Follow your email provider's instructions

3. **Add DMARC Record**:
   ```
   v=DMARC1; p=none; rua=mailto:admin@yourdomain.com
   ```

### SMTP Connection Issues

1. **Check Firewall**:
   - Ensure port 587 is open
   - Some networks block SMTP ports

2. **Verify TLS**:
   - Most providers require TLS on port 587
   - Some use SSL on port 465

3. **Check Provider Status**:
   - Visit provider's status page
   - Check for service outages

## Production Considerations

1. **Use a Professional Email Service**:
   - SendGrid, AWS SES, or similar
   - Better deliverability
   - Better support

2. **Monitor Email Delivery**:
   - Set up bounce handling
   - Track delivery rates
   - Monitor spam complaints

3. **Customize Email Templates**:
   - Add company branding
   - Include company logo
   - Add social media links

4. **Implement Email Verification**:
   - Verify email addresses before sending
   - Handle bounces gracefully

5. **Add Email Preferences**:
   - Allow users to opt-out of emails
   - Respect user preferences

## Code Integration

The email service is integrated into the user request approval flow:

```dart
// In UserRequestService.approveUserRequest()
await _emailService.sendApprovalEmail(
  request.email,
  request.firstName,
  request.lastName,
);
```

The email is sent automatically when an admin approves a user request.

## Support

For issues or questions:
1. Check the Supabase documentation: https://supabase.com/docs
2. Review Edge Function logs in Supabase dashboard
3. Contact your email provider's support

