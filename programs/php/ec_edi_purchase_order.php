<?php
// Course: CSC381 E-Commerce
// Unit 2: E-commerce Business Model - Electronic Data Interchange (EDI) in B2B e-commerce
// A buyer's purchase order is translated from its internal format into a UN/EDIFACT ORDERS
// message (segments, data elements, separators, envelope UNB/UNH...UNT/UNZ), "sent",
// parsed back by the supplier's translator, validated (segment count, control numbers)
// and answered with a purchase-order response. The same order is also shown as XML.
// Run: php ec_edi_purchase_order.php

// ---- Buyer's internal application data (e.g. from its ERP) ----
$po = [
    'number' => 'PO-2026-0457', 'date' => '20261208',
    'buyer' => ['id' => '5412345000013', 'name' => 'CSIT Mart Pvt Ltd'],
    'supplier' => ['id' => '4012345000009', 'name' => 'Himalaya Electronics'],
    'currency' => 'NPR',
    'lines' => [
        ['gtin' => '8901234567890', 'desc' => 'Wireless Mouse', 'qty' => 50, 'price' => 950.00],
        ['gtin' => '8901234567906', 'desc' => 'USB-C Hub 7in1', 'qty' => 20, 'price' => 3100.00],
        ['gtin' => '8901234567913', 'desc' => 'Laptop Backpack', 'qty' => 30, 'price' => 2200.00],
    ],
];

// EDIFACT syntax: ' ends a segment, + separates data elements, : separates components, ? escapes
function esc(string $s): string { return preg_replace("/([?'+:])/", '?$1', $s); }

function toEdifact(array $po, string $interchangeRef): string
{
    $msgRef = '1';
    $seg = [];
    $seg[] = "UNH+$msgRef+ORDERS:D:96A:UN";                         // message header: type ORDERS, directory D.96A
    $seg[] = "BGM+220+" . esc($po['number']) . "+9";                // 220 = order, 9 = original
    $seg[] = "DTM+137:{$po['date']}:102";                           // 137 = document date, 102 = CCYYMMDD
    $seg[] = "NAD+BY+{$po['buyer']['id']}::9++" . esc($po['buyer']['name']);
    $seg[] = "NAD+SU+{$po['supplier']['id']}::9++" . esc($po['supplier']['name']);
    $seg[] = "CUX+2:{$po['currency']}:9";
    $total = 0;
    foreach ($po['lines'] as $i => $l) {
        $seg[] = "LIN+" . ($i + 1) . "++{$l['gtin']}:EN";            // line item, EAN/GTIN
        $seg[] = "IMD+F++:::" . esc($l['desc']);
        $seg[] = "QTY+21:{$l['qty']}";                              // 21 = ordered quantity
        $seg[] = "PRI+AAA:" . number_format($l['price'], 2, '.', '');
        $total += $l['qty'] * $l['price'];
    }
    $seg[] = "UNS+S";                                               // section control: summary follows
    $seg[] = "MOA+86:" . number_format($total, 2, '.', '');         // 86 = message total amount
    $seg[] = "CNT+2:" . count($po['lines']);                        // number of lines
    $seg[] = "UNT+" . (count($seg) + 1) . "+$msgRef";              // segment count INCLUDING UNH and UNT
    $header = "UNA:+.? '" . "UNB+UNOC:3+{$po['buyer']['id']}:14+{$po['supplier']['id']}:14+" . substr($po['date'], 2) . ":1030+$interchangeRef'";
    return $header . implode("'", $seg) . "'" . "UNZ+1+$interchangeRef'";
}

/** Supplier side: split into segments and elements, honouring the ? escape character. */
function parseEdifact(string $edi): array
{
    $edi = preg_replace("/^UNA.{6}/", '', $edi);
    $segments = preg_split("/(?<!\?)'/", $edi, -1, PREG_SPLIT_NO_EMPTY);
    return array_map(function ($s) {
        $elements = preg_split('/(?<!\?)\+/', $s);
        return array_map(fn($e) => array_map(fn($c) => preg_replace('/\?(.)/', '$1', $c), preg_split('/(?<!\?):/', $e)), $elements);
    }, $segments);
}

$edi = toEdifact($po, '000457');
echo "1. Buyer's translator produced this EDIFACT ORDERS interchange (" . strlen($edi) . " bytes):\n";
echo "   ", str_replace("'", "'\n   ", $edi), "\n";

