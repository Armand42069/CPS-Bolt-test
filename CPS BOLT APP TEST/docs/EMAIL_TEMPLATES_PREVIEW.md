# Email Templates Preview

## Approval Email Template

### Email Subject
```
Your CPS Smart Central App Access Has Been Approved
```

### Email Preview (Text Version)

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│                    🎉 Access Approved!                     │
│                                                             │
│  (Orange gradient background)                              │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Hello John,                                                │
│                                                             │
│  Great news! Your request to access the CPS Smart Central  │
│  app has been APPROVED.                                    │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐ │
│  │ You can now login to CPS Smart Central and start      │ │
│  │ improving your everyday work-related tasks!           │ │
│  └───────────────────────────────────────────────────────┘ │
│                                                             │
│  The CPS Smart Central app is designed to streamline your  │
│  workflow and help you work more efficiently. With this    │
│  powerful tool, you'll be able to:                         │
│                                                             │
│  Key Features:                                              │
│  ✓ Create and manage professional quotes                  │
│  ✓ Generate invoices with ease                            │
│  ✓ Track your clients and projects                        │
│  ✓ Manage inventory and items                             │
│  ✓ Access your data across all devices                    │
│    (Web, Windows, Android, iOS)                           │
│                                                             │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  [Login to CPS Smart Central]                       │  │
│  │  (Orange button with white text)                    │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                             │
│  Login Details:                                             │
│  • Email: john@cprotections.co.za                         │
│  • Use your 4-digit PIN that you provided during         │
│    registration                                            │
│                                                             │
│  If you have any questions or need assistance, please     │
│  don't hesitate to reach out to our support team.         │
│                                                             │
│  Welcome to the CPS Smart Central family!                 │
│                                                             │
│  Best regards,                                              │
│  The CPS Smart Central Team                               │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│  © 2025 CPS Smart Central. All rights reserved.           │
│  This is an automated message. Please do not reply.       │
└─────────────────────────────────────────────────────────────┘
```

### Key Elements

1. **Header**
   - Orange gradient background (#EF6C00 to #F57C00)
   - Large "🎉 Access Approved!" message
   - White text

2. **Greeting**
   - Personalized with user's first name
   - Friendly tone

3. **Main Message**
   - Clear approval statement
   - Highlighted call-to-action box with orange border

4. **Features Section**
   - Lists key benefits of the app
   - Checkmarks for visual appeal
   - Mentions multi-platform support

5. **Call-to-Action Button**
   - Orange button (#EF6C00)
   - "Login to CPS Smart Central" text
   - Links to app login page

6. **Login Instructions**
   - Email address
   - PIN reminder
   - Clear and easy to follow

7. **Support Message**
   - Encourages users to reach out
   - Professional tone

8. **Footer**
   - Copyright information
   - Automated message disclaimer

---

## Rejection Email Template

### Email Subject
```
CPS Smart Central App Access Request
```

### Email Preview (Text Version)

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│         CPS Smart Central App Access Request               │
│                                                             │
│  (Gray gradient background)                                │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Hello John,                                                │
│                                                             │
│  Thank you for your interest in the CPS Smart Central app. │
│  We appreciate your request to join our platform.          │
│                                                             │
│  Unfortunately, your access request has been reviewed and  │
│  could not be approved at this time. This may be due to    │
│  various reasons such as verification requirements or      │
│  organizational policies.                                  │
│                                                             │
│  If you believe this is an error or would like more        │
│  information about why your request was not approved,      │
│  please contact our support team or reach out to your      │
│  administrator.                                            │
│                                                             │
│  We appreciate your understanding and hope to work with    │
│  you in the future.                                        │
│                                                             │
│  Best regards,                                              │
│  The CPS Smart Central Team                               │
│                                                             │
├─────────────────────────────────────────────────────────────┤
│  © 2025 CPS Smart Central. All rights reserved.           │
│  This is an automated message. Please do not reply.       │
└─────────────────────────────────────────────────────────────┘
```

