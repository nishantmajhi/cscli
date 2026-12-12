<?xml version="1.0" encoding="UTF-8"?>
<!--
  Course: CSC329 Web Technology
  Unit 5: AJAX and XML - XML Style Sheets (XSLT)
  Transforms wt_catalog.xml into an HTML table using xsl:template, xsl:for-each,
  xsl:sort, xsl:value-of, xsl:if, xsl:choose, xsl:attribute and XPath functions.
  Run: xsltproc wt_catalog.xsl wt_catalog.xml > out.html
       (or php ../php/wt_xslt_transform.php, or open wt_catalog.xml through a web server)
-->
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:output method="html" indent="yes" encoding="UTF-8"/>

    <!-- The template matching the document root produces the whole page -->
    <xsl:template match="/">
        <html>
            <head>
                <title>Book Catalogue</title>
                <style>
                    table { border-collapse: collapse; }
                    th, td { border: 1px solid #555; padding: 4px 8px; }
                    th { background: #369; color: white; }
                    .out { color: red; }
                </style>
            </head>
            <body>
                <h1>Book Catalogue (<xsl:value-of select="count(catalog/book)"/> books)</h1>
                <table>
                    <tr><th>ID</th><th>Title</th><th>Author(s)</th><th>Year</th><th>Price</th><th>Stock</th></tr>
                    <!-- loop over books, sorted by price, highest first -->
                    <xsl:for-each select="catalog/book">
                        <xsl:sort select="price" data-type="number" order="descending"/>
                        <tr>
                            <td><xsl:value-of select="@id"/></td>
                            <td><xsl:value-of select="title"/></td>
                            <td>
                                <xsl:for-each select="author">
                                    <xsl:value-of select="."/>
                                    <xsl:if test="position() != last()">, </xsl:if>
                                </xsl:for-each>
                            </td>
                            <td><xsl:value-of select="year"/></td>
                            <td><xsl:value-of select="price/@currency"/>&#160;<xsl:value-of select="format-number(price, '0.00')"/></td>
                            <td>
                                <xsl:choose>
                                    <xsl:when test="stock = 0">
                                        <xsl:attribute name="class">out</xsl:attribute>
                                        Out of stock
                                    </xsl:when>
                                    <xsl:otherwise><xsl:value-of select="stock"/></xsl:otherwise>
                                </xsl:choose>
                            </td>
                        </tr>
                    </xsl:for-each>
                </table>
                <p>Total value of stock:
                    <xsl:call-template name="stock-value"/></p>
                <h2>Web books only</h2>
                <ul>
                    <xsl:apply-templates select="catalog/book[@category='web']"/>
                </ul>
            </body>
        </html>
    </xsl:template>

    <!-- A template applied to each matching book element -->
    <xsl:template match="book">
        <li><xsl:value-of select="title"/> (<xsl:value-of select="year"/>)</li>
    </xsl:template>

    <!-- A named template: sum of price x stock using recursion over the books -->
    <xsl:template name="stock-value">
        <xsl:param name="books" select="catalog/book"/>
        <xsl:param name="total" select="0"/>
        <xsl:choose>
            <xsl:when test="$books">
                <xsl:call-template name="stock-value">
                    <xsl:with-param name="books" select="$books[position() &gt; 1]"/>
                    <xsl:with-param name="total" select="$total + $books[1]/price * $books[1]/stock"/>
                </xsl:call-template>
            </xsl:when>
            <xsl:otherwise>USD <xsl:value-of select="format-number($total, '#,##0.00')"/></xsl:otherwise>
        </xsl:choose>
    </xsl:template>
</xsl:stylesheet>
