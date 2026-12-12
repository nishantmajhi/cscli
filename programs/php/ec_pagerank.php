<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - Working of search engines: PageRank
// Computes PageRank by power iteration on a small web graph:
//   PR(p) = (1 - d) / N + d * ( sum over pages q linking to p of PR(q) / outlinks(q) )
// with damping d = 0.85 and dangling pages (no outlinks) spreading their rank evenly.
// Shows how inbound links from important pages (off-page SEO) raise a page's rank.
// Run: php ec_pagerank.php

// links[page] = pages it links to
$links = [
    'shop.np/home'        => ['shop.np/laptops', 'shop.np/phones', 'shop.np/about'],
    'shop.np/laptops'     => ['shop.np/home', 'shop.np/ideapad'],
    'shop.np/phones'      => ['shop.np/home'],
    'shop.np/ideapad'     => ['shop.np/laptops'],
    'shop.np/about'       => [],                                   // dangling page
    'blog.np/review'      => ['shop.np/ideapad', 'news.np/tech'],
    'news.np/tech'        => ['blog.np/review', 'shop.np/home'],
    'forum.np/thread'     => ['blog.np/review'],
];

function pagerank(array $links, float $d = 0.85, float $tol = 1e-8, int $maxIter = 100): array
{
    $pages = array_keys($links);
    $n = count($pages);
    $pr = array_fill_keys($pages, 1 / $n);                       // start: equal rank
    for ($iter = 1; $iter <= $maxIter; $iter++) {
        $dangling = 0.0;
        foreach ($pages as $p) if (!$links[$p]) $dangling += $pr[$p];
        $new = array_fill_keys($pages, (1 - $d) / $n + $d * $dangling / $n);
        foreach ($links as $q => $outs) {
            foreach ($outs as $p) {
                $new[$p] += $d * $pr[$q] / count($outs);           // q shares its rank among its outlinks
            }
        }
        $diff = array_sum(array_map(fn($p) => abs($new[$p] - $pr[$p]), $pages));
        $pr = $new;
        if ($diff < $tol) break;
    }
    return [$pr, $iter];
}

[$pr, $iters] = pagerank($links);
arsort($pr);
echo "PageRank (d = 0.85) converged after $iters iterations:\n";
foreach ($pr as $page => $r) {
    $in = count(array_filter($links, fn($outs) => in_array($page, $outs, true)));
    printf("  %-18s %.4f  %s  (%d inbound links)\n", $page, $r, str_repeat('#', (int) round($r * 100)), $in);
}
printf("Sum of all ranks = %.4f (a probability distribution)\n", array_sum($pr));

// Off-page SEO experiment: a popular news site links to the IdeaPad product page
$before = $pr['shop.np/ideapad'];
$links['news.np/tech'][] = 'shop.np/ideapad';
[$pr2] = pagerank($links);
printf("\nAfter news.np/tech also links to shop.np/ideapad: %.4f -> %.4f (%+.1f%%)\n",
    $before, $pr2['shop.np/ideapad'], 100 * ($pr2['shop.np/ideapad'] - $before) / $before);

// A link farm: pages created only to link to a target also inflate raw PageRank,
// which is why real search engines detect and penalise them
$links2 = $links;
array_pop($links2['news.np/tech']);
for ($i = 1; $i <= 5; $i++) $links2["spam$i.example/page"] = ['shop.np/ideapad'];
[$pr3] = pagerank($links2);
printf("With 5 new spam pages linking instead: %.4f (raw PageRank is fooled: link farms are detected and penalised)\n", $pr3['shop.np/ideapad']);

echo "\nThe random-surfer view: a visitor clicks a random link with probability 0.85,\n",
     "or jumps to a random page with probability 0.15. PageRank = share of time spent on each page.\n";
