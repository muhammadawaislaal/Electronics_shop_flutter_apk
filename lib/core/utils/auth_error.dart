/// Turns a raw Supabase [AuthException]/[Object] into a message a user can
/// actually act on, instead of the raw `AuthException(message: ..., ...)`
/// string the SDK's [toString] produces.
String friendlyAuthError(Object e) {
  final message = e.toString();

  if (message.contains('User already registered')) {
    return 'An account with this email already exists.';
  }
  if (message.contains('email_address_not_authorized') ||
      message.contains('not authorized') ||
      message.contains('default SMTP')) {
    return 'This project is using Supabase\'s default email service, which '
        'can only send to email addresses that belong to your Supabase '
        'organization\'s team members. To send email-change/confirmation '
        'emails to real customer addresses (Gmail, etc.), configure a '
        'custom SMTP provider in Supabase Studio under Authentication → '
        'Emails → SMTP Settings.';
  }
  if (message.contains('email_address_invalid') ||
      message.contains('is invalid')) {
    return 'The server rejected that email address. This project may '
        'restrict signups/email changes to specific domains — check '
        'Supabase Studio under Authentication → Sign In / Providers → '
        'Email for a domain allow-list before assuming the address is '
        'malformed.';
  }
  if (message.contains(
    'A user with this email address has already been registered',
  )) {
    return 'That email is already used by another account.';
  }
  if (message.contains('same_email') ||
      message.contains('should be different')) {
    return 'That is already your current email address.';
  }
  if (message.contains('Password')) {
    return message.replaceFirst(RegExp(r'^AuthException\(?message: '), '');
  }
  return message.replaceFirst(RegExp(r'^AuthException\(?message: '), '');
}

/// Simple RFC-5322-ish check — good enough to catch typos client-side before
/// round-tripping to Supabase for the real validation.
bool isValidEmail(String value) {
  return RegExp(r'^[\w\.\+\-]+@[\w\-]+\.[a-zA-Z]{2,}$').hasMatch(value.trim());
}
