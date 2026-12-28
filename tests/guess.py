"""Give a running llama-server three edits and three new texts, and time them with the clock on the wall. Used by guess.sh.

usage: python3 guess.py <port> <file for the answers>          ask, and save the answers
       python3 guess.py --table <answers without> <answers with>   compare two sets
"""
import json
import os
import sys
import time
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))


def show(name, kind):
    return "Here is a file:\n```%s\n%s\n```\n" % (kind, open(os.path.join(HERE, name)).read())


JOBS = [
    ("rename a variable", show("chat.py", "python") + "Rename the variable chats to talks everywhere and print the complete file again. Only the code.", 900),
    ("change one setting", show("chat.sh", "sh") + "Change the default port from 11557 to 12000 and print the complete script again. Only the code.", 1500),
    ("add comments", show("mtp_crash.sh", "sh") + "Add a short comment above every line that starts a program, and print the complete script again. Only the code.", 1000),
    ("explain a file", show("chat.py", "python") + "Explain in about 150 words what it does.", 260),
    ("new code", "Write a Python script that reads a CSV file and prints the average of each column with numbers. Only the code.", 400),
    ("a story", "Write a short story of about 150 words about a lighthouse keeper.", 220),
]


def ask(port, question, length):
    body = {"messages": [{"role": "user", "content": question}], "temperature": 0, "seed": 1, "max_tokens": length,
            "cache_prompt": False, "chat_template_kwargs": {"enable_thinking": False}}
    request = urllib.request.Request(
        "http://127.0.0.1:%s/v1/chat/completions" % port, json.dumps(body).encode(), {"Content-Type": "application/json"})
    start = time.time()
    answer = json.load(urllib.request.urlopen(request, timeout=600))
    return answer, time.time() - start


if sys.argv[1] == "--table":
    before, after = (json.load(open(f)) for f in sys.argv[2:4])
    if [a["job"] for a in before] != [b["job"] for b in after]:
        sys.exit("The two sets do not have the same jobs.")
    print("| job | normal | guessing ahead | seconds | guesses right | same text |")
    print("| --- | ---: | ---: | ---: | ---: | --- |")
    for a, b in zip(before, after):
        print("| %s | %.1f | %.1f | %.1f -> %.1f | %d of %d | %s |" % (
            a["job"], a["speed"], b["speed"], a["seconds"], b["seconds"], b["right"], b["guessed"], "yes" if a["text"] == b["text"] else "NO"))
else:
    ask(sys.argv[1], "Hi", 8)
    results = []
    for job, question, length in JOBS:
        answer, seconds = ask(sys.argv[1], question, length)
        t = answer["timings"]
        # tokens per second while writing: the clock on the wall, without the time for reading the question
        results.append({"job": job, "speed": t["predicted_n"] / (seconds - t["prompt_ms"] / 1000), "seconds": seconds,
                        "right": t.get("draft_n_accepted", 0), "guessed": t.get("draft_n", 0),
                        "text": answer["choices"][0]["message"]["content"]})
    json.dump(results, open(sys.argv[2], "w"))
