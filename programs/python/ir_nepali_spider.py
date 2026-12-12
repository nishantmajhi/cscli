# Course: CSC413 Information Retrieval
# Unit 6: Spidering / directed (topic) spidering - lab 5: a spider that
# follows only Nepali documents. A page counts as Nepali when most of its
# letters are Devanagari (U+0900-U+097F) or it declares lang="ne"; only
# links found on Nepali pages are followed (breadth-first, no revisits).
# Run: python3 ir_nepali_spider.py                     (dry demo on built-in HTML, no network)
#      python3 ir_nepali_spider.py --live URL [--max-pages N] [--delay S]
#      (live mode obeys robots.txt, waits S seconds between requests, default 10 pages, 2 s)

import argparse
import sys
import time
import urllib.parse
import urllib.request
import urllib.robotparser
from collections import deque
from html.parser import HTMLParser

USER_AGENT = "CSIT-IR-lab-spider/1.0 (educational)"

# A tiny offline "web": URL -> HTML. Some pages are Nepali, some English.
FAKE_WEB = {
    "http://news.example.np/": """<html lang="ne"><title>समाचार</title><body>
        <h1>नेपाली समाचार</h1><p>आजको मुख्य समाचार यहाँ पढ्नुहोस्।</p>
        <a href="/rajniti.html">राजनीति</a> <a href="/khelkud.html">खेलकुद</a>
        <a href="/en/index.html">English edition</a>
        <a href="http://ads.example.com/">Advertise</a></body></html>""",
    "http://news.example.np/rajniti.html": """<html><body>
        <p>संसदको बैठक आज बिहान बस्यो। प्रधानमन्त्रीले नयाँ बजेट प्रस्तुत गर्नुभयो।</p>
        <a href="/arthatantra.html">अर्थतन्त्र</a> <a href="/">गृहपृष्ठ</a></body></html>""",
    "http://news.example.np/khelkud.html": """<html><body>
        <p>नेपाली क्रिकेट टोलीले आजको खेल पाँच विकेटले जित्यो। Cricket score: 250/6</p>
        <a href="/en/cricket.html">Full scorecard (English)</a></body></html>""",
    "http://news.example.np/arthatantra.html": """<html><body>
        <p>शेयर बजार आज बढ्यो। नेपाल राष्ट्र बैंकले ब्याजदर घटायो।</p></body></html>""",
    "http://news.example.np/en/index.html": """<html lang="en"><body>
        <p>Nepal news in English.</p><a href="/en/cricket.html">Cricket</a></body></html>""",
    "http://news.example.np/en/cricket.html": "<html><body><p>Nepal won by 5 wickets.</p></body></html>",
    "http://ads.example.com/": "<html><body><p>Buy now!</p></body></html>",
}


class PageParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links, self.text, self.lang, self._skip = [], [], None, False

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "html" and attrs.get("lang"):
            self.lang = attrs["lang"].lower()
        if tag == "a" and attrs.get("href"):
            self.links.append(attrs["href"])
        self._skip = tag in ("script", "style")

    def handle_endtag(self, tag):
        self._skip = False

    def handle_data(self, data):
        if not self._skip:
            self.text.append(data)


def devanagari_ratio(text):
    deva = lambda c: 0x0900 <= ord(c) <= 0x097F   # letters, vowel signs, digits
    letters = [c for c in text if c.isalpha() or deva(c)]
    if not letters:
        return 0.0
    return sum(1 for c in letters if deva(c)) / len(letters)


def is_nepali(parser, threshold=0.5):
    ratio = devanagari_ratio(" ".join(parser.text))
    return ratio >= threshold or (parser.lang or "").startswith("ne"), ratio


def fetch_fake(url):
    return FAKE_WEB.get(url)


def make_live_fetcher(delay):
    robots, last = {}, [0.0]

    def fetch(url):
        parts = urllib.parse.urlsplit(url)
        base = f"{parts.scheme}://{parts.netloc}"
        if base not in robots:
            rp = urllib.robotparser.RobotFileParser(base + "/robots.txt")
            try:
                rp.read()
            except OSError:
                pass
            robots[base] = rp
        if not robots[base].can_fetch(USER_AGENT, url):
            print("   (disallowed by robots.txt)")
            return None
        wait = delay - (time.time() - last[0])
        if wait > 0:
            time.sleep(wait)                      # politeness delay
        last[0] = time.time()
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        try:
            with urllib.request.urlopen(req, timeout=10) as resp:
                if "html" not in resp.headers.get("Content-Type", ""):
                    return None
                return resp.read(500_000).decode("utf-8", errors="replace")
        except OSError as e:
            print("   fetch failed:", e)
            return None
    return fetch


def crawl(seed, fetch, max_pages):
    frontier, seen, nepali = deque([seed]), {seed}, []
    fetched = 0
    while frontier and fetched < max_pages:
        url = frontier.popleft()
        html = fetch(url)
        fetched += 1
        if html is None:
            print(f"[skip] {url} (not fetched)")
            continue
        p = PageParser()
        p.feed(html)
        ok, ratio = is_nepali(p)
        print(f"[{'NEPALI' if ok else 'other '}] {url}  Devanagari {ratio:.0%}"
              f"  lang={p.lang or '-'}")
        if not ok:
            continue                              # do not follow links of non-Nepali pages
        nepali.append(url)
        for href in p.links:
            link = urllib.parse.urljoin(url, href).split("#")[0]
            if link.startswith(("http://", "https://")) and link not in seen:
                seen.add(link)
                frontier.append(link)
    return nepali, fetched


if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")   # consoles without Devanagari fonts
    ap = argparse.ArgumentParser(description="Spider that follows only Nepali pages")
    ap.add_argument("--live", metavar="URL", help="really crawl from this seed URL")
    ap.add_argument("--max-pages", type=int, default=10)
    ap.add_argument("--delay", type=float, default=2.0, help="seconds between requests")
    args = ap.parse_args()
    if args.live:
        print(f"LIVE crawl from {args.live}: at most {args.max_pages} pages,"
              f" {max(args.delay, 1.0)} s apart")
        pages, n = crawl(args.live, make_live_fetcher(max(args.delay, 1.0)), args.max_pages)
    else:
        print("Dry demo on the built-in pages (use --live URL to crawl the web)")
        pages, n = crawl("http://news.example.np/", fetch_fake, args.max_pages)
    print(f"\nFetched {n} pages; Nepali documents collected ({len(pages)}):")
    for u in pages:
        print("  ", u)
