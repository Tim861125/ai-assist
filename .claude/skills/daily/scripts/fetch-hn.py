#!/usr/bin/env python3
"""
Hacker News 熱門內容抓取
使用 HN Firebase 公開 API，不需要任何 API key
"""

import urllib.request
import json
import sys
from datetime import datetime

# 設定
TOP_N = 30          # 抓取前 N 篇
MIN_SCORE = 100     # 最低分數門檻
OUTPUT_COUNT = 10   # 最終輸出篇數


def fetch(url: str) -> dict | list:
    with urllib.request.urlopen(url, timeout=10) as resp:
        return json.loads(resp.read())


def get_top_stories() -> list[dict]:
    base = "https://hacker-news.firebaseio.com/v0"
    ids = fetch(f"{base}/topstories.json")[:TOP_N]

    stories = []
    for story_id in ids:
        try:
            item = fetch(f"{base}/item/{story_id}.json")
            if item and item.get("score", 0) >= MIN_SCORE:
                stories.append({
                    "title": item.get("title", ""),
                    "url": item.get("url", f"https://news.ycombinator.com/item?id={story_id}"),
                    "score": item.get("score", 0),
                    "comments": item.get("descendants", 0),
                    "by": item.get("by", ""),
                    "hn_url": f"https://news.ycombinator.com/item?id={story_id}",
                })
        except Exception:
            continue

    # 依分數排序，取前 OUTPUT_COUNT 篇
    stories.sort(key=lambda x: x["score"], reverse=True)
    return stories[:OUTPUT_COUNT]


def main():
    print(f"=== Hacker News Top Stories ({datetime.now().strftime('%Y-%m-%d')}) ===\n")

    try:
        stories = get_top_stories()
    except Exception as e:
        print(f"[ERROR] 無法連線 HN API: {e}", file=sys.stderr)
        sys.exit(1)

    if not stories:
        print("（今日無符合條件的內容）")
        return

    for i, s in enumerate(stories, 1):
        print(f"{i}. [{s['score']}分 | {s['comments']}則討論] {s['title']}")
        print(f"   {s['url']}")
        print(f"   討論：{s['hn_url']}")
        print()


if __name__ == "__main__":
    main()
