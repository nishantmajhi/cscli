<?php
// Course: CSC329 Web Technology
// Unit 5: AJAX and XML - Parsing and creating XML in PHP with SimpleXML
// Loads ../xml/wt_catalog.xml (elements, attributes, loops, XPath, filtering, totals),
// reads an RSS feed (../xml/wt_rss_feed.xml) including a namespaced element, parses an
// XML string with error handling, and builds a new XML document with addChild().
// Run: php wt_xml_simplexml.php   (needs the SimpleXML extension, enabled by default)

$xmlDir = __DIR__ . '/../xml/';

// ---- 1. Load a file and walk the tree ----
$catalog = simplexml_load_file($xmlDir . 'wt_catalog.xml');
echo "Root element: ", $catalog->getName(), ", books: ", count($catalog->book), "\n\n";
foreach ($catalog->book as $book) {
    // child elements are properties; attributes use array syntax
    printf("  [%s] %-45s %-22s %s %s (%s)\n",
        $book['id'], $book->title, $book->author, $book->price['currency'], $book->price, $book['category']);
}

// Values are SimpleXMLElement objects: cast them before doing arithmetic or comparisons
$value = 0;
foreach ($catalog->book as $book) {
    $value += (float) $book->price * (int) $book->stock;
}
printf("\nStock value: %.2f\n", $value);

// ---- 2. XPath queries ----
echo "\nXPath //book[@category='web']/title:\n";
foreach ($catalog->xpath("//book[@category='web']/title") as $t) {
    echo "  - $t\n";
}
echo "XPath //book[price > 40]/title: ", implode(', ', array_map('strval', $catalog->xpath('//book[price > 40]/title'))), "\n";
echo "XPath //book[stock = 0]/@id (out of stock): ", implode(', ', array_map('strval', $catalog->xpath('//book[stock = 0]/@id'))), "\n";
$first = $catalog->xpath('/catalog/book[1]/title')[0];
echo "First book (XPath positions start at 1): $first\n";

// ---- 3. An RSS feed with a namespace ----
$rss = simplexml_load_file($xmlDir . 'wt_rss_feed.xml');
echo "\nRSS channel: {$rss->channel->title}\n";
foreach ($rss->channel->item as $item) {
    $date = date('Y-m-d', strtotime((string) $item->pubDate));
    echo "  $date  {$item->title}\n";
    echo "            ", strip_tags((string) $item->description), "\n";
}
$atom = $rss->channel->children('http://www.w3.org/2005/Atom');   // elements in another namespace
echo "atom:link self = ", $atom->link->attributes()['href'], "\n";

// ---- 4. Parse a string, with error handling ----
libxml_use_internal_errors(true);         // collect errors instead of printing warnings
$broken = "<note><to>Ram</to><from>Sita</note>";
if (simplexml_load_string($broken) === false) {
    echo "\nMalformed XML rejected:\n";
    foreach (libxml_get_errors() as $err) {
        echo "  line {$err->line}: ", trim($err->message), "\n";
    }
    libxml_clear_errors();
}

// ---- 5. Create a new XML document ----
$orders = new SimpleXMLElement('<?xml version="1.0" encoding="UTF-8"?><orders/>');
$orders->addAttribute('date', '2026-12-08');
foreach ([['b101', 2], ['b103', 1]] as [$id, $qty]) {
    $o = $orders->addChild('order');
    $o->addAttribute('book', $id);
    $o->addChild('qty', (string) $qty);
    $o->addChild('note', htmlspecialchars('Gift wrap & deliver'));   // addChild does not escape &
}
$orders->order[0]->qty = 3;                // modify a value
$dom = dom_import_simplexml($orders)->ownerDocument;   // switch to DOM just for pretty printing
$dom->formatOutput = true;
echo "\nCreated XML:\n", $dom->saveXML();
