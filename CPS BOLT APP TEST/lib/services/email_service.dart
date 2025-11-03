import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';

/// Service for sending emails via Supabase Edge Functions
class EmailService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Send approval email to user
  Future<bool> sendApprovalEmail({
    required String toEmail,
    required String firstName,
    required String userEmail,
  }) async {
    try {
      Logger.info('Sending approval email to: $toEmail');

      final html = _buildApprovalEmailHtml(firstName, userEmail);

      final response = await _supabase.functions.invoke(
        'send-email',
        body: {
          'to': toEmail,
          'subject': 'Your CPS Smart Central App Access Has Been Approved',
          'html': html,
          'type': 'approval',
        },
      );

      if (response.status == 200) {
        Logger.info('Approval email sent successfully to: $toEmail');
        return true;
      } else {
        Logger.error('Failed to send approval email. Status: ${response.status}');
        return false;
      }
    } catch (e) {
      Logger.error('Error sending approval email: $e');
      return false;
    }
  }

  /// Send rejection email to user
  Future<bool> sendRejectionEmail({
    required String toEmail,
    required String firstName,
  }) async {
    try {
      Logger.info('Sending rejection email to: $toEmail');

      final html = _buildRejectionEmailHtml(firstName);

      final response = await _supabase.functions.invoke(
        'send-email',
        body: {
          'to': toEmail,
          'subject': 'CPS Smart Central App Access Request',
          'html': html,
          'type': 'rejection',
        },
      );

      if (response.status == 200) {
        Logger.info('Rejection email sent successfully to: $toEmail');
        return true;
      } else {
        Logger.error('Failed to send rejection email. Status: ${response.status}');
        return false;
      }
    } catch (e) {
      Logger.error('Error sending rejection email: $e');
      return false;
    }
  }

  /// Build approval email HTML
  String _buildApprovalEmailHtml(String firstName, String userEmail) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        body {
            font-family: Arial, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
        }
        .header {
            background: linear-gradient(135deg, #FF6B35 0%, #E85D2C 100%);
            color: white;
            padding: 30px;
            text-align: center;
            border-radius: 8px 8px 0 0;
        }
        .content {
            background: #f9f9f9;
            padding: 30px;
            border-radius: 0 0 8px 8px;
        }
        .highlight-box {
            background: white;
            border-left: 4px solid #FF6B35;
            padding: 20px;
            margin: 20px 0;
            border-radius: 4px;
        }
        .features {
            list-style: none;
            padding: 0;
        }
        .features li {
            padding: 8px 0;
            padding-left: 30px;
            position: relative;
        }
        .features li:before {
            content: "✓";
            position: absolute;
            left: 0;
            color: #FF6B35;
            font-weight: bold;
            font-size: 18px;
        }
        .footer {
            text-align: center;
            padding: 20px;
            color: #666;
            font-size: 12px;
        }
        .button {
            display: inline-block;
            padding: 12px 30px;
            background: #FF6B35;
            color: white;
            text-decoration: none;
            border-radius: 4px;
            margin: 10px 0;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>🎉 Access Approved!</h1>
    </div>
    <div class="content">
        <p>Hi $firstName,</p>
        
        <p>Great news! Your request to access the <strong>CPS Smart Central</strong> app has been <strong>APPROVED</strong>.</p>
        
        <div class="highlight-box">
            <h3>You can now login to CPS Smart Central and start improving your everyday work-related tasks!</h3>
        </div>
        
        <p><strong>What you can do with CPS Smart Central:</strong></p>
        <ul class="features">
            <li>Create and manage quotes</li>
            <li>Generate professional invoices</li>
            <li>Manage client information</li>
            <li>Track inventory and products</li>
            <li>Access from any device (web, desktop, mobile)</li>
        </ul>
        
        <p><strong>Login Details:</strong></p>
        <ul>
            <li>Email: <strong>$userEmail</strong></li>
            <li>PIN: <em>Use the PIN you provided during registration</em></li>
        </ul>
        
        <p>If you have any questions or need assistance, please don't hesitate to contact us.</p>
        
        <p>Welcome to CPS Smart Central!</p>
        
        <p>Best regards,<br>
        <strong>CPS Team</strong></p>
    </div>
    <div class="footer">
        <p>&copy; ${DateTime.now().year} Camera Protection Services. All rights reserved.</p>
    </div>
</body>
</html>
    ''';
  }

  /// Build rejection email HTML
  String _buildRejectionEmailHtml(String firstName) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        body {
            font-family: Arial, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 600px;
            margin: 0 auto;
            padding: 20px;
        }
        .header {
            background: linear-gradient(135deg, #757575 0%, #616161 100%);
            color: white;
            padding: 30px;
            text-align: center;
            border-radius: 8px 8px 0 0;
        }
        .content {
            background: #f9f9f9;
            padding: 30px;
            border-radius: 0 0 8px 8px;
        }
        .footer {
            text-align: center;
            padding: 20px;
            color: #666;
            font-size: 12px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h1>CPS Smart Central Access Request</h1>
    </div>
    <div class="content">
        <p>Hi $firstName,</p>
        
        <p>Thank you for your interest in accessing the CPS Smart Central app.</p>
        
        <p>After reviewing your request, we are unable to approve your access at this time.</p>
        
        <p>If you believe this is an error or would like to discuss this further, please contact our support team at <a href="mailto:jjb@cprotections.co.za">jjb@cprotections.co.za</a>.</p>
        
        <p>Best regards,<br>
        <strong>CPS Team</strong></p>
    </div>
    <div class="footer">
        <p>&copy; ${DateTime.now().year} Camera Protection Services. All rights reserved.</p>
    </div>
</body>
</html>
    ''';
  }

  /// Send custom email
  Future<bool> sendCustomEmail({
    required String toEmail,
    required String subject,
    required String htmlContent,
  }) async {
    try {
      Logger.info('Sending custom email to: $toEmail');

      final response = await _supabase.functions.invoke(
        'send-email',
        body: {
          'to': toEmail,
          'subject': subject,
          'html': htmlContent,
          'type': 'custom',
        },
      );

      if (response.status == 200) {
        Logger.info('Custom email sent successfully to: $toEmail');
        return true;
      } else {
        Logger.error('Failed to send custom email. Status: ${response.status}');
        return false;
      }
    } catch (e) {
      Logger.error('Error sending custom email: $e');
      return false;
    }
  }
}
