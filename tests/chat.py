"""Ask a running llama-server a few questions and print how fast it writes. Used by chat.sh.

usage: python3 chat.py <label> <port> <1 or 4 chats at once>
"""
import hashlib
import json
import sys
import threading
import time
import urllib.request

label, port, chats = sys.argv[1], sys.argv[2], int(sys.argv[3])

QUESTIONS = {
    "fact": "Explain in about 150 words why the sea is salty.",
    "code": "Write a Python function that checks if a word is a palindrome, with three examples.",
    "story": "Write a short story of about 150 words about a lighthouse keeper.",
}
TOPICS = ["why the sea is salty", "how a steam engine works", "why leaves turn red in autumn", "how bees find flowers"]


def ask(question, length):
    body = {
        "messages": [{"role": "user", "content": question}],
        "temperature": 0,
        "seed": 1,
        "max_tokens": length,
        "cache_prompt": False,
        "chat_template_kwargs": {"enable_thinking": False},
    }
    request = urllib.request.Request(
        "http://127.0.0.1:%s/v1/chat/completions" % port, json.dumps(body).encode(), {"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(request, timeout=120))


ask("Hi", 8)  # two short ones first, so that the card is warm and the graphs are recorded
ask("Count to thirty.", 60)

if chats == 1:
    results = []
    for kind, question in QUESTIONS.items():
        answers = [ask(question, 220) for _ in range(2)]
        speed = max(a["timings"]["predicted_per_second"] for a in answers)
        # the same fingerprint in two modes means the same text
        text = hashlib.sha256(answers[0]["choices"][0]["message"]["content"].encode()).hexdigest()[:6]
        results.append("%s %5.1f t/s (text %s)" % (kind, speed, text))
    print("%-40s %s" % (label, "   ".join(results)))
else:
    best = 0.0
    for _ in range(3):
        answers = [None] * chats

        def one(i):
            answers[i] = ask("Explain in about 150 words %s." % TOPICS[i % len(TOPICS)], 220)

        start = time.time()
        threads = [threading.Thread(target=one, args=(i,)) for i in range(chats)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        best = max(best, sum(a["usage"]["completion_tokens"] for a in answers) / (time.time() - start))
    print("%-40s %d chats at once, %5.1f t/s together" % (label, chats, best))
