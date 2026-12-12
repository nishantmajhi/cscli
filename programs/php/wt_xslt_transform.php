<?php
// Course: CSC329 Web Technology
// Unit 5: AJAX and XML - Applying an XSLT style sheet on the server
// XSLTProcessor transforms ../xml/wt_catalog.xml with ../xml/wt_catalog.xsl into HTML,
// passes a parameter into the style sheet and also runs a small inline style sheet
// that outputs plain text. Needs the xsl extension (enable extension=xsl in php.ini).
// Run: php wt_xslt_transform.php  (or once: php -d extension=xsl wt_xslt_transform.php)
//      Under php -S the HTML is sent to the browser: http://localhost:8000/php/wt_xslt_transform.php

if (!class_exists('XSLTProcessor')) {
    exit("The xsl extension is not enabled. Add extension=xsl to php.ini or run: php -d extension=xsl " . basename(__FILE__) . "\n");
}

$xml = new DOMDocument();
$xml->load(__DIR__ . '/../xml/wt_catalog.xml');

// ---- 1. Transform with the external style sheet ----
$xsl = new DOMDocument();
$xsl->load(__DIR__ . '/../xml/wt_catalog.xsl');
$proc = new XSLTProcessor();
$proc->importStylesheet($xsl);
$html = $proc->transformToXml($xml);

if (PHP_SAPI !== 'cli') {               // in a browser: just send the HTML page
    header('Content-Type: text/html; charset=utf-8');
    echo $html;
    exit;
}
echo "=== wt_catalog.xml + wt_catalog.xsl -> HTML (", strlen($html), " bytes) ===\n", $html, "\n";

// ---- 2. A style sheet in a string, with a parameter set from PHP ----
$textXsl = <<<'XSL'
<?xml version="1.0"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="text"/>
    <xsl:param name="maxPrice" select="1000"/>
    <xsl:template match="/">
        <xsl:text>Books cheaper than </xsl:text><xsl:value-of select="$maxPrice"/><xsl:text>:&#10;</xsl:text>
        <xsl:for-each select="catalog/book[number(price) &lt; $maxPrice]">
            <xsl:sort select="price" data-type="number"/>
            <xsl:value-of select="position()"/>. <xsl:value-of select="title"/>
            <xsl:text> (</xsl:text><xsl:value-of select="price"/><xsl:text>)&#10;</xsl:text>
        </xsl:for-each>
        <xsl:text>Total stock: </xsl:text><xsl:value-of select="sum(catalog/book/stock)"/><xsl:text>&#10;</xsl:text>
    </xsl:template>
</xsl:stylesheet>
XSL;
$xsl2 = new DOMDocument();
$xsl2->loadXML($textXsl);
$proc2 = new XSLTProcessor();
$proc2->importStylesheet($xsl2);
$proc2->setParameter('', 'maxPrice', '40');        // overrides the default 1000
echo "=== Inline style sheet with parameter maxPrice = 40 ===\n", $proc2->transformToXml($xml);
