import urllib.request
import xml.etree.ElementTree as ET

url = "https://comicborder.com/rss"
req = urllib.request.Request(url, headers={"User-Agent": "MangaKuru/1.0"})
resp = urllib.request.urlopen(req, timeout=10)
body = resp.read().decode("utf-8", errors="replace")
print("Status: " + str(resp.status) + " Length: " + str(len(body)))

root = ET.fromstring(body)
items = root.findall(".//item")
print("Item count: " + str(len(items)))

if items:
    first = items[0]
    t = first.find("title")
    l = first.find("link")
    d = first.find("description")
    print("First item:")
    print("  title: " + (t.text if t is not None else "N/A"))
    print("  link: " + (l.text if l is not None else "N/A"))
    print("  desc: " + (d.text if d is not None else "N/A"))
    
    enc = first.find("enclosure")
    if enc is not None:
        print("  enclosure url: " + enc.get("url", "N/A"))
