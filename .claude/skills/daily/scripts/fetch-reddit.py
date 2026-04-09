#!/usr/bin/env python3
"""
Reddit 熱門內容抓取
使用 Reddit 公開 JSON API（不需要 API key）
修改 SUBREDDITS 清單來追蹤你感興趣的版面
"""

import urllib.request
import urllib.error
import json
import sys
from datetime import datetime

# ============================================================
# 設定：修改這裡來自訂你要追蹤的 subreddits
# ============================================================
SUBREDDITS = [
    "programming",
    "MachineLearning",
    "artificial",
    "productivity",
    "entrepreneur",
    "startups",
    "SideProject",
]

POSTS_PER_SUB = 5       # 每個版面取幾篇
MIN_SCORE = 50          # 最低分數門檻
TIME_FILTER = "day"     # "hour" / "day" / "week"
# ============================================================

HEADERS = {
    "User-Agent": "FLUX-Daily-Brief/1.0 (personal productivity tool)",
}


def fetch_subreddit(subreddit: str) -> list[dict]:
    url = f"https://www.reddit.com/r/{subreddit}/top.json?limit=25&t={TIME_FILTER}"
    req = urllib.request.Request(url, headers=HEADERS)

    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read())
    except urllib.error.HTTPError as e:
        print(f"  [SKIP] r/{subreddit} — HTTP {e.code}", file=sys.stderr)
        return []
    except Exception as e:
        print(f"  [SKIP] r/{subreddit} — {e}", file=sys.stderr)
        return []

    posts = []
    for child in data.get("data", {}).get("children", []):
        post = child.get("data", {})
        score = post.get("score", 0)
        if score < MIN_SCORE:
            continue
        posts.append({
            "subreddit": subreddit,
            "title": post.get("title", ""),
            "score": score,
            "comments": post.get("num_comments", 0),
            "url": post.get("url", ""),
            "permalink": f"https://reddit.com{post.get('permalink', '')}",
            "is_self": post.get("is_self", False),
            "selftext": post.get("selftext", "")[:200] if post.get("is_self") else "",
        })

    posts.sort(key=lambda x: x["score"], reverse=True)
    return posts[:POSTS_PER_SUB]


def main():
    print(f"=== Reddit Hot Posts ({datetime.now().strftime('%Y-%m-%d')}) ===\n")
    print(f"追蹤版面：{', '.join(f'r/{s}' for s in SUBREDDITS)}\n")

    found_any = False
    for sub in SUBREDDITS:
        posts = fetch_subreddit(sub)
        if not posts:
            continue

        found_any = True
        print(f"── r/{sub} ──")
        for p in posts:
            print(f"  [{p['score']}↑ | {p['comments']}則] {p['title']}")
            if not p["is_self"] and p["url"] != p["permalink"]:
                print(f"  連結：{p['url']}")
            print(f"  討論：{p['permalink']}")
            print()

    if not found_any:
        print("（今日無符合條件的內容，可能是門檻太高或網路問題）")


if __name__ == "__main__":
    main()
