(:
  Course: CSC329 Web Technology
  Unit 5: AJAX and XML - XQuery
  FLWOR expressions (for, let, where, order by, return) over wt_catalog.xml: filtering,
  sorting, aggregates (count, sum, avg, max), grouping by category, conditionals and
  building new XML with element constructors.
  Run with any XQuery 1.0 processor, e.g. BaseX:  basex wt_xquery_catalog.xq
  or Saxon-HE: java -cp saxon-he.jar net.sf.saxon.Query wt_xquery_catalog.xq
  (no XQuery engine ships with PHP or a browser; ../php/wt_xml_dom_xpath.php runs the XPath parts)
:)

let $catalog := doc("wt_catalog.xml")/catalog
return
<report>
  <!-- 1. for + where + order by + return: web books, cheapest first -->
  <webBooks>{
    for $b in $catalog/book
    where $b/@category = "web"
    order by number($b/price)
    return <book id="{$b/@id}" price="{$b/price}">{data($b/title)}</book>
  }</webBooks>

  <!-- 2. let binds a value; aggregates over a sequence -->
  <summary>{
    let $prices := $catalog/book/price
    return (
      <count>{count($catalog/book)}</count>,
      <totalStock>{sum($catalog/book/stock)}</totalStock>,
      <averagePrice>{round(avg($prices) * 100) div 100}</averagePrice>,
      <mostExpensive>{data($catalog/book[price = max($prices)]/title)}</mostExpensive>
    )
  }</summary>

  <!-- 3. Grouping by category with distinct-values -->
  <categories>{
    for $c in distinct-values($catalog/book/@category)
    let $books := $catalog/book[@category = $c]
    order by $c
    return <category name="{$c}" books="{count($books)}" stock="{sum($books/stock)}"/>
  }</categories>

  <!-- 4. if/then/else inside return: stock status -->
  <stockStatus>{
    for $b in $catalog/book
    return
      <item title="{$b/title}">{
        if (number($b/stock) = 0) then "out of stock"
        else if (number($b/stock) lt 5) then "low stock"
        else "available"
      }</item>
  }</stockStatus>

  <!-- 5. Positional variable "at" and string functions -->
  <titles>{
    for $b at $i in $catalog/book
    where contains(lower-case($b/title), "php")
    return <title n="{$i}">{upper-case($b/title)}</title>
  }</titles>

  <!-- 6. Join-style query: books by authors with more than one book -->
  <prolificAuthors>{
    for $a in distinct-values($catalog/book/author)
    where count($catalog/book[author = $a]) gt 1
    return <author name="{$a}">{string-join($catalog/book[author = $a]/title, "; ")}</author>
  }</prolificAuthors>
</report>
