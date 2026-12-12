<?php
// Course: CSC381 E-Commerce
// Unit 5: Security in E-Commerce - Security mechanisms: cryptography, hash functions,
// digital signatures and authentication
// Maps each mechanism to a security dimension: hashing and HMAC (integrity, message
// authentication), AES-256-GCM symmetric encryption (confidentiality), RSA public-key
// encryption, RSA signatures (authenticity, non-repudiation) and password hashing.
// Run: php ec_security_mechanisms.php   (needs the openssl extension)

$cfg = [];
foreach ([getenv('OPENSSL_CONF'), dirname(PHP_BINARY) . '/extras/ssl/openssl.cnf', 'C:/xampp/php/extras/ssl/openssl.cnf'] as $c) {
    if ($c && is_file($c)) { $cfg = ['config' => $c]; break; }
}
$order = '{"order":"ORD-1001","amount":4500,"currency":"NPR"}';

// ---------- 1. Hash functions: fixed-size fingerprint, one-way (INTEGRITY) ----------
echo "1. Hash functions\n";
foreach (['md5', 'sha1', 'sha256', 'sha512'] as $algo) {
    printf("   %-6s (%3d bits) %s\n", $algo, strlen(hash($algo, '', true)) * 8, substr(hash($algo, $order), 0, 40) . '...');
}
$changed = str_replace('4500', '4501', $order);
echo "   Change one digit -> sha256 completely different (avalanche effect):\n   ",
     substr(hash('sha256', $order), 0, 32), "\n   ", substr(hash('sha256', $changed), 0, 32), "\n";
echo "   md5 and sha1 are broken (collisions found): use SHA-256 or better.\n";

// ---------- 2. HMAC: hash with a secret key (INTEGRITY + AUTHENTICITY between two parties) ----------
echo "\n2. HMAC (e.g. a payment gateway's callback signature)\n";
$secret = random_bytes(32);
$mac = hash_hmac('sha256', $order, $secret);
echo "   HMAC-SHA256 = ", substr($mac, 0, 32), "...\n";
echo "   Receiver recomputes and compares with hash_equals(): ", hash_equals($mac, hash_hmac('sha256', $order, $secret)) ? 'authentic' : 'forged', "\n";
echo "   Attacker changes the amount without the key:        ", hash_equals($mac, hash_hmac('sha256', $changed, $secret)) ? 'authentic' : 'forged', "\n";

// ---------- 3. Symmetric encryption: one shared key (CONFIDENTIALITY) ----------
echo "\n3. Symmetric encryption AES-256-GCM (fast; used for the bulk data in SSL/TLS)\n";
$key = random_bytes(32);
$iv = random_bytes(12);                                     // never reuse an IV with the same key
$cipher = openssl_encrypt($order, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag);
echo "   ciphertext (base64): ", base64_encode($cipher), "\n";
echo "   decrypted          : ", openssl_decrypt($cipher, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag), "\n";
$cipher[0] = chr(ord($cipher[0]) ^ 1);                     // flip one bit
var_dump(openssl_decrypt($cipher, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag));
echo "   ^ GCM's authentication tag rejects modified ciphertext (false)\n";

// ---------- 4. Public-key encryption: anyone encrypts with the public key, only the owner decrypts ----------
echo "\n4. RSA public-key encryption (solves key distribution; used in the TLS handshake)\n";
$res = openssl_pkey_new($cfg + ['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA]);
openssl_pkey_export($res, $privPem, null, $cfg);
$pubPem = openssl_pkey_get_details($res)['key'];
echo "   ", strtok($pubPem, "\n"), " ... (2048-bit key pair generated)\n";
openssl_public_encrypt('card-token-7f3a', $rsaCipher, $pubPem, OPENSSL_PKCS1_OAEP_PADDING);
openssl_private_decrypt($rsaCipher, $plain, $privPem, OPENSSL_PKCS1_OAEP_PADDING);
echo "   encrypted ", strlen($rsaCipher), " bytes with the public key; private key decrypts: $plain\n";

// ---------- 5. Digital signature: sign with the PRIVATE key, verify with the PUBLIC key ----------
echo "\n5. Digital signature (AUTHENTICITY + NON-REPUDIATION: only the key owner could have signed)\n";
openssl_sign($order, $signature, $privPem, OPENSSL_ALGO_SHA256);
echo "   signature: ", substr(base64_encode($signature), 0, 40), "...\n";
echo "   verify original order: ", openssl_verify($order, $signature, $pubPem, OPENSSL_ALGO_SHA256) === 1 ? 'valid' : 'invalid', "\n";
echo "   verify altered order : ", openssl_verify($changed, $signature, $pubPem, OPENSSL_ALGO_SHA256) === 1 ? 'valid' : 'invalid', "\n";

// ---------- 6. Authentication: storing passwords ----------
echo "\n6. Password storage (AUTHENTICATION)\n";
$pw = 'S3cure!pass';
$hash = password_hash($pw, PASSWORD_DEFAULT);
echo "   password_hash (bcrypt, salted, slow): $hash\n";
echo "   same password hashed again differs  : ", password_hash($pw, PASSWORD_DEFAULT) !== $hash ? 'yes (random salt)' : 'no', "\n";
echo "   password_verify correct / wrong     : ", var_export(password_verify($pw, $hash), true), ' / ', var_export(password_verify('guess', $hash), true), "\n";
echo "   unsalted sha256 (BAD: same for everyone, fast to brute force): ", substr(hash('sha256', $pw), 0, 24), "...\n";

// ---------- 7. One-time password (two-factor authentication), RFC 6238 TOTP ----------
function totp(string $secret, int $time, int $step = 30, int $digits = 6): string
{
    $counter = pack('J', intdiv($time, $step));                  // 8-byte big-endian counter
    $h = hash_hmac('sha1', $counter, $secret, true);
    $offset = ord($h[19]) & 0x0F;
    $code = (unpack('N', substr($h, $offset, 4))[1] & 0x7FFFFFFF) % (10 ** $digits);
    return str_pad((string) $code, $digits, '0', STR_PAD_LEFT);
}
echo "\n7. TOTP one-time password (2FA apps): RFC 6238 test vector at T=59 -> ",
    totp('12345678901234567890', 59, 30, 8), " (expected 94287082)\n";
echo "   current 6-digit code for a demo secret: ", totp('demo-shared-secret', time()), "\n";