// ---- Supplier receives (via VAN / AS2) and translates back ----
$segs = parseEdifact($edi);
$order = ['lines' => []];
$count = 0;
$counting = false;
foreach ($segs as $s) {
    $tag = $s[0][0];
    if ($tag === 'UNH') $counting = true;
    if ($counting) $count++;
    switch ($tag) {
        case 'BGM': $order['number'] = $s[2][0]; break;
        case 'DTM': $order['date'] = $s[1][1]; break;
        case 'NAD': $order[$s[1][0] === 'BY' ? 'buyer' : 'supplier'] = $s[4][0] ?? $s[2][0]; break;
        case 'LIN': $order['lines'][] = ['gtin' => $s[3][0]]; break;
        case 'IMD': $order['lines'][array_key_last($order['lines'])]['desc'] = $s[3][3]; break;
        case 'QTY': $order['lines'][array_key_last($order['lines'])]['qty'] = (int) $s[1][1]; break;
        case 'PRI': $order['lines'][array_key_last($order['lines'])]['price'] = (float) $s[1][1]; break;
        case 'MOA': $order['total'] = (float) $s[1][1]; break;
        case 'UNT': $order['declared_segments'] = (int) $s[1][0]; $counting = false; break;
        case 'UNB': $order['interchange'] = $s[5][0]; break;
        case 'UNZ': $order['interchange_check'] = $s[2][0]; break;
    }
}
echo "\n2. Supplier's translator parsed it into application data:\n";
printf("   PO %s dated %s from %s to %s\n", $order['number'], $order['date'], $order['buyer'], $order['supplier']);
foreach ($order['lines'] as $l) {
    printf("   %-14s %-16s %4d x %8.2f\n", $l['gtin'], $l['desc'], $l['qty'], $l['price']);
}
$computed = array_sum(array_map(fn($l) => $l['qty'] * $l['price'], $order['lines']));
echo "\n3. Validation:\n";
echo "   segment count UNT says {$order['declared_segments']}, counted $count -> ", $order['declared_segments'] === $count ? 'OK' : 'ERROR', "\n";
echo "   interchange ref UNB {$order['interchange']} = UNZ {$order['interchange_check']} -> ", $order['interchange'] === $order['interchange_check'] ? 'OK' : 'ERROR', "\n";
echo "   MOA total {$order['total']} vs sum of lines $computed -> ", abs($order['total'] - $computed) < 0.005 ? 'OK' : 'ERROR', "\n";

// ---- Purchase order response (ORDRSP): accept with one change ----
$resp = "UNH+1+ORDRSP:D:96A:UN'BGM+231+RSP-" . esc($order['number']) . "+29'DTM+137:20261209:102'"
      . "LIN+1+5'LIN+2+3'QTY+21:15'LIN+3+5'UNT+8+1'";              // 5 = accepted, 3 = changed (only 15 hubs available)
echo "\n4. Supplier answers with ORDRSP (line 2 changed to 15 units):\n   ", str_replace("'", "'\n   ", $resp), "\n";

// ---- The same data as XML (the format newer B2B systems exchange) ----
$xml = new SimpleXMLElement('<PurchaseOrder/>');
$xml->addAttribute('number', $po['number']);
$xml->addChild('Buyer', htmlspecialchars($po['buyer']['name']))->addAttribute('gln', $po['buyer']['id']);
$xml->addChild('Supplier', htmlspecialchars($po['supplier']['name']))->addAttribute('gln', $po['supplier']['id']);
foreach ($po['lines'] as $l) {
    $line = $xml->addChild('Line');
    $line->addAttribute('gtin', $l['gtin']);
    $line->addChild('Description', $l['desc']);
    $line->addChild('Quantity', (string) $l['qty']);
    $line->addChild('UnitPrice', number_format($l['price'], 2, '.', ''))->addAttribute('currency', $po['currency']);
}
echo "\n5. Same order as XML (" . strlen($xml->asXML()) . " bytes vs " . strlen($edi) . " bytes of EDIFACT):\n";
$dom = dom_import_simplexml($xml)->ownerDocument;
$dom->formatOutput = true;
echo $dom->saveXML($dom->documentElement), "\n";
