<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Sending mail with mail()
// Builds a contact-form email: validates the address, blocks header injection,
// sets From/Reply-To/MIME headers, and sends a plain-text and an HTML (multipart) message.
// mail() needs a mail server (sendmail on Linux, SMTP in php.ini on Windows), so by
// default this script only PRINTS the message. Run: php wt_send_mail.php
// To really send: php wt_send_mail.php --send you@example.com

$send = ($argv[1] ?? '') === '--send';
$to = $send ? ($argv[2] ?? '') : 'student@example.com';

// Data that would normally come from a contact form ($_POST)
$form = [
    'name'    => "Sita Sharma",
    'email'   => "sita@example.com",
    'subject' => "Admission enquiry",
    'message' => "Hello,\nI would like to know the admission dates for BSc CSIT.\nThank you.",
];

// 1. Validate. Newlines in a header value would let an attacker add Bcc: lines (header injection)
function safeHeader(string $value): string
{
    if (preg_match('/[\r\n]/', $value)) {
        throw new InvalidArgumentException("Header value contains a line break");
    }
    return $value;
}
if (!filter_var($to, FILTER_VALIDATE_EMAIL) || !filter_var($form['email'], FILTER_VALIDATE_EMAIL)) {
    exit("Invalid email address\n");
}
try {
    safeHeader("Bad\r\nBcc: victim@example.com");
} catch (InvalidArgumentException $e) {
    echo "Header injection blocked: ", $e->getMessage(), "\n\n";
}

// 2. A plain-text message
$subject = safeHeader($form['subject']);
$headers = [
    'From'         => 'CSIT Web Lab <no-reply@example.com>',
    'Reply-To'     => safeHeader($form['name']) . ' <' . $form['email'] . '>',
    'X-Mailer'     => 'PHP/' . PHP_VERSION,
    'Content-Type' => 'text/plain; charset=UTF-8',
];
$body = "Name: {$form['name']}\nEmail: {$form['email']}\n\n" . wordwrap($form['message'], 70);

// 3. An HTML message with a plain-text alternative (multipart/alternative)
$boundary = 'b_' . bin2hex(random_bytes(8));
$htmlHeaders = $headers;
$htmlHeaders['MIME-Version'] = '1.0';
$htmlHeaders['Content-Type'] = "multipart/alternative; boundary=\"$boundary\"";
$htmlBody = "--$boundary\r\nContent-Type: text/plain; charset=UTF-8\r\n\r\n$body\r\n"
          . "--$boundary\r\nContent-Type: text/html; charset=UTF-8\r\n\r\n"
          . "<h2>New enquiry</h2><p><b>" . htmlspecialchars($form['name']) . "</b> wrote:</p><p>"
          . nl2br(htmlspecialchars($form['message'])) . "</p>\r\n"
          . "--$boundary--\r\n";

if ($send) {
    // mail(to, subject, message, headers): returns true if the mail was ACCEPTED for delivery
    $ok1 = mail($to, $subject, $body, $headers);
    $ok2 = mail($to, "$subject (HTML)", $htmlBody, $htmlHeaders);
    echo $ok1 && $ok2 ? "Both messages accepted for delivery to $to\n"
                      : "mail() failed: configure sendmail_path or SMTP/smtp_port in php.ini\n";
} else {
    echo "=== Message 1 (plain text) that mail() would send ===\nTo: $to\nSubject: $subject\n";
    foreach ($headers as $k => $v) echo "$k: $v\n";
    echo "\n$body\n\n=== Message 2 (multipart HTML) ===\n";
    foreach ($htmlHeaders as $k => $v) echo "$k: $v\n";
    echo "\n$htmlBody";
    echo "\n(Dry run. Use --send <address> on a machine with a configured mail server.)\n";
}
