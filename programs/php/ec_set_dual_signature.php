<?php
// Course: CSC381 E-Commerce
// Unit 3: Electronic Payment System - SET protocol: dual signature, purchase request, authorization
// The cardholder signs the Order Information (OI, for the merchant) and Payment Information
// (PI, for the bank) together: DS = Sign_cardholder( H( H(PI) || H(OI) ) ). The merchant
// verifies with OI + PIMD and never sees the card; the payment gateway verifies with PI + OIMD
// and never sees the order. Uses RSA keys generated at run time (openssl extension).
// Run: php ec_set_dual_signature.php

// On Windows XAMPP openssl_pkey_new() needs openssl.cnf; point to it if it is not found.
$cfg = [];
foreach ([getenv('OPENSSL_CONF'), dirname(PHP_BINARY) . '/extras/ssl/openssl.cnf', 'C:/xampp/php/extras/ssl/openssl.cnf'] as $c) {
    if ($c && is_file($c)) { $cfg = ['config' => $c]; break; }
}
function newKeyPair(array $cfg): array
{
    $key = openssl_pkey_new($cfg + ['private_key_bits' => 2048, 'private_key_type' => OPENSSL_KEYTYPE_RSA]);
    if ($key === false) exit("openssl_pkey_new failed: " . openssl_error_string() . "\n");
    openssl_pkey_export($key, $privatePem, null, $cfg);
    return [$privatePem, openssl_pkey_get_details($key)['key']];
}
$H = fn(string $data): string => hash('sha256', $data, true);           // message digest (binary)
$hex = fn(string $bin): string => substr(bin2hex($bin), 0, 16) . '...';

// ---- Registration: in SET each party gets a certificate from a CA; here just key pairs ----
[$cardholderPriv, $cardholderPub] = newKeyPair($cfg);
[$gatewayPriv, $gatewayPub] = newKeyPair($cfg);
echo "Cardholder and payment gateway RSA key pairs created (certificates in real SET).\n\n";

// ---- The two messages ----
$OI = json_encode(['order_id' => 'ORD-7781', 'items' => [['Laptop', 1, 72000]], 'amount' => 81360, 'merchant' => 'CSIT Mart']);
$PI = json_encode(['card' => '4111111111111111', 'expiry' => '12/28', 'amount' => 81360, 'order_id' => 'ORD-7781']); // test card number
echo "OI (order info, for merchant) : $OI\nPI (payment info, for bank)   : $PI\n\n";

// ---- Cardholder: build the dual signature ----
$PIMD = $H($PI);
$OIMD = $H($OI);
$POMD = $H($PIMD . $OIMD);                                   // payment-order message digest
openssl_sign($PIMD . $OIMD, $DS, $cardholderPriv, OPENSSL_ALGO_SHA256);   // signs H(PIMD||OIMD) = POMD
echo "Cardholder:\n  PIMD = H(PI)            = ", $hex($PIMD), "\n  OIMD = H(OI)            = ", $hex($OIMD),
     "\n  POMD = H(PIMD || OIMD)  = ", $hex($POMD), "\n  Dual signature DS = Sign(POMD) = ", $hex($DS), "\n";

// PI is sent to the gateway inside a "digital envelope": encrypted with a one-time AES key,
// and that key encrypted with the gateway's public key. The merchant cannot read it.
$sessionKey = random_bytes(32);
$iv = random_bytes(12);
$encPI = openssl_encrypt($PI, 'aes-256-gcm', $sessionKey, OPENSSL_RAW_DATA, $iv, $tag);
openssl_public_encrypt($sessionKey, $envelopeKey, $gatewayPub, OPENSSL_PKCS1_OAEP_PADDING);
echo "  PI encrypted with AES-256-GCM; AES key sealed with the gateway's public key (digital envelope)\n\n";

// ---- Purchase request sent to the merchant ----
$toMerchant = ['OI' => $OI, 'PIMD' => $PIMD, 'DS' => $DS, 'envelope' => [$encPI, $iv, $tag, $envelopeKey]];

// ---- Merchant: verify the order without seeing the card ----
$check = openssl_verify($H($toMerchant['OI']) === $OIMD ? $toMerchant['PIMD'] . $H($toMerchant['OI']) : '', $toMerchant['DS'], $cardholderPub, OPENSSL_ALGO_SHA256);
echo "Merchant: computes H(OI), joins with the received PIMD, verifies DS -> ", $check === 1 ? 'VALID' : 'INVALID', "\n";
echo "  The merchant knows the order but only an encrypted blob of the payment info.\n";
// The merchant forwards PI's envelope + OIMD + DS to the payment gateway (authorization request)
$toGateway = ['envelope' => $toMerchant['envelope'], 'OIMD' => $OIMD, 'DS' => $DS];

// ---- Payment gateway: open the envelope, verify, authorize ----
[$encPI, $iv2, $tag2, $envKey] = $toGateway['envelope'];
openssl_private_decrypt($envKey, $key2, $gatewayPriv, OPENSSL_PKCS1_OAEP_PADDING);
$PI2 = openssl_decrypt($encPI, 'aes-256-gcm', $key2, OPENSSL_RAW_DATA, $iv2, $tag2);
$ok = openssl_verify($H($PI2) . $toGateway['OIMD'], $toGateway['DS'], $cardholderPub, OPENSSL_ALGO_SHA256);
$pi = json_decode($PI2, true);
echo "\nPayment gateway: decrypts PI, computes H(PI), joins with OIMD, verifies DS -> ", $ok === 1 ? 'VALID' : 'INVALID', "\n";
echo "  sees card ending ", substr($pi['card'], -4), " and amount {$pi['amount']}, but not the items ordered.\n";
echo "  Authorization request to the issuer... APPROVED (simulated), auth code A", random_int(10000, 99999), "\n";
echo "  Later the merchant sends a capture request and the money is transferred (payment capture).\n";

// ---- Tampering: the merchant tries to change the amount in OI ----
$fakeOI = str_replace('81360', '91360', $OI);
$bad = openssl_verify($PIMD . $H($fakeOI), $DS, $cardholderPub, OPENSSL_ALGO_SHA256);
echo "\nIf the merchant alters OI (amount 81360 -> 91360), DS verification -> ", $bad === 1 ? 'VALID' : 'INVALID (tampering detected)', "\n";
echo "The dual signature LINKS the order and the payment: neither can be swapped or changed.\n";
