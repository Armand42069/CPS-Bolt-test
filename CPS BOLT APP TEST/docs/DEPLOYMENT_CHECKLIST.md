# Email Service Deployment Checklist

## Pre-Deployment (Code Review)

- [x] Email service created (`lib/services/email_service.dart`)
- [x] Edge Function created (`supabase/functions/send-email/index.ts`)
- [x] UserRequestService updated with email sending
- [x] AuthService updated with Supabase Auth integration
- [x] SupabaseStorageProvider updated with JWT token support
- [x] Documentation created
- [x] Error handling implemented
- [x] Code reviewed and tested locally

## Step 1: Choose Email Provider

Choose one of the following:

### Option A: Gmail (Recommended for Testing)
- [ ] Go to https://myaccount.google.com/apppasswords
- [ ] Enable 2-Factor Authentication if not already enabled
- [ ] Generate an App Password
- [ ] Copy the generated password
- [ ] Note down your Gmail address

**Credentials Needed**:
- SMTP Host: `smtp.gmail.com`
- SMTP Port: `587`
- SMTP User: Your Gmail address
- SMTP Password: Generated app password

### Option B: SendGrid (Recommended for Production)
- [ ] Create account at https://sendgrid.com
- [ ] Verify your email address
- [ ] Create an API key
- [ ] Copy the API key

**Credentials Needed**:
- SMTP Host: `smtp.sendgrid.net`
- SMTP Port: `587`
- SMTP User: `apikey`
- SMTP Password: Your SendGrid API key

### Option C: AWS SES
- [ ] Set up AWS SES in your region
- [ ] Verify your email address
- [ ] Get SMTP credentials from AWS Console
- [ ] Copy credentials

**Credentials Needed**:
- SMTP Host: `email-smtp.[region].amazonaws.com`
- SMTP Port: `587`
- SMTP User: Your SMTP username
- SMTP Password: Your SMTP password

### Option D: Your Own SMTP Server
- [ ] Set up SMTP server
- [ ] Get SMTP credentials
- [ ] Test connection

**Credentials Needed**:
- SMTP Host: Your server hostname
- SMTP Port: Your server port (usually 587 or 465)
- SMTP User: Your username
- SMTP Password: Your password

## Step 2: Install Supabase CLI

- [ ] Install Node.js (if not already installed)
- [ ] Run: `npm install -g supabase`
- [ ] Verify installation: `supabase --version`

## Step 3: Link Supabase Project

- [ ] Open terminal in project directory
- [ ] Run: `supabase link --project-ref aseadzelqcuqtyywtevw`
- [ ] Enter your Supabase password when prompted
- [ ] Verify link successful

## Step 4: Deploy Edge Function

- [ ] Run: `supabase functions deploy send-email`
- [ ] Wait for deployment to complete
- [ ] Verify deployment successful in Supabase Dashboard

## Step 5: Configure Environment Variables

- [ ] Go to Supabase Dashboard
- [ ] Navigate to: Edge Functions → send-email
- [ ] Click on "Configuration" tab
- [ ] Add the following environment variables:

```
SMTP_HOST=smtp.gmail.com          (or your provider's host)
SMTP_PORT=587                      (or your provider's port)
SMTP_USER=your-email@gmail.com    (or your SMTP username)
SMTP_PASSWORD=your-app-password   (or your SMTP password)
FROM_EMAIL=your-email@gmail.com   (or your from email)
FROM_NAME=CPS Smart Central       (or your company name)
```

- [ ] Click "Save" for each variable
- [ ] Verify all variables are saved

## Step 6: Test Edge Function

### Test 1: Basic Connectivity
- [ ] Go to Supabase Dashboard
- [ ] Navigate to: Edge Functions → send-email
- [ ] Click "Invoke" button
- [ ] Check if function responds

### Test 2: Send Test Email
- [ ] Use curl command:
```bash
curl -X POST https://aseadzelqcuqtyywtevw.supabase.co/functions/v1/send-email \
  -H "Authorization: Bearer YOUR_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "your-test-email@gmail.com",
    "subject": "Test Email",
    "html": "<h1>Hello</h1><p>This is a test email</p>",
    "type": "approval"
  }'
```
- [ ] Check your email inbox
- [ ] Verify email received

### Test 3: Check Function Logs
- [ ] Go to Supabase Dashboard
- [ ] Navigate to: Edge Functions → send-email
- [ ] Click "Logs" tab
- [ ] Verify no errors in logs

## Step 7: Test in Your App