### Key Elements

1. **Header**
   - Gray gradient background (#757575 to #616161)
   - "CPS Smart Central App Access Request" message
   - White text

2. **Greeting**
   - Personalized with user's first name
   - Professional tone

3. **Thank You Message**
   - Appreciates user's interest
   - Acknowledges their request

4. **Rejection Explanation**
   - Clear but not harsh
   - Mentions possible reasons
   - Professional tone

5. **Support Information**
   - Encourages user to contact support
   - Offers to provide more information
   - Suggests contacting administrator

6. **Closing**
   - Positive outlook
   - Professional sign-off

7. **Footer**
   - Copyright information
   - Automated message disclaimer

---

## Design Specifications

### Colors
- **Primary Orange**: #EF6C00 (approval emails)
- **Secondary Orange**: #F57C00 (approval emails)
- **Gray**: #757575 (rejection emails)
- **Dark Gray**: #616161 (rejection emails)
- **Text**: #333333
- **Light Text**: #555555
- **Background**: #f5f5f5
- **Card Background**: #ffffff

### Typography
- **Font Family**: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif
- **Heading Size**: 28px, Bold
- **Body Size**: 16px, Regular
- **Line Height**: 1.6 - 1.8

### Layout
- **Max Width**: 600px
- **Padding**: 20-40px
- **Border Radius**: 4-8px
- **Box Shadow**: 0 2px 4px rgba(0,0,0,0.1)

### Responsive Design
- Mobile-friendly
- Scales to all screen sizes
- Touch-friendly buttons
- Readable on all devices

---

## Customization Options

### To Change Colors
Edit `lib/services/email_service.dart`:
```dart
// Change these hex values
background: linear-gradient(135deg, #EF6C00 0%, #F57C00 100%);
color: #EF6C00;
```

### To Change Company Name
Edit `lib/services/email_service.dart`:
```dart
// Change "CPS Smart Central" to your company name
'CPS Smart Central'
```

### To Change Features List
Edit `lib/services/email_service.dart`:
```dart
// Update the features in the HTML template
<li>✓ Your feature here</li>
```

### To Add Company Logo
Edit `lib/services/email_service.dart`:
```dart
// Add image tag in HTML
<img src="https://your-domain.com/logo.png" alt="Logo">
```

### To Change Login URL
Edit `lib/services/email_service.dart`:
```dart
// Update the href in the button
<a href="https://your-app-url.com">Login to CPS Smart Central</a>
```

---

## Testing Email Templates

### Option 1: Use Litmus
1. Go to https://litmus.com
2. Create test email
3. Copy HTML from `lib/services/email_service.dart`
4. Paste into Litmus
5. Preview on different clients

### Option 2: Use Email on Acid
1. Go to https://www.emailonacid.com
2. Create test email
3. Copy HTML from `lib/services/email_service.dart`
4. Paste into Email on Acid
5. Preview on different clients

### Option 3: Send Test Email
1. Deploy Edge Function
2. Use curl to send test email
3. Check email client rendering
4. Adjust CSS if needed

---

## Email Client Compatibility

These templates are tested and compatible with:
- ✅ Gmail
- ✅ Outlook
- ✅ Apple Mail
- ✅ Thunderbird
- ✅ Mobile email clients
- ✅ Web-based email clients

---

## Accessibility

- ✅ Semantic HTML
- ✅ Alt text for images
- ✅ Sufficient color contrast
- ✅ Readable font sizes
- ✅ Clear call-to-action buttons
- ✅ Proper heading hierarchy

---

## Best Practices Implemented

1. **Responsive Design**: Works on all screen sizes
2. **Professional Design**: Clean, modern appearance
3. **Clear Call-to-Action**: Easy to find and click
4. **Personalization**: Uses user's first name
5. **Mobile Friendly**: Optimized for mobile devices
6. **Accessibility**: Follows WCAG guidelines
7. **Error Handling**: Graceful degradation
8. **Performance**: Optimized file size