### Test Approval Email
- [ ] Run your Flutter app
- [ ] Go to login screen
- [ ] Click "Request Access"
- [ ] Fill out form with test data
- [ ] Submit request
- [ ] Go to Admin Screen
- [ ] Navigate to User Requests tab
- [ ] Find your test request
- [ ] Click "Approve"
- [ ] Check email inbox
- [ ] Verify approval email received
- [ ] Verify email content is correct
- [ ] Verify user account was created

### Test Rejection Email
- [ ] Go to login screen
- [ ] Click "Request Access"
- [ ] Fill out form with different test data
- [ ] Submit request
- [ ] Go to Admin Screen
- [ ] Navigate to User Requests tab
- [ ] Find your test request
- [ ] Click "Reject"
- [ ] Check email inbox
- [ ] Verify rejection email received
- [ ] Verify email content is correct
- [ ] Verify user account was NOT created

### Test Login After Approval
- [ ] Use the approved test user
- [ ] Go to login screen
- [ ] Enter name and PIN
- [ ] Verify login successful
- [ ] Verify home screen displayed

## Step 8: Production Preparation

- [ ] Review email templates for branding
- [ ] Customize company name if needed
- [ ] Customize colors if needed
- [ ] Add company logo if desired
- [ ] Test on multiple email clients
- [ ] Test on mobile devices
- [ ] Verify email deliverability

## Step 9: Monitor and Maintain

- [ ] Set up email delivery monitoring
- [ ] Monitor bounce rates
- [ ] Monitor spam complaints
- [ ] Check Edge Function logs regularly
- [ ] Monitor SMTP provider status
- [ ] Update credentials if needed
- [ ] Test email sending periodically

## Troubleshooting

### Email Not Sending

**Check 1: Edge Function Logs**
- [ ] Go to Supabase Dashboard
- [ ] Navigate to: Edge Functions → send-email
- [ ] Click "Logs" tab
- [ ] Look for error messages
- [ ] Note any errors

**Check 2: SMTP Credentials**
- [ ] Verify credentials in Supabase Dashboard
- [ ] Double-check for typos
- [ ] Verify credentials are correct with provider
- [ ] Test credentials with SMTP client

**Check 3: Email Provider**
- [ ] Check provider status page
- [ ] Verify email is verified in provider
- [ ] Check rate limits
- [ ] Look for security alerts

**Check 4: Firewall**
- [ ] Verify port 587 is open
- [ ] Check if network blocks SMTP
- [ ] Try different port if available

### Email Going to Spam

**Solution 1: Add SPF Record**
- [ ] Add to your domain DNS:
```
v=spf1 include:sendgrid.net ~all
```

**Solution 2: Add DKIM Record**
- [ ] Follow your email provider's instructions
- [ ] Add DKIM record to DNS

**Solution 3: Add DMARC Record**
- [ ] Add to your domain DNS:
```
v=DMARC1; p=none; rua=mailto:admin@yourdomain.com
```

**Solution 4: Use Professional Service**
- [ ] Switch to SendGrid or AWS SES
- [ ] Better deliverability
- [ ] Better support

### SMTP Connection Issues

**Solution 1: Check Port**
- [ ] Try port 587 (TLS)
- [ ] Try port 465 (SSL)
- [ ] Check provider documentation

**Solution 2: Check TLS**
- [ ] Verify TLS is enabled
- [ ] Check certificate validity
- [ ] Try different TLS version

**Solution 3: Check Provider**
- [ ] Visit provider status page
- [ ] Check for service outages
- [ ] Contact provider support

## Rollback Plan

If something goes wrong:

1. **Disable Email Sending**
   - [ ] Comment out email sending in `approveUserRequest()`
   - [ ] Comment out email sending in `rejectUserRequest()`
   - [ ] Redeploy app

2. **Revert Edge Function**
   - [ ] Run: `supabase functions delete send-email`
   - [ ] Verify deletion

3. **Check Logs**
   - [ ] Review Edge Function logs
   - [ ] Review app logs
   - [ ] Identify issue

4. **Fix and Redeploy**
   - [ ] Fix the issue
   - [ ] Redeploy Edge Function
   - [ ] Test again

## Success Criteria

- [x] Code implementation complete
- [ ] Edge Function deployed
- [ ] Environment variables configured
- [ ] Test emails sending successfully
- [ ] Approval emails working in app
- [ ] Rejection emails working in app
- [ ] User can login after approval
- [ ] No errors in logs
- [ ] Email deliverability verified

## Sign-Off

- [ ] All tests passed
- [ ] Documentation reviewed
- [ ] Ready for production
- [ ] Deployment date: ___________
- [ ] Deployed by: ___________

---

**Status**: Ready for Deployment ✅

